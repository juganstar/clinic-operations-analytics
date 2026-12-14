BEGIN;

CREATE TABLE clinics (
    clinic_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    clinic_name VARCHAR(100) NOT NULL,
    city VARCHAR(100) NOT NULL
);

CREATE TABLE specialties (
    specialty_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    specialty_name VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE professionals (
    professional_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    clinic_id INTEGER NOT NULL REFERENCES clinics(clinic_id),
    specialty_id INTEGER NOT NULL REFERENCES specialties(specialty_id)
);

CREATE TABLE patients (
    patient_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    birth_year INTEGER NOT NULL,
    registration_date DATE NOT NULL
);

CREATE TABLE appointments (
    appointment_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    patient_id INTEGER NOT NULL REFERENCES patients(patient_id),
    professional_id INTEGER NOT NULL REFERENCES professionals(professional_id),
    booked_at TIMESTAMP NOT NULL,
    scheduled_at TIMESTAMP NOT NULL,
    duration_minutes INTEGER NOT NULL CHECK (duration_minutes > 0),
    appointment_fee NUMERIC(10,2) NOT NULL CHECK (appointment_fee >= 0),
    status VARCHAR(20) NOT NULL CHECK (
        status IN ('completed', 'no_show', 'cancelled', 'rescheduled')
    ),
    CHECK (booked_at <= scheduled_at)
);

CREATE TABLE reminders (
    reminder_id INTEGER GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    appointment_id INTEGER NOT NULL UNIQUE REFERENCES appointments(appointment_id),
    attempted_at TIMESTAMP NOT NULL,
    channel VARCHAR(20) NOT NULL CHECK (
        channel IN ('sms', 'email', 'whatsapp')
    ),
    status VARCHAR(20) NOT NULL CHECK (
        status IN ('sent', 'delivered', 'failed')
    )
);

COMMIT;
