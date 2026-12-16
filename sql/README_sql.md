# SQL execution and validation

Dialect: Google BigQuery Standard SQL. Scripts: `00_data_preparation.sql` (read-only profiling), `01_data_cleaning.sql` (clean and quarantine), `02_data_processing.sql` (daily summary), `03_analysis.sql` (KPIs, segmentation and checks). Run in order in a BigQuery project containing the assumed source tables. CREATE OR REPLACE statements overwrite *derived tables only* in the configured dataset; review destination before running. Original raw source tables are not modified.

Expected invariant: `COUNT(*)` of `daily_activity_clean` equals `COUNT(*)` of `user_daily_summary`; both are unique on `(user_id, activity_date)`. Final duplicate and impossible sleep queries should return zero rows. Check quarantine counts and NULL coverage, and compare all dashboard metrics against query outputs. Actual execution has not been performed.

If source date formats or raw table names differ, adapt the source mapping first and document the change. No dynamic SQL, credentials, external libraries or network calls are required.
