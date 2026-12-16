COPY(
WITH cleaned AS(
    SELECT
    column00 AS borrower_id,
    TRY_CAST(MonthlyIncome AS DOUBLE) AS monthly_income,
    TRY_CAST(NumberOfDependents AS INTEGER) AS dependents,
    SeriousDlqin2yrs AS default_flag,
    RevolvingUtilizationOfUnsecuredLines AS utilization,
    DebtRatio AS debt_ratio,
    NumberOfTimes90DaysLate AS late_90_days,
    ("NumberOfTime30-59DaysPastDueNotWorse" + "NumberOfTime60-89DaysPastDueNotWorse" + NumberOfTimes90DaysLate) AS total_late_events
    FROM 'lakehouse/bronze/borrowers.parquet'
    WHERE age > 0
)
SELECT *, 
CASE
WHEN late_90_days >= 1 THEN 'Stage_3_Default'
WHEN total_late_events >= 1 OR utilization > 0.70 OR debt_ratio > 0.60 THEN 'Stage_2_SICR'
ELSE 'Stage_1_Performing'
END AS ifrs9_stage
FROM cleaned
)
TO 'lakehouse/silver' (FORMAT PARQUET, PARTITION_BY (ifrs9_stage), OVERWRITE_OR_IGNORE true);
