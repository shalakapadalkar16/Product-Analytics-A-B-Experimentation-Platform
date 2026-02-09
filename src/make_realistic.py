import pandas as pd
import numpy as np
from pathlib import Path

# -----------------------------
# Config
# -----------------------------
RAW_FILE = Path("data/raw/ecommerce_clickstream_transactions.csv")
OUT_FILE = Path("data/raw/ecommerce_clickstream_realistic.csv")

SEED = 42

TARGET_CONVERSION = 0.06     # ~6% users convert
MAX_SESSION_KEEP = 0.8       # keep at most 80% sessions per user

# Funnel order (we only enforce purchase as final)
FUNNEL = ["page_view", "product_view", "add_to_cart", "purchase"]

np.random.seed(SEED)

# -----------------------------
# Load
# -----------------------------
df = pd.read_csv(RAW_FILE, parse_dates=["Timestamp"])

df = df.rename(columns={
    "UserID": "user_id",
    "SessionID": "session_id",
    "Timestamp": "event_ts",
    "EventType": "event_name",
    "ProductID": "product_id",
    "Amount": "amount_usd",
    "Outcome": "outcome"
})

df["event_name"] = df["event_name"].str.lower().str.strip()

df = df.sort_values(["user_id", "session_id", "event_ts"]).reset_index(drop=True)

# -----------------------------
# Decide converters (user-level)
# -----------------------------
users = df["user_id"].unique()
n_convert = int(len(users) * TARGET_CONVERSION)

converters = set(np.random.choice(users, n_convert, replace=False))
print(f"Converters: {len(converters)} / {len(users)}")

# -----------------------------
# Drop ALL purchase events for non-converters
# -----------------------------
is_purchase = df["event_name"] == "purchase"
df = df[~((~df["user_id"].isin(converters)) & is_purchase)].copy()

# -----------------------------
# Funnel Drop-off Simulation (robust index dropping)
# -----------------------------
drop_indices = set()

for uid, g in df.groupby("user_id", sort=False):
    # Late funnel events for this user
    late = g[g["event_name"].isin(["add_to_cart", "purchase"])]

    if len(late) > 0:
        # randomly drop up to 50% of late events to simulate abandonment
        drop_n = int(len(late) * np.random.uniform(0, 0.5))
        if drop_n > 0:
            to_drop = np.random.choice(late.index.to_numpy(), drop_n, replace=False)
            drop_indices.update(to_drop.tolist())

# Drop those rows
if drop_indices:
    df = df.drop(index=list(drop_indices)).copy()

# -----------------------------
# Session Rebalancing (create variable sessions)
# -----------------------------
rows = []

for uid, g in df.groupby("user_id", sort=False):

    g = g.sort_values("event_ts").copy()

    # Decide realistic number of sessions
    target_sessions = np.random.randint(1, 21)  # 1 to 20

    # Split events into chunks
    indices = np.array_split(np.arange(len(g)), target_sessions)
    chunks = [g.iloc[idx] for idx in indices]

    for i, chunk in enumerate(chunks, start=1):
        chunk = chunk.copy()
        chunk["session_id"] = f"u{uid}_s{i}"
        rows.append(chunk)

df = pd.concat(rows).reset_index(drop=True)

# -----------------------------
# Cap purchases per converter (avoid unrealistic repeat buys)
# -----------------------------
purchase_mask = df["event_name"] == "purchase"

drop_purchase_idx = []

for uid, g in df[df["user_id"].isin(converters)].groupby("user_id", sort=False):
    p = g[g["event_name"] == "purchase"]
    if len(p) == 0:
        continue

    # target purchases per converter: 1 to 4
    target = np.random.randint(1, 5)

    if len(p) > target:
        # drop the extra purchases (keep earliest ones)
        to_drop = p.sort_values("event_ts").iloc[target:].index
        drop_purchase_idx.extend(to_drop.tolist())

if drop_purchase_idx:
    df = df.drop(index=drop_purchase_idx).copy()
    df = df.reset_index(drop=True)

# -----------------------------
# Resample Revenue (lognormal, right-skewed)
# -----------------------------
purchase_mask = df["event_name"] == "purchase"
n_purchases = int(purchase_mask.sum())

mu = 3.4
sigma = 0.7

if n_purchases > 0:
    new_amounts = np.random.lognormal(mu, sigma, n_purchases)
    new_amounts = np.clip(new_amounts, 5, 800)
    df.loc[purchase_mask, "amount_usd"] = new_amounts

# Outcome column: only purchase rows have outcome
df.loc[~purchase_mask, "outcome"] = np.nan
df.loc[purchase_mask, "outcome"] = "purchase"

# -----------------------------
# Save
# -----------------------------
df.to_csv(OUT_FILE, index=False)

# Print summary
final_purchase_mask = df["event_name"].eq("purchase")
print("Saved:", OUT_FILE)
print("Rows:", len(df))
print("Users:", df["user_id"].nunique())
print("Sessions:", df["session_id"].nunique())
print("Purchases:", int(final_purchase_mask.sum()))
print("Converters (users with >=1 purchase):", df.loc[final_purchase_mask, "user_id"].nunique())
