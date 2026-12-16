-- BigQuery Standard SQL. Canonical grain: one user per calendar day.
-- Ambiguous conflicting duplicate keys are quarantined, NOT merged using column-wise MAX.
CREATE OR REPLACE TABLE `maximal-plate-492011-g5.fitbit_031226_041226.activity_stage` AS
SELECT SAFE_CAST(Id AS INT64) AS user_id,
 SAFE.PARSE_DATE('%m/%d/%Y', CAST(ActivityDate AS STRING)) AS activity_date,
 SAFE_CAST(TotalSteps AS INT64) AS total_steps,
 SAFE_CAST(TotalDistance AS FLOAT64) AS total_distance,
 SAFE_CAST(VeryActiveMinutes AS INT64) AS very_active_minutes,
 SAFE_CAST(FairlyActiveMinutes AS INT64) AS fairly_active_minutes,
 SAFE_CAST(LightlyActiveMinutes AS INT64) AS lightly_active_minutes,
 SAFE_CAST(SedentaryMinutes AS INT64) AS sedentary_minutes,
 SAFE_CAST(Calories AS INT64) AS calories
FROM `maximal-plate-492011-g5.fitbit_031226_041226.dailyActivity`;

CREATE OR REPLACE TABLE `maximal-plate-492011-g5.fitbit_031226_041226.activity_rejected` AS
SELECT * FROM `maximal-plate-492011-g5.fitbit_031226_041226.activity_stage`
WHERE user_id IS NULL OR activity_date IS NULL OR total_steps IS NULL OR calories IS NULL
 OR total_steps<0 OR calories<0 OR total_distance<0 OR very_active_minutes<0
 OR fairly_active_minutes<0 OR lightly_active_minutes<0 OR sedentary_minutes<0;

CREATE OR REPLACE TABLE `maximal-plate-492011-g5.fitbit_031226_041226.activity_conflicting_keys` AS
SELECT user_id,activity_date,COUNT(*) AS source_rows,
 COUNT(DISTINCT TO_JSON_STRING(STRUCT(total_steps,total_distance,very_active_minutes,
 fairly_active_minutes,lightly_active_minutes,sedentary_minutes,calories))) AS versions
FROM `maximal-plate-492011-g5.fitbit_031226_041226.activity_stage`
WHERE user_id IS NOT NULL AND activity_date IS NOT NULL
GROUP BY 1,2 HAVING versions>1;

CREATE OR REPLACE TABLE `maximal-plate-492011-g5.fitbit_031226_041226.daily_activity_clean` AS
SELECT DISTINCT a.* FROM `maximal-plate-492011-g5.fitbit_031226_041226.activity_stage` a
LEFT JOIN `maximal-plate-492011-g5.fitbit_031226_041226.activity_conflicting_keys` c USING(user_id,activity_date)
WHERE c.user_id IS NULL AND a.user_id IS NOT NULL AND a.activity_date IS NOT NULL
 AND a.total_steps IS NOT NULL AND a.calories IS NOT NULL
 AND a.total_steps>=0 AND a.calories>=0
 AND (a.total_distance IS NULL OR a.total_distance>=0)
 AND (a.very_active_minutes IS NULL OR a.very_active_minutes>=0)
 AND (a.fairly_active_minutes IS NULL OR a.fairly_active_minutes>=0)
 AND (a.lightly_active_minutes IS NULL OR a.lightly_active_minutes>=0)
 AND (a.sedentary_minutes IS NULL OR a.sedentary_minutes>=0);

CREATE OR REPLACE TABLE `maximal-plate-492011-g5.fitbit_031226_041226.sleep_stage` AS
SELECT SAFE_CAST(Id AS INT64) AS user_id,
 DATE(SAFE.PARSE_TIMESTAMP('%m/%d/%Y %I:%M:%S %p', CAST(SleepDay AS STRING))) AS sleep_date,
 SAFE_CAST(TotalSleepRecords AS INT64) AS sleep_records,
 SAFE_CAST(TotalMinutesAsleep AS INT64) AS minutes_asleep,
 SAFE_CAST(TotalTimeInBed AS INT64) AS time_in_bed
