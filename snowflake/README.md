# Snowflake Cloud Medallion Pipeline (IFRS 9 ECL)

Cloud data warehouse implementation of the **Bronze -> Silver -> Gold** IFRS 9 Expected Credit Loss (ECL) pipeline on **Snowflake (AWS `ap-southeast-7`, `COMPUTE_WH` X-Small)**, mirroring the local DuckDB/Parquet lakehouse in [`../lakehouse/`](../lakehouse/).

## Architecture

```mermaid
flowchart LR
    CSV["credit_data_cleaned.csv<br/>(149,999 rows)"] -->|Snowsight Upload<br/>Internal Stage + COPY INTO| B["BRONZE<br/>BORROWERS_RAW<br/>(Raw, 2 VARCHAR decimals)"]
    B -->|02_silver_borrowers_staged.sql<br/>TRY_TO_DOUBLE + IFRS 9 Rules| S["SILVER<br/>BORROWERS_STAGED<br/>(Typed, zero target leakage)"]
    S -->|03_gold_portfolio_risk_summary.sql<br/>EAD x PD x LGD 45%| G["GOLD<br/>PORTFOLIO_RISK_SUMMARY<br/>(3 rows, 122ms)"]
```

## Run Order

1. [`01_setup.sql`](01_setup.sql) — Creates `JFA_RISK_DB` with `BRONZE`, `SILVER`, and `GOLD` schemas.
2. Upload `data/credit_data_cleaned.csv` via Snowsight Ingestion into `JFA_RISK_DB.BRONZE.BORROWERS_RAW` (149,999 rows).
3. [`02_silver_borrowers_staged.sql`](02_silver_borrowers_staged.sql) — Casts `VARCHAR` decimal columns, computes `total_late_events`, and classifies IFRS 9 stages without target leakage.
4. [`03_gold_portfolio_risk_summary.sql`](03_gold_portfolio_risk_summary.sql) — Aggregates portfolio EAD, observed PD, and estimated ECL (LGD = 45%).

## Production Data-Hygiene Issues Resolved

- **Blank CSV header column:** Renamed the unnamed Pandas index column to `id` before ingestion.
- **Hyphenated SQL identifiers:** Standardized `NumberOfTime30-59DaysPastDueNotWorse` and `NumberOfTime60-89DaysPastDueNotWorse` to `past_due_30_59` and `past_due_60_89`.
- **Raw `VARCHAR` decimals in Bronze:** `REVOLVINGUTILIZATIONOFUNSECUREDLINES` and `DEBTRATIO` ingested as text in Bronze and safely cast via `TRY_TO_DOUBLE()` in Silver.
- **LGD decimal scale check:** Verified `0.45` (45% LGD) rather than `45` (avoiding a 100x ECL inflation error).

## Verified Gold Output (`122ms`)

| IFRS 9 Stage | Borrowers | Defaults | Observed PD | Total EAD | Estimated ECL |
| :--- | ---: | ---: | ---: | ---: | ---: |
| `Stage_3_Default` | 8,338 | 3,472 | 41.64% | $522,548,304 | **$97,916,747** |
| `Stage_2_SICR` | 22,024 | 3,290 | 14.94% | $1,733,614,644 | **$116,536,870** |
| `Stage_1_Performing` | 119,637 | 3,264 | 2.73% | $9,296,983,908 | **$114,142,325** |
| **Total** | **149,999** | **10,026** | **6.68%** | **$11,553,146,856** | **$328,595,942** |

> **Comparison vs. DuckDB Lakehouse (`../lakehouse/silver.sql`):** Both pipelines match exactly on total borrowers (`149,999`), defaults (`10,026`), and baseline PD (`6.68%`). DuckDB's Silver rule also promotes high-stress current accounts (`utilization > 0.70 OR debt_ratio > 0.60`) into `Stage_2_SICR` (~$158.6M ECL), whereas this Snowflake run stages on delinquency only ($116.5M ECL). In both implementations, Stage 2 SICR exposure exceeds Stage 3 default ECL.

## Execution Proof

### Silver Layer (`BORROWERS_STAGED` — 1.3s)
![Snowflake Silver Table Creation](screenshots/snowflake_silver_staged.png)

### Gold Layer (`PORTFOLIO_RISK_SUMMARY` — 122ms)
![Snowflake Gold ECL Summary](screenshots/snowflake_gold_ecl.png)
