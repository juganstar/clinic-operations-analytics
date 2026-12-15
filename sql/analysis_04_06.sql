-- Analysis 04: Clinic performance
-- No-show denominator: all recorded appointments, including cancellations and reschedules.
SELECT
    c.clinic_name,
    COUNT(*) AS total_appointments,
    COUNT(*) FILTER (WHERE a.status = 'no_show') AS total_no_shows,
    ROUND(100.0 * COUNT(*) FILTER (WHERE a.status = 'no_show') / COUNT(*), 2) AS no_show_rate,
    COALESCE(SUM(a.appointment_fee) FILTER (WHERE a.status = 'no_show'), 0) AS potential_lost_revenue,
    ROUND(100.0 * COUNT(r.reminder_id) / COUNT(*), 2) AS reminder_coverage,
    ROUND(100.0 * COUNT(*) FILTER (WHERE r.status = 'failed') / NULLIF(COUNT(r.reminder_id), 0), 2) AS reminder_failure_rate
FROM appointments AS a
JOIN professionals AS p ON a.professional_id = p.professional_id
JOIN clinics AS c ON p.clinic_id = c.clinic_id
LEFT JOIN reminders AS r ON a.appointment_id = r.appointment_id
GROUP BY c.clinic_id, c.clinic_name
ORDER BY no_show_rate DESC;

-- Analysis 05: Central Medical deep dive
SELECT
    s.specialty_name,
    a.appointment_fee,
    COUNT(*) AS reminder_attempts,
    COUNT(*) FILTER (WHERE r.status = 'delivered') AS delivered_reminders,
    COUNT(*) FILTER (WHERE r.status = 'failed') AS failed_reminders,
    COUNT(*) FILTER (WHERE r.status = 'sent') AS unconfirmed_deliveries,
    COUNT(*) FILTER (
        WHERE r.attempted_at IS NULL
           OR r.attempted_at < a.booked_at
           OR r.attempted_at >= a.scheduled_at
    ) AS invalid_reminder_timing,
    COUNT(*) FILTER (WHERE a.status = 'no_show' AND r.status = 'delivered') AS no_shows_after_delivery,
    ROUND(100.0 * COUNT(*) FILTER (WHERE a.status = 'no_show' AND r.status = 'delivered')
        / NULLIF(COUNT(*) FILTER (WHERE r.status = 'delivered'), 0), 2) AS no_show_rate_after_delivery,
    COALESCE(SUM(a.appointment_fee) FILTER (WHERE a.status = 'no_show' AND r.status = 'delivered'), 0) AS potential_lost_revenue
FROM appointments AS a
JOIN professionals AS p ON a.professional_id = p.professional_id
JOIN clinics AS c ON p.clinic_id = c.clinic_id
JOIN specialties AS s ON p.specialty_id = s.specialty_id
JOIN reminders AS r ON a.appointment_id = r.appointment_id
WHERE c.clinic_name = 'Central Medical'
GROUP BY s.specialty_name, a.appointment_fee
ORDER BY no_show_rate_after_delivery DESC;

-- Analysis 06: Reminder channel performance
SELECT
    CASE WHEN c.clinic_name = 'Central Medical' THEN 'Central Medical'
         ELSE 'Other clinics' END AS clinic_group,
    r.channel,
    COUNT(*) AS reminder_attempts,
    COUNT(*) FILTER (WHERE r.status = 'delivered') AS delivered,
    COUNT(*) FILTER (WHERE r.status = 'failed') AS failed,
    COUNT(*) FILTER (WHERE r.status = 'sent') AS unconfirmed,
    ROUND(100.0 * COUNT(*) FILTER (WHERE r.status = 'delivered') / COUNT(*), 2) AS delivery_rate,
    ROUND(100.0 * COUNT(*) FILTER (WHERE r.status = 'failed') / COUNT(*), 2) AS failure_rate,
    COUNT(*) FILTER (WHERE a.status = 'no_show' AND r.status = 'delivered') AS no_shows_after_delivery,
    ROUND(100.0 * COUNT(*) FILTER (WHERE a.status = 'no_show' AND r.status = 'delivered')
        / NULLIF(COUNT(*) FILTER (WHERE r.status = 'delivered'), 0), 2) AS no_show_rate_after_delivery
FROM appointments AS a
JOIN professionals AS p ON a.professional_id = p.professional_id
JOIN clinics AS c ON p.clinic_id = c.clinic_id
JOIN reminders AS r ON a.appointment_id = r.appointment_id
GROUP BY clinic_group, r.channel
ORDER BY clinic_group, no_show_rate_after_delivery DESC;
