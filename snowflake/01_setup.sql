-- ============================================================================
-- JFA-Predictive Credit Risk Engine: Snowflake Medallion Setup
-- Platform: Snowflake (AWS ap-southeast-7, X-Small warehouse COMPUTE_WH)
-- Author: Raj Dwarkanath Jadhav (University of Auckland, Feb 2027)
-- ============================================================================

CREATE DATABASE IF NOT EXISTS JFA_RISK_DB;

CREATE SCHEMA IF NOT EXISTS JFA_RISK_DB.BRONZE;
CREATE SCHEMA IF NOT EXISTS JFA_RISK_DB.SILVER;
CREATE SCHEMA IF NOT EXISTS JFA_RISK_DB.GOLD;

-- Next step (Snowsight Ingestion):
-- Upload data/credit_data_cleaned.csv (header index column renamed to `id`,
-- hyphenated delinquency columns renamed to `past_due_30_59` & `past_due_60_89`)
-- into JFA_RISK_DB.BRONZE.BORROWERS_RAW (149,999 rows).
