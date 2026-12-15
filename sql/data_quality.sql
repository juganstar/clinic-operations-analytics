-- Analysis 07: Data quality audit (read-only).
SELECT '01 - Missing appointment data' AS quality_check, COUNT(*) AS issues_found
FROM appointments
WHERE patient_id IS NULL OR professional_id IS NULL OR booked_at IS NULL
   OR scheduled_at IS NULL OR appointment_fee IS NULL OR duration_minutes IS NULL OR status IS NULL
UNION ALL
SELECT '02 - Duplicate appointment IDs', COUNT(*) - COUNT(DISTINCT appointment_id)
FROM appointments
UNION ALL
SELECT '03 - Missing patient reference', COUNT(*)
FROM appointments a LEFT JOIN patients p ON a.patient_id = p.patient_id
WHERE p.patient_id IS NULL
UNION ALL
SELECT '04 - Missing professional reference', COUNT(*)
FROM appointments a LEFT JOIN professionals p ON a.professional_id = p.professional_id
WHERE p.professional_id IS NULL
UNION ALL
SELECT '05 - Negative appointment fees', COUNT(*) FROM appointments WHERE appointment_fee < 0
UNION ALL
SELECT '06 - Invalid appointment duration', COUNT(*) FROM appointments WHERE duration_minutes <= 0
UNION ALL
SELECT '07 - Invalid appointment dates', COUNT(*) FROM appointments WHERE booked_at > scheduled_at
UNION ALL
SELECT '08 - Invalid appointment status', COUNT(*) FROM appointments
WHERE status IS NULL OR status NOT IN ('completed', 'no_show', 'cancelled', 'rescheduled')
UNION ALL
SELECT '09 - Duplicate reminders per appointment', COUNT(*) - COUNT(DISTINCT appointment_id)
FROM reminders
UNION ALL
SELECT '10 - Orphan reminders', COUNT(*)
FROM reminders r LEFT JOIN appointments a ON r.appointment_id = a.appointment_id
WHERE a.appointment_id IS NULL
UNION ALL
SELECT '11 - Invalid reminder status', COUNT(*) FROM reminders
WHERE status IS NULL OR status NOT IN ('sent', 'delivered', 'failed')
UNION ALL
SELECT '12 - Invalid reminder timing', COUNT(*)
FROM reminders r JOIN appointments a ON r.appointment_id = a.appointment_id
WHERE r.attempted_at IS NULL OR r.attempted_at < a.booked_at OR r.attempted_at >= a.scheduled_at
UNION ALL
SELECT '13 - Overlapping completed appointment pairs', COUNT(*)
FROM appointments a JOIN appointments b
    ON a.professional_id = b.professional_id
    AND a.appointment_id < b.appointment_id
    AND a.scheduled_at < b.scheduled_at + b.duration_minutes * INTERVAL '1 minute'
    AND b.scheduled_at < a.scheduled_at + a.duration_minutes * INTERVAL '1 minute'
WHERE a.status = 'completed' AND b.status = 'completed'
ORDER BY quality_check;

-- Analysis 08: Quantify distinct completed appointments affected by overlap.
WITH overlap_pairs AS (
    SELECT a.appointment_id AS first_id, b.appointment_id AS second_id
    FROM appointments a JOIN appointments b
        ON a.professional_id = b.professional_id
        AND a.appointment_id < b.appointment_id
        AND a.scheduled_at < b.scheduled_at + b.duration_minutes * INTERVAL '1 minute'
        AND b.scheduled_at < a.scheduled_at + a.duration_minutes * INTERVAL '1 minute'
    WHERE a.status = 'completed' AND b.status = 'completed'
),
affected_appointments AS (
    SELECT first_id AS appointment_id FROM overlap_pairs
    UNION
    SELECT second_id FROM overlap_pairs
)
SELECT COUNT(*) AS total_completed,
       (SELECT COUNT(*) FROM overlap_pairs) AS overlapping_pairs,
       (SELECT COUNT(*) FROM affected_appointments) AS affected_appointments,
       ROUND(100.0 * (SELECT COUNT(*) FROM affected_appointments)
             / NULLIF(COUNT(*), 0), 2) AS affected_percentage
FROM appointments
WHERE status = 'completed';
