COPY(
    SELECT borrower_id, ifrs9_stage, default_flag, total_late_events,
    COALESCE(monthly_income, 5000) * 12 AS ead,
    NTILE(10) OVER(ORDER BY LEAST(utilization, 2.0)) AS util_decile
    FROM read_parquet('lakehouse/silver/*/*.parquet', hive_partitioning=true)
)TO 'lakehouse/gold/fact_borrowers.parquet' (FORMAT PARQUET);

COPY (
    SELECT * FROM (VALUES
        ('Stage_1_Performing', 1, 'Stage 1: Performing', 0.45),
        ('Stage_2_SICR',       2, 'Stage 2: SICR',       0.45),
        ('Stage_3_Default',    3, 'Stage 3: Default',    0.45)
    ) AS t(ifrs9_stage, stage_order, stage_label, lgd_rate)
) TO 'lakehouse/gold/dim_ifrs9_stage.parquet' (FORMAT PARQUET);