FROM `maximal-plate-492011-g5.fitbit_031226_041226.sleepDay`;

CREATE OR REPLACE TABLE `maximal-plate-492011-g5.fitbit_031226_041226.sleep_rejected` AS
SELECT * FROM `maximal-plate-492011-g5.fitbit_031226_041226.sleep_stage`
WHERE user_id IS NULL OR sleep_date IS NULL OR minutes_asleep IS NULL
 OR time_in_bed IS NULL OR minutes_asleep<0 OR time_in_bed<0
 OR minutes_asleep>time_in_bed OR sleep_records<0;

CREATE OR REPLACE TABLE `maximal-plate-492011-g5.fitbit_031226_041226.sleep_conflicting_keys` AS
SELECT user_id,sleep_date,COUNT(*) AS source_rows,
 COUNT(DISTINCT TO_JSON_STRING(STRUCT(sleep_records,minutes_asleep,time_in_bed))) AS versions
FROM `maximal-plate-492011-g5.fitbit_031226_041226.sleep_stage` WHERE user_id IS NOT NULL AND sleep_date IS NOT NULL
GROUP BY 1,2 HAVING versions>1;

CREATE OR REPLACE TABLE `maximal-plate-492011-g5.fitbit_031226_041226.sleep_day_clean` AS
SELECT DISTINCT s.* FROM `maximal-plate-492011-g5.fitbit_031226_041226.sleep_stage` s
LEFT JOIN `maximal-plate-492011-g5.fitbit_031226_041226.sleep_conflicting_keys` c USING(user_id,sleep_date)
WHERE c.user_id IS NULL AND s.user_id IS NOT NULL AND s.sleep_date IS NOT NULL
 AND s.minutes_asleep IS NOT NULL AND s.time_in_bed IS NOT NULL
 AND s.minutes_asleep>=0 AND s.time_in_bed>=s.minutes_asleep
 AND (s.sleep_records IS NULL OR s.sleep_records>=0);

CREATE OR REPLACE TABLE `maximal-plate-492011-g5.fitbit_031226_041226.weight_stage` AS
SELECT SAFE_CAST(Id AS INT64) AS user_id,
 DATE(SAFE.PARSE_TIMESTAMP('%m/%d/%Y %I:%M:%S %p', CAST(Date AS STRING))) AS weight_date,
 SAFE_CAST(WeightKg AS FLOAT64) AS weight_kg,
 SAFE_CAST(BMI AS FLOAT64) AS bmi
FROM `maximal-plate-492011-g5.fitbit_031226_041226.raw_weightInfo`;

CREATE OR REPLACE TABLE `maximal-plate-492011-g5.fitbit_031226_041226.weight_rejected` AS
SELECT * FROM `maximal-plate-492011-g5.fitbit_031226_041226.weight_stage`
WHERE user_id IS NULL OR weight_date IS NULL OR weight_kg IS NULL
 OR weight_kg<=0 OR bmi<=0;

CREATE OR REPLACE TABLE `maximal-plate-492011-g5.fitbit_031226_041226.weight_conflicting_keys` AS
SELECT user_id,weight_date,COUNT(*) AS source_rows,
 COUNT(DISTINCT TO_JSON_STRING(STRUCT(weight_kg,bmi))) AS versions
FROM `maximal-plate-492011-g5.fitbit_031226_041226.weight_stage` WHERE user_id IS NOT NULL AND weight_date IS NOT NULL
GROUP BY 1,2 HAVING versions>1;

CREATE OR REPLACE TABLE `maximal-plate-492011-g5.fitbit_031226_041226.weight_log_clean` AS
SELECT DISTINCT w.* FROM `maximal-plate-492011-g5.fitbit_031226_041226.weight_stage` w
LEFT JOIN `maximal-plate-492011-g5.fitbit_031226_041226.weight_conflicting_keys` c USING(user_id,weight_date)
WHERE c.user_id IS NULL AND w.user_id IS NOT NULL AND w.weight_date IS NOT NULL
 AND w.weight_kg>0 AND (w.bmi IS NULL OR w.bmi>0);
