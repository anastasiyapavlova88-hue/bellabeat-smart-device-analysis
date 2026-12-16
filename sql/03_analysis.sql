-- Execute after 00, 01 and 02. Results are NOT precomputed in this repository.
-- Population and missingness; no NULL-to-zero imputation.
SELECT COUNT(*) AS activity_user_days,COUNT(DISTINCT user_id) AS users,
 COUNTIF(has_sleep_record) AS recorded_sleep_days,
 COUNTIF(NOT has_sleep_record) AS days_without_sleep_record,
 COUNTIF(has_weight_record) AS recorded_weight_days,
 COUNTIF(NOT has_weight_record) AS days_without_weight_record
FROM `maximal-plate-492011-g5.fitbit_031226_041226.user_daily_summary`;

SELECT ROUND(AVG(total_steps),0) AS avg_daily_steps,
 ROUND(AVG(calories),0) AS avg_daily_calories,
 ROUND(AVG(minutes_asleep)/60,2) AS avg_recorded_sleep_hours,
 COUNT(minutes_asleep) AS valid_sleep_observations,
 ROUND(AVG(sedentary_minutes)/60,2) AS avg_sedentary_hours
FROM `maximal-plate-492011-g5.fitbit_031226_041226.user_daily_summary`;

-- Segment users using observed daily mean steps; categories are mutually exclusive.
-- Thresholds are descriptive conventions, NOT medical classifications.
CREATE OR REPLACE TABLE `maximal-plate-492011-g5.fitbit_031226_041226.user_activity_level` AS
WITH user_means AS (
 SELECT user_id,AVG(total_steps) AS avg_steps,COUNT(*) AS observed_days
 FROM `maximal-plate-492011-g5.fitbit_031226_041226.daily_activity_clean` GROUP BY 1
)
SELECT user_id,avg_steps,observed_days,
 CASE WHEN avg_steps<5000 THEN 'sedentary'
      WHEN avg_steps<7500 THEN 'low_active'
      WHEN avg_steps<10000 THEN 'somewhat_active'
      ELSE 'active' END AS activity_level
FROM user_means;

SELECT activity_level,COUNT(*) AS users
FROM `maximal-plate-492011-g5.fitbit_031226_041226.user_activity_level` GROUP BY 1 ORDER BY users DESC;

SELECT COUNT(*) AS observed_user_days,
 ROUND(CORR(total_steps,calories),3) AS steps_calories_corr,
 COUNTIF(minutes_asleep IS NOT NULL) AS sleep_pairs,
 ROUND(CORR(IF(minutes_asleep IS NOT NULL,total_steps,NULL),minutes_asleep),3)
 AS steps_sleep_corr
FROM `maximal-plate-492011-g5.fitbit_031226_041226.user_daily_summary`;

SELECT FORMAT_DATE('%A',activity_date) AS weekday,
 EXTRACT(DAYOFWEEK FROM activity_date) AS weekday_number,
 COUNT(*) AS observed_user_days,ROUND(AVG(total_steps),0) AS avg_steps
FROM `maximal-plate-492011-g5.fitbit_031226_041226.user_daily_summary`
GROUP BY 1,2 ORDER BY weekday_number;

SELECT FORMAT_DATE('%Y-%m',activity_date) AS month,
 COUNT(*) AS observed_user_days,COUNT(DISTINCT activity_date) AS calendar_days_observed,
 ROUND(AVG(very_active_minutes),1) AS avg_very_active_minutes,
 ROUND(AVG(fairly_active_minutes),1) AS avg_fairly_active_minutes,
 ROUND(AVG(lightly_active_minutes),1) AS avg_lightly_active_minutes,
 ROUND(AVG(sedentary_minutes),1) AS avg_sedentary_minutes
FROM `maximal-plate-492011-g5.fitbit_031226_041226.user_daily_summary`
GROUP BY 1 ORDER BY month;

-- Validation: these queries should return zero rows.
SELECT user_id,activity_date,COUNT(*) AS n
FROM `maximal-plate-492011-g5.fitbit_031226_041226.user_daily_summary` GROUP BY 1,2 HAVING n>1;
SELECT user_id,activity_date,minutes_asleep,time_in_bed
FROM `maximal-plate-492011-g5.fitbit_031226_041226.user_daily_summary`
WHERE minutes_asleep<0 OR minutes_asleep>time_in_bed;
-- This check should return identical counts.
SELECT (SELECT COUNT(*) FROM `maximal-plate-492011-g5.fitbit_031226_041226.daily_activity_clean`) AS cleaned_activity_days,
 (SELECT COUNT(*) FROM `maximal-plate-492011-g5.fitbit_031226_041226.user_daily_summary`) AS summary_days;
-- Review quarantine volumes; investigate before publication.
SELECT 'activity_rejected' AS issue,COUNT(*) AS rows FROM `maximal-plate-492011-g5.fitbit_031226_041226.activity_rejected`
UNION ALL SELECT 'activity_conflicting_keys',COUNT(*) FROM `maximal-plate-492011-g5.fitbit_031226_041226.activity_conflicting_keys`
UNION ALL SELECT 'sleep_rejected',COUNT(*) FROM `maximal-plate-492011-g5.fitbit_031226_041226.sleep_rejected`
UNION ALL SELECT 'sleep_conflicting_keys',COUNT(*) FROM `maximal-plate-492011-g5.fitbit_031226_041226.sleep_conflicting_keys`
UNION ALL SELECT 'weight_rejected',COUNT(*) FROM `maximal-plate-492011-g5.fitbit_031226_041226.weight_rejected`
UNION ALL SELECT 'weight_conflicting_keys',COUNT(*) FROM `maximal-plate-492011-g5.fitbit_031226_041226.weight_conflicting_keys`;
