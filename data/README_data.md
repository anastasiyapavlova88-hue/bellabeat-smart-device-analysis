# Data dictionary and limitations

Source tables inferred from submitted SQL: `dailyActivity` (one activity row per user-date expected), `sleepDay` (sleep record per user-date), `raw_weightInfo` (weight observation per user-date). Original CSVs were not supplied. Confirm exact table names and source column types before running.

Canonical keys: `user_id INT64`, `activity_date/sleep_date/weight_date DATE`. The clean tables have one row per user and date. `user_daily_summary` has one row per cleaned activity user-date and nullable sleep and weight measurements. `has_sleep_record` and `has_weight_record` indicate recording coverage, not feature engagement or adherence.

Cleaning: invalid keys and physically inconsistent measurements are excluded; conflicting duplicate keys are quarantined; exact duplicates are collapsed. Inspect the `_rejected` and `_conflicting_keys` tables. This conservative policy may reduce the sample and should be disclosed. The historical, small, nonrepresentative sample lacks demographic data and does not support claims about Bellabeat customers.
