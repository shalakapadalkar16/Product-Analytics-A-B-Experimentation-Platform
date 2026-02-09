import pandas as pd
import scipy.stats as stats

# Load data
df = pd.read_csv("experiment_data.csv")

control = df[df["variant"] == "control"]
treat = df[df["variant"] == "treatment"]

# -----------------------------
# Conversion Test (Z-test)
# -----------------------------
c_conv = control["did_purchase"].mean()
t_conv = treat["did_purchase"].mean()

c_n = len(control)
t_n = len(treat)

p_pool = (
    control["did_purchase"].sum() + treat["did_purchase"].sum()
) / (c_n + t_n)

se = (p_pool * (1 - p_pool) * (1 / c_n + 1 / t_n)) ** 0.5
z = (t_conv - c_conv) / se
p_value = 2 * (1 - stats.norm.cdf(abs(z)))

print("=== Conversion Rate Test ===")
print(f"Control:   {c_conv:.4f}")
print(f"Treatment: {t_conv:.4f}")
print(f"Z-score:   {z:.3f}")
print(f"P-value:   {p_value:.4f}")


# -----------------------------
# Revenue Test (T-test)
# -----------------------------
t_stat, p_rev = stats.ttest_ind(
    treat["revenue_usd"],
    control["revenue_usd"],
    equal_var=False
)

print("\n=== Revenue Test ===")
print(f"T-stat:  {t_stat:.3f}")
print(f"P-value: {p_rev:.4f}")