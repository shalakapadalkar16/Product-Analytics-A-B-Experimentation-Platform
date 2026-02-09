import pandas as pd
from pathlib import Path


# -----------------------------
# Paths
# -----------------------------
RAW_FILE = Path("data/raw/ecommerce_clickstream_realistic.csv")
OUT_DIR = Path("data/processed")

OUT_DIR.mkdir(parents=True, exist_ok=True)


# -----------------------------
# Load
# -----------------------------
print("Loading data...")

df = pd.read_csv(
    RAW_FILE,
    parse_dates=["event_ts"]
)

print("Rows loaded:", len(df))


# -----------------------------
# Basic Validation
# -----------------------------
EXPECTED_COLS = {
    "user_id",
    "session_id",
    "event_ts",
    "event_name",
    "product_id",
    "amount_usd",
    "outcome"
}

missing = EXPECTED_COLS - set(df.columns)

if missing:
    raise ValueError(f"Missing columns: {missing}")

print("Schema validated.")


# -----------------------------
# Sort Events
# -----------------------------
df = df.sort_values(
    ["user_id", "session_id", "event_ts"]
).reset_index(drop=True)


# -----------------------------
# Users Table
# -----------------------------
print("Building users table...")

users = (
    df.groupby("user_id")
      .agg(
          first_seen_ts=("event_ts", "min"),
          last_seen_ts=("event_ts", "max"),
          total_events=("event_ts", "count"),
          total_sessions=("session_id", "nunique")
      )
      .reset_index()
)

users["user_pk"] = range(1, len(users) + 1)

users = users[
    ["user_pk", "user_id", "first_seen_ts", "last_seen_ts",
     "total_sessions", "total_events"]
]


# -----------------------------
# Sessions Table
# -----------------------------
print("Building sessions table...")

sessions = (
    df.groupby(["user_id", "session_id"])
      .agg(
          session_start_ts=("event_ts", "min"),
          session_end_ts=("event_ts", "max"),
          events_in_session=("event_ts", "count")
      )
      .reset_index()
)

sessions["session_pk"] = range(1, len(sessions) + 1)

sessions = sessions[
    ["session_pk", "user_id", "session_id",
     "session_start_ts", "session_end_ts",
     "events_in_session"]
]


# -----------------------------
# Events Table
# -----------------------------
print("Building events table...")

# Map user_pk
user_pk_map = dict(
    zip(users["user_id"], users["user_pk"])
)

# Map session_pk
session_pk_map = dict(
    zip(
        zip(sessions["user_id"], sessions["session_id"]),
        sessions["session_pk"]
    )
)

df["user_pk"] = df["user_id"].map(user_pk_map)

df["session_pk"] = df.apply(
    lambda x: session_pk_map[(x["user_id"], x["session_id"])],
    axis=1
)

df["event_id"] = range(1, len(df) + 1)


events = df[
    [
        "event_id",
        "user_pk",
        "session_pk",
        "event_ts",
        "event_name",
        "product_id"
    ]
].copy()


# -----------------------------
# Purchases Table
# -----------------------------
print("Building purchases table...")

purchases = df[df["event_name"] == "purchase"].copy()

purchases["purchase_id"] = range(1, len(purchases) + 1)

purchases = purchases[
    [
        "purchase_id",
        "event_id",
        "user_pk",
        "session_pk",
        "product_id",
        "amount_usd",
        "event_ts"
    ]
]


# -----------------------------
# Save
# -----------------------------
print("Saving processed files...")

users.to_csv(OUT_DIR / "users.csv", index=False)
sessions.to_csv(OUT_DIR / "sessions.csv", index=False)
events.to_csv(OUT_DIR / "events.csv", index=False)
purchases.to_csv(OUT_DIR / "purchases.csv", index=False)


# -----------------------------
# Summary
# -----------------------------
print("\n--- PREPROCESSING SUMMARY ---")

print("Users:", len(users))
print("Sessions:", len(sessions))
print("Events:", len(events))
print("Purchases:", len(purchases))

print("\nSaved to:", OUT_DIR.resolve())
