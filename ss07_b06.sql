CREATE DATABASE db_ex_xuat_sac_02_ss07;

CREATE TABLE patients
(
    patient_id SERIAL PRIMARY KEY,
    full_name  VARCHAR(100),
    phone      VARCHAR(20),
    city       VARCHAR(50),
    symptoms   TEXT[]
);

CREATE TABLE doctors
(
    doctor_id  SERIAL PRIMARY KEY,
    full_name  VARCHAR(100),
    department VARCHAR(50)
);

CREATE TABLE appointments
(
    appointment_id   SERIAL PRIMARY KEY,
    patient_id       INT REFERENCES patients (patient_id),
    doctor_id        INT REFERENCES doctors (doctor_id),
    appointment_date DATE,
    diagnosis        VARCHAR(200),
    fee              NUMERIC(10, 2)
);

-- 2.
-- B-tree
CREATE INDEX idx_patients_phone ON patients (phone);
-- Hash
CREATE INDEX idx_patients_city ON patients USING hash (city);
-- Gin
CREATE INDEX idx_patients_symptons ON patients USING gin (symptoms);
-- Gist
CREATE INDEX idx_appointment_fee ON appointments USING gist (fee);

-- 3.
CREATE INDEX idx_appointment_date ON appointments (appointment_date);
CLUSTER appointments USING idx_appointment_date;

-- 4.
CREATE VIEW vw_top_3_patient_high_fee AS
SELECT p.*
FROM patients p
         JOIN appointments a on p.patient_id = a.patient_id
GROUP BY p.patient_id ORDER BY SUM(a.fee) DESC LIMIT 3;

SELECT * FROM vw_top_3_patient_high_fee;