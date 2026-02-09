from statsmodels.stats.power import NormalIndPower

analysis = NormalIndPower()

effect = 0.002  # 0.2% lift
n = analysis.solve_power(
    effect_size=effect,
    alpha=0.05,
    power=0.8
)

print("Required users per group:", int(n))