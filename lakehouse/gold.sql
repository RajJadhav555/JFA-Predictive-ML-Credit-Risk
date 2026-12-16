COPY(
SELECT
ifrs9_stage,
COUNT(*) AS borrowers,
SUM(default_flag) AS defaults,
ROUND(AVG(default_flag) * 100, 2) AS observed_pd_pct,
ROUND(SUM(COALESCE(monthly_income, 5000) * 12), 0) AS total_ead,
ROUND(SUM(COALESCE(monthly_income, 5000) * 12) * AVG (default_flag) * 0.45, 0) AS estimated_ecl
FROM read_parquet('lakehouse/silver/*/*.parquet', hive_partitioning=true)
GROUP BY ifrs9_stage
ORDER BY observed_pd_pct DESC
) TO 'lakehouse/gold/portfolio_risk_summary.parquet' (FORMAT PARQUET);