# Bellabeat Smart Device Usage Analysis

## Objective
Explore daily activity, sleep recording, and weight recording patterns in a historical Fitbit sample as an exploratory input to Bellabeat marketing hypotheses. Fitbit participants are not verified Bellabeat customers; no retention or product-effect claim can be inferred.

## Inputs and tools
BigQuery Standard SQL; source table names assumed from the original project: `dailyActivity`, `sleepDay`, `raw_weightInfo` in dataset `maximal-plate-492011-g5.fitbit_031226_041226`. 

## Run order
1. Inspect `00_data_preparation.sql` for counts, keys, dates and source quality.
2. Run `01_data_cleaning.sql` to create staging, rejected, conflicting-key and clean tables.
3. Investigate rejected and conflicting records before accepting the clean population.
4. Run `02_data_processing.sql` to create one row per observed activity user-day.
5. Run `03_analysis.sql` and record actual outputs; require the duplicate checks to return zero rows and the row counts to match.
6. Recreate Tableau sheets from validated outputs.

See `README_data.md`, `README_sql.md`, `README_tableau.md`, `README_images.md`, and `README_report.md` for details. Educational reviews are distributed separately, not in this publication ZIP.
