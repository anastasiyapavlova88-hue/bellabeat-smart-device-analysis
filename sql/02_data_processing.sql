-- Preserve the full cleaned activity population; optional measurements remain NULL.
CREATE OR REPLACE TABLE `maximal-plate-492011-g5.fitbit_031226_041226.user_daily_summary` AS
SELECT a.user_id,a.activity_date,a.total_steps,a.total_distance,
 a.very_active_minutes,a.fairly_active_minutes,a.lightly_active_minutes,
 a.sedentary_minutes,a.calories,
 s.minutes_asleep,s.time_in_bed,s.sleep_records,
 w.weight_kg,w.bmi,
 s.user_id IS NOT NULL AS has_sleep_record,
 w.user_id IS NOT NULL AS has_weight_record
FROM `maximal-plate-492011-g5.fitbit_031226_041226.daily_activity_clean` a
LEFT JOIN `maximal-plate-492011-g5.fitbit_031226_041226.sleep_day_clean` s
 ON a.user_id=s.user_id AND a.activity_date=s.sleep_date
LEFT JOIN `maximal-plate-492011-g5.fitbit_031226_041226.weight_log_clean` w
 ON a.user_id=w.user_id AND a.activity_date=w.weight_date;
