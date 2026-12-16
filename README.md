# Bellabeat Smart Device Usage Analysis (corrected, unvalidated)

**Status: NOT publication-ready for analytical claims.** This package contains corrected BigQuery SQL and a preserved reference dashboard screenshot. Raw Fitbit CSVs, query outputs, and the editable Tableau workbook were not supplied. No corrected metrics or charts have been calculated.

## Objective
Explore daily activity, sleep recording, and weight recording patterns in a historical Fitbit sample as an exploratory input to Bellabeat marketing hypotheses. Fitbit participants are not verified Bellabeat customers; no retention or product-effect claim can be inferred.

## Inputs and tools
BigQuery Standard SQL; source table names assumed from the original project: `dailyActivity`, `sleepDay`, `raw_weightInfo` in dataset `maximal-plate-492011-g5.fitbit_031226_041226`. Confirm the table schema and permissions. Tableau screenshot is an *original, not revalidated* artifact. No external dependencies or credentials are bundled.

## Run order
1. Inspect `00_data_preparation.sql` for counts, keys, dates and source quality.
2. Run `01_data_cleaning.sql` to create staging, rejected, conflicting-key and clean tables.
3. Investigate rejected and conflicting records before accepting the clean population.
4. Run `02_data_processing.sql` to create one row per observed activity user-day.
5. Run `03_analysis.sql` and record actual outputs; require the duplicate checks to return zero rows and the row counts to match.
6. Recreate Tableau sheets from validated outputs. Do not reuse the screenshot as proof of corrected results.
7. Update `README_report.md` with verified values and explicit denominators before publishing findings.

## Important methodology
- Activity is the base population; optional sleep/weight are LEFT JOINed by user and date.
- Missing sleep and weight stay `NULL`, never zero.
- Conflicting duplicate keys are quarantined, not averaged or column-wise maximized.
- Correlation is association, not causation.
- Segmentation thresholds are descriptive conventions, not clinical standards.

See `README_data.md`, `README_sql.md`, `README_tableau.md`, `README_images.md`, and `README_report.md` for details. Educational reviews are distributed separately, not in this publication ZIP.
