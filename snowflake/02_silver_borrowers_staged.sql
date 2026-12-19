-- ============================================================================
-- Snowflake Silver Layer: Type Casting & IFRS 9 Stage Classification
-- Source: JFA_RISK_DB.BRONZE.BORROWERS_RAW (149,999 rows)
-- Target: JFA_RISK_DB.SILVER.BORROWERS_STAGED
-- Note: Zero target leakage (SERIOUSDLQIN2YRS is excluded from stage rules).
-- ============================================================================

CREATE OR REPLACE TABLE JFA_RISK_DB.SILVER.BORROWERS_STAGED AS
SELECT
    ID AS id,
    SERIOUSDLQIN2YRS AS default_flag,
    TRY_TO_DOUBLE(REVOLVINGUTILIZATIONOFUNSECUREDLINES) AS utilization,
    TRY_TO_DOUBLE(DEBTRATIO) AS debt_ratio,
    AGE AS age,
    MONTHLYINCOME AS monthly_income,
    MONTHLYINCOME_MISSING AS monthly_income_missing,
    NUMBEROFOPENCREDITLINESANDLOANS AS open_credit_lines,
    NUMBERREALESTATELOANSORLINES AS real_estate_loans,
    NUMBEROFDEPENDENTS::INT AS dependents,
    PAST_DUE_30_59 AS past_due_30_59,
    PAST_DUE_60_89 AS past_due_60_89,
    NUMBEROFTIMES90DAYSLATE AS late_90_days,
    PAST_DUE_30_59 + PAST_DUE_60_89 + NUMBEROFTIMES90DAYSLATE AS total_late_events,
    CASE
        WHEN NUMBEROFTIMES90DAYSLATE >= 1 THEN 'Stage_3_Default'
        WHEN PAST_DUE_30_59 + PAST_DUE_60_89 >= 1 THEN 'Stage_2_SICR'
        ELSE 'Stage_1_Performing'
    END AS ifrs9_stage
FROM JFA_RISK_DB.BRONZE.BORROWERS_RAW;
