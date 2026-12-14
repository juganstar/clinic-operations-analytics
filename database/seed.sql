BEGIN;

-- Prevent accidental duplicate data generation.
DO $$
BEGIN
    IF EXISTS (SELECT 1 FROM clinics)
       OR EXISTS (SELECT 1 FROM specialties)
       OR EXISTS (SELECT 1 FROM professionals)
       OR EXISTS (SELECT 1 FROM patients)
       OR EXISTS (SELECT 1 FROM appointments)
       OR EXISTS (SELECT 1 FROM reminders) THEN
        RAISE EXCEPTION 'Seed requires an empty database';
    END IF;
END $$;

SELECT setseed(0.42);

-- Clinics
INSERT INTO clinics (clinic_name, city)
VALUES
    ('Atlantic Health', 'Lisbon'),
    ('WestCare Clinic', 'Sintra'),
    ('Nova Health', 'Oeiras'),
    ('Central Medical', 'Cascais'),
    ('Horizon Clinic', 'Amadora');

-- Specialties
INSERT INTO specialties (specialty_name)
VALUES
    ('Physiotherapy'),
    ('Psychology'),
    ('Dentistry'),
    ('Nutrition'),
    ('General Medicine');

-- Professionals
INSERT INTO professionals (clinic_id, specialty_id)
SELECT c.clinic_id, s.specialty_id
FROM clinics c
CROSS JOIN specialties s
ORDER BY c.clinic_id, s.specialty_id;

-- Patients
INSERT INTO patients (birth_year, registration_date)
SELECT
    1945 + FLOOR(random() * 65)::integer,
    DATE '2023-01-01' + FLOOR(random() * 730)::integer
FROM generate_series(1, 2000);

-- Generate appointment scenarios.
CREATE TEMP TABLE seed_plan ON COMMIT DROP AS
WITH draws AS MATERIALIZED (
    SELECT
        g AS scenario_id,
        1 + FLOOR(random() * 2000)::integer AS patient_number,
        1 + FLOOR(random() * 25)::integer AS professional_number,
        TIMESTAMP '2025-01-01'
            + FLOOR(random() * 365) * INTERVAL '1 day'
            + (9 + FLOOR(random() * 10)) * INTERVAL '1 hour'
            + FLOOR(random() * 2) * INTERVAL '30 minutes'
            AS scheduled_at,
        2 + FLOOR(random() * 29)::integer AS lead_days,
        random() AS outcome_draw,
        random() AS delivery_draw,
        random() AS reminder_draw,
        (ARRAY['sms','email','whatsapp'])
            [1 + FLOOR(random() * 3)::integer] AS channel
    FROM generate_series(1, 15000) g
),
ranked AS (
    SELECT *,
        ROW_NUMBER() OVER (
            ORDER BY reminder_draw, scenario_id
        ) <= 12000 AS has_reminder
    FROM draws
),
mapped AS (
    SELECT
        r.*,
        p.patient_id,
        pr.professional_id,
        pr.clinic_id,
        pr.specialty_id,
        CASE
            WHEN NOT has_reminder THEN NULL
            WHEN delivery_draw < 0.08 THEN 'failed'
            WHEN delivery_draw < 0.23 THEN 'sent'
            ELSE 'delivered'
        END AS reminder_status
    FROM ranked r
    JOIN (
        SELECT patient_id,
            ROW_NUMBER() OVER (ORDER BY patient_id) AS rn
        FROM patients
    ) p ON p.rn = r.patient_number
    JOIN (
        SELECT *,
            ROW_NUMBER() OVER (ORDER BY professional_id) AS rn
        FROM professionals
    ) pr ON pr.rn = r.professional_number
)
SELECT
    nextval(pg_get_serial_sequence(
        'appointments', 'appointment_id'
    ))::integer AS appointment_id,
    *,
    CASE
        WHEN outcome_draw < 0.08 THEN 'cancelled'
        WHEN outcome_draw < 0.12 THEN 'rescheduled'
        WHEN outcome_draw < 0.12 + 0.05
            + (clinic_id % 5) * 0.025
            + CASE
                WHEN reminder_status IS NULL
                    OR reminder_status = 'failed' THEN 0.08
                ELSE 0
              END
            + CASE
                WHEN EXTRACT(HOUR FROM scheduled_at) >= 17
                THEN 0.05 ELSE 0
              END
        THEN 'no_show'
        ELSE 'completed'
    END AS appointment_status
FROM mapped;

-- Appointments
INSERT INTO appointments (
    appointment_id,
    patient_id,
    professional_id,
    booked_at,
    scheduled_at,
    duration_minutes,
    appointment_fee,
    status
)
OVERRIDING SYSTEM VALUE
SELECT
    appointment_id,
    patient_id,
    professional_id,
    scheduled_at - lead_days * INTERVAL '1 day',
    scheduled_at,
    CASE specialty_id % 5
        WHEN 1 THEN 45
        WHEN 2 THEN 60
        ELSE 30
    END,
    CASE specialty_id % 5
        WHEN 1 THEN 45
        WHEN 2 THEN 65
        WHEN 3 THEN 80
        WHEN 4 THEN 40
        ELSE 50
    END,
    appointment_status
FROM seed_plan;

-- Reminders
INSERT INTO reminders (
    appointment_id,
    attempted_at,
    channel,
    status
)
SELECT
    appointment_id,
    scheduled_at - INTERVAL '24 hours',
    channel,
    reminder_status
FROM seed_plan
WHERE has_reminder;

COMMIT;
