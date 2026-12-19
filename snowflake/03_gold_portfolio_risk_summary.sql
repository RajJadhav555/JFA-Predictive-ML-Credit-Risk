-- ============================================================================
-- Snowflake Gold Layer: IFRS 9 Portfolio Risk & ECL Summary
-- Source: JFA_RISK_DB.SILVER.BORROWERS_STAGED (149,999 rows)
-- Target: JFA_RISK_DB.GOLD.PORTFOLIO_RISK_SUMMARY (3 rows, 122ms runtime)
-- Formula: ECL = Total EAD x Observed PD x LGD (45%)
-- ============================================================================

CREATE OR REPLACE TABLE JFA_RISK_DB.GOLD.PORTFOLIO_RISK_SUMMARY AS
SELECT
    ifrs9_stage,
    COUNT(*) AS total_borrowers,
    SUM(default_flag) AS defaults,
    ROUND(AVG(default_flag) * 100, 2) AS observed_pd_pct,
    ROUND(SUM(COALESCE(monthly_income, 5000) * 12), 0) AS total_ead,
    ROUND(SUM(COALESCE(monthly_income, 5000) * 12) * AVG(default_flag) * 0.45, 0) AS estimated_ecl
FROM JFA_RISK_DB.SILVER.BORROWERS_STAGED
GROUP BY ifrs9_stage
ORDER BY observed_pd_pct DESC;

SELECT * FROM JFA_RISK_DB.GOLD.PORTFOLIO_RISK_SUMMARY;
