# 🛒 Retail Data Analysis Journey

SQL analysis of a US retail chain's sales data (2014–2017). This repo is part of my 12-week journey into Data Analytics (SQL → Python → Power BI).

**Dataset:** [Sample Superstore](https://www.kaggle.com/datasets/vivek468/superstore-dataset-final) — 9,994 order lines · 5,009 orders · 793 customers · 2014–2017
**Tools:** PostgreSQL · DBeaver

---

## 📂 Projects

| File | Topic | SQL techniques |
|---|---|---|
| `retail_kpis.md` | Retail KPI definitions (Revenue, AOV, UPT, Margin, MoM…) | — |
| `day01_profiling.sql` | Data profiling: grain, NULLs, duplicates | `COUNT DISTINCT`, `GROUP BY … HAVING` |
| `day01.sql` | Sales & profitability analysis | `CASE WHEN`, CTE, `ROW_NUMBER`, `LAG` |
| `day02.sql` | Star schema modeling & JOIN fan-out debugging | `CREATE TABLE AS`, `JOIN`, deduplication with `ROW_NUMBER` |
| `day03.sql` | Customer retention & churn | `LEFT JOIN` anti-join, `EXTRACT`, `FILTER` |
| `day04.sql` | RFM customer segmentation | `NTILE`, multi-step CTEs, `SUM(...) OVER ()` |

---

## 💡 Key Findings

**1. Deep discounts destroy profit**
In the Furniture category, orders with discounts above 20% run at a **−28% profit margin**, which makes Furniture far less profitable than the other categories.

**2. Central vs West: more discount ≠ more sales**
Central gives the deepest discounts (**24%** on average) yet has the **lowest margin (7.9%)** and ranks only **3rd of 4** regions in revenue. West does the opposite: the **smallest discounts (10.9%)**, the **highest revenue (~$725K)** and the **highest margin (14.9%)**.

**3. Strong retention, collapsing acquisition**
**98.5%** of customers buy more than once, but new customers dropped from **136 → 51 → 11** (2015–2017). In 2017, **693 customers were active — about 87% of all 793 customers ever recorded**. The existing customer base is almost fully tapped, so without a strategy to win new customers, revenue will soon hit a ceiling.

**4. A high-value segment is going cold**
The RFM **"At Risk"** segment makes up only **~20% of customers** but brings in **25.5% of revenue**, with about **8 orders per customer** — as many as the Loyal segment. However, they have not purchased for **178 days** on average, versus about one month for Loyal customers. A retention campaign should target this group: winning them back pays off more than spending on Loyal customers, who already buy regularly.

---

## 🔍 Data Quality Issues I Found

- **Grain trap:** 1 row = 1 product in 1 order, so counting orders with `COUNT(*)` almost doubles the real number (9,994 vs 5,009).
- **Dirty dimension key:** 32 product IDs have more than one product name. Joining them without deduplication creates **+337 extra rows and ~$97K of fake revenue** (JOIN fan-out). Fixed with `ROW_NUMBER()` and verified against the original total.
- **Left-censoring:** the data starts in 2014, so "new customers in 2014" also includes older customers whose earlier purchases are not recorded.
- **Date format:** source dates are `M/D/YYYY`; imported with `datestyle = 'ISO, MDY'` to avoid swapping day and month.

---

## 🛠️ How to Reproduce

1. Download the dataset from Kaggle.
2. Run `00_tao_bang.sql` in PostgreSQL to create the `superstore` table.
3. Import the CSV with `psql`:
   ```sql
   SET datestyle = 'ISO, MDY';
   \copy superstore FROM 'Sample - Superstore.csv' WITH (FORMAT csv, HEADER true, ENCODING 'LATIN1')
   ```
4. Run each `dayXX.sql` file.

---

*Next: Python (pandas) for EDA → Power BI dashboard.*
