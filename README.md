# Product Analytics A/B Experimentation Platform

End-to-end product analytics + experimentation workflow using **SQL (Postgres)**, **Python**, and **Tableau**.  
Includes KPI tracking, funnel drop-off, A/B test performance, and retention cohort heatmaps.

---

## 🚀 What this project does

This repo simulates a real product analytics pipeline:

- **Ingest** clickstream + transactional data (CSV → Postgres)
- **Model** analytics tables and views in SQL
- **Export** analysis-ready datasets (KPIs / funnel / retention / A/B metrics)
- **Validate** experiments using Python statistical tests + power analysis
- **Visualize** in Tableau as an executive dashboard

---

## 🧱 Tech Stack

- **Database:** PostgreSQL
- **Analytics:** SQL (joins, window functions, cohort logic)
- **Experimentation:** Python (pandas, scipy/statsmodels)
- **Visualization:** Tableau (CSV extracts → dashboard)

---

## 📂 Repository Structure

```

analysis/              -> stats + power analysis scripts
data/
raw/                 -> raw source datasets
processed/           -> cleaned/normalized intermediate datasets
exports/               -> final CSVs used by Tableau dashboards
notebooks/             -> EDA notebooks
results/               -> exported chart images (png)
sql/                   -> schema + loading + views + experiment logic
src/                   -> preprocessing + dataset generation utilities
README.md
requirements.txt
.gitignore

````

---

## 📊 Tableau Dashboard Outputs

The Tableau dashboard is built from these exported CSVs:

- `exports/kpi_daily.csv` (DAU, purchases, revenue, conversion rate)
- `exports/funnel.csv` (step-level funnel sessions + drop-off)
- `exports/ab_metrics.csv` (control vs treatment conversion metrics)
- `exports/retention.csv` (cohort-week retention rate heatmap)

### Preview Charts (from `results/`)
- KPIs: `results/kpis.png`
- Funnel: `results/funnel.png`
- A/B: `results/ab_test.png`
- Retention: `results/retention.png`

> Tip: Add a single “hero” image at top later (optional): executive dashboard screenshot.

---

## ▶️ How to Run (Quick Start)

### 1) Set up Python environment
```bash
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt
````

### 2) Prepare / preprocess data (optional if already generated)

```bash
python src/preprocess.py
python src/make_realistic.py
```

### 3) Load data into PostgreSQL

Create a DB (example: `product_analytics`) then run:

```bash
psql -d product_analytics -f sql/01_create_table.sql
psql -d product_analytics -f sql/02_load_csv.sql
```

### 4) Build analytics views + exports

```bash
psql -d product_analytics -f sql/03_analytics_views.sql
psql -d product_analytics -f sql/04_experiments.sql
psql -d product_analytics -f sql/05_retention_cohorts.sql
psql -d product_analytics -f sql/06_sequence_funnel.sql
psql -d product_analytics -f sql/07_experiment_metrics.sql
```

(If your SQL scripts write outputs to `exports/`, you’re ready for Tableau.)

### 5) Run statistical testing

```bash
python analysis/ab_test_stats.py
python analysis/power_analysis.py
```

### 6) Build Tableau dashboard

Tableau → Connect → Text File → select CSVs from `exports/` → build visuals → export PDF/image.

---

## 🧪 Metrics Definitions (High level)

* **Conversion Rate (overall):** `SUM(purchases) / SUM(sessions)`
* **A/B Conversion Rate:** `SUM(did_purchase) / COUNTD(user_pk)` (or per-session based on your metric definition)
* **Retention Rate:** `active_users / cohort_size` by cohort week + week number
* **Funnel Drop-off:** normalized sessions per step (vs max step sessions)

---

## ✅ Results Summary

* KPI cards show baseline product health (DAU, purchases, revenue, conversion)
* Funnel highlights drop-off between product view → cart → purchase
* A/B chart compares conversion rate for control vs treatment
* Retention heatmap shows cohort decay pattern over weeks

---

## 👤 Author

Shalaka Padalkar
MS Electrical and Computer Engineering, Northeastern University (May 2025)