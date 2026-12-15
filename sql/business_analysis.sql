SELECT COUNT(*) AS total_no_shows, AVG(duration_minutes) AS average_duration, SUM(duration_minutes) AS potential_lost_minutes, SUM(appointment_fee) AS potential_lost_revenue FROM appointments WHERE status = 'no_show';

-- Analysis 02: No-show impact by appointment price.
SELECT appointment_fee, COUNT(*) AS total_appointments, COUNT(*) FILTER (WHERE status = 'no_show') AS total_no_shows, SUM(appointment_fee) FILTER (WHERE status = 'no_show') AS potential_lost_revenue, ROUND(100.0 * COUNT(*) FILTER (WHERE status = 'no_show') / COUNT(*), 2) AS no_show_rate FROM appointments GROUP BY appointment_fee ORDER BY potential_lost_revenue DESC;

-- Analysis 03: No-show rates by reminder status.
SELECT CASE WHEN r.reminder_id IS NULL THEN 'No reminder' WHEN r.status = 'delivered' THEN 'Delivered' WHEN r.status = 'sent' THEN 'Sent' WHEN r.status = 'failed' THEN 'Failed' ELSE 'Unknown' END AS reminder_group, COUNT(*) AS total_appointments, COUNT(*) FILTER (WHERE a.status = 'no_show') AS total_no_shows, ROUND(100.0 * COUNT(*) FILTER (WHERE a.status = 'no_show') / COUNT(*), 2) AS no_show_rate, COALESCE(SUM(a.appointment_fee) FILTER (WHERE a.status = 'no_show'), 0) AS potential_lost_revenue FROM appointments AS a LEFT JOIN reminders AS r ON a.appointment_id = r.appointment_id GROUP BY reminder_group ORDER BY no_show_rate DESC;
