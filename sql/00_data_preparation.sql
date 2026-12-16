-- BigQuery Standard SQL. Run each numbered script in ascending order.
-- Source tables assumed from submitted scripts; verify actual names before execution.
-- Source: `maximal-plate-492011-g5.fitbit_031226_041226.dailyActivity`, `maximal-plate-492011-g5.fitbit_031226_041226.sleepDay`, `maximal-plate-492011-g5.fitbit_031226_041226.raw_weightInfo`.
SELECT 'activity' AS source, COUNT(*) AS rows, COUNT(DISTINCT CAST(Id AS STRING)) AS users
FROM `maximal-plate-492011-g5.fitbit_031226_041226.dailyActivity`
UNION ALL SELECT 'sleep', COUNT(*), COUNT(DISTINCT CAST(Id AS STRING)) FROM `maximal-plate-492011-g5.fitbit_031226_041226.sleepDay`
UNION ALL SELECT 'weight', COUNT(*), COUNT(DISTINCT CAST(Id AS STRING)) FROM `maximal-plate-492011-g5.fitbit_031226_041226.raw_weightInfo`;

SELECT MIN(SAFE.PARSE_DATE('%m/%d/%Y', CAST(ActivityDate AS STRING))) AS min_date,
       MAX(SAFE.PARSE_DATE('%m/%d/%Y', CAST(ActivityDate AS STRING))) AS max_date,
       COUNTIF(SAFE.PARSE_DATE('%m/%d/%Y', CAST(ActivityDate AS STRING)) IS NULL) AS invalid_dates
FROM `maximal-plate-492011-g5.fitbit_031226_041226.dailyActivity`;

SELECT CAST(Id AS STRING) AS user_id, ActivityDate, COUNT(*) AS row_count
FROM `maximal-plate-492011-g5.fitbit_031226_041226.dailyActivity`
GROUP BY 1,2 HAVING COUNT(*)>1 ORDER BY row_count DESC;

SELECT CAST(Id AS STRING) AS user_id, SleepDay, COUNT(*) AS row_count
FROM `maximal-plate-492011-g5.fitbit_031226_041226.sleepDay`
GROUP BY 1,2 HAVING COUNT(*)>1 ORDER BY row_count DESC;

SELECT COUNTIF(SAFE_CAST(TotalSteps AS INT64)<0) AS negative_steps,
       COUNTIF(SAFE_CAST(Calories AS INT64)<0) AS negative_calories,
       COUNTIF(TotalSteps IS NULL) AS missing_steps,
       COUNTIF(Calories IS NULL) AS missing_calories
FROM `maximal-plate-492011-g5.fitbit_031226_041226.dailyActivity`;

SELECT CAST(Id AS STRING) AS user_id, COUNT(DISTINCT ActivityDate) AS observed_days
FROM `maximal-plate-492011-g5.fitbit_031226_041226.dailyActivity`
GROUP BY 1 ORDER BY observed_days, user_id;
