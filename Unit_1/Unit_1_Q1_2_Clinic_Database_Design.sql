-- Unit Number: 1 | Question Number: 1.2
-- Practical Title: Relational Database Design for a Clinic
-- Platform: PostgreSQL

DROP DATABASE IF EXISTS clinic_db;
CREATE DATABASE clinic_db;
USE clinic_db;

CREATE TABLE Patient (
    patient_id INTEGER AUTO_INCREMENT PRIMARY KEY,
    full_name VARCHAR(100) NOT NULL,
    date_of_birth DATE NOT NULL,
    phone VARCHAR(20) UNIQUE
);

CREATE TABLE Doctor (
    doctor_id INTEGER AUTO_INCREMENT PRIMARY KEY,
    doctor_name VARCHAR(100) NOT NULL,
    specialization VARCHAR(80) NOT NULL
);

CREATE TABLE Appointment (
    appointment_id INTEGER AUTO_INCREMENT PRIMARY KEY,
    patient_id INTEGER NOT NULL REFERENCES Patient(patient_id),
    doctor_id INTEGER NOT NULL REFERENCES Doctor(doctor_id),
    appointment_at TIMESTAMP NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'Scheduled'
        CHECK (status IN ('Scheduled','Completed','Cancelled')),
    UNIQUE (doctor_id, appointment_at)
);

CREATE TABLE Prescription (
    prescription_id INTEGER AUTO_INCREMENT PRIMARY KEY,
    appointment_id INTEGER NOT NULL REFERENCES Appointment(appointment_id),
    medicine_name VARCHAR(100) NOT NULL,
    dosage VARCHAR(80) NOT NULL
);

CREATE TABLE Billing (
    bill_id INTEGER AUTO_INCREMENT PRIMARY KEY,
    appointment_id INTEGER NOT NULL UNIQUE REFERENCES Appointment(appointment_id),
    amount DECIMAL(10,2) NOT NULL CHECK (amount >= 0),
    paid BOOLEAN NOT NULL DEFAULT FALSE
);

INSERT INTO Patient (full_name, date_of_birth, phone) VALUES
('Meera Joshi', '1998-04-12', '9000000001'),
('Rohan Verma', '1989-09-25', '9000000002');

INSERT INTO Doctor (doctor_name, specialization) VALUES
('Dr. Ananya Rao', 'General Medicine'),
('Dr. Vivek Shah', 'Dermatology');

INSERT INTO Appointment (patient_id, doctor_id, appointment_at, status) VALUES
(1, 1, '2026-12-22 10:00', 'Scheduled'),
(2, 2, '2026-12-22 11:00', 'Completed');

INSERT INTO Prescription (appointment_id, medicine_name, dosage) VALUES
(2, 'Example Medicine A', 'As directed by doctor');

INSERT INTO Billing (appointment_id, amount, paid) VALUES
(1, 500.00, FALSE), (2, 750.00, TRUE);

-- Appointment register.
SELECT a.appointment_id, p.full_name AS patient, d.doctor_name AS doctor,
       a.appointment_at, a.status
FROM Appointment a
JOIN Patient p ON p.patient_id = a.patient_id
JOIN Doctor d ON d.doctor_id = a.doctor_id
ORDER BY a.appointment_at;

-- Schema vs instance:
-- Schema = table definitions, columns, data types and constraints.
-- Instance = rows currently stored in those tables.
-- A DBMS helps reduce duplicated data, enforce constraints, control access,
-- coordinate concurrent users and support backup/recovery.
