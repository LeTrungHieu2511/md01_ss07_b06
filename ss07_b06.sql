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
--1
INSERT INTO patients(full_name, phone, city, symptoms)
VALUES
('Nguyễn Văn A','0901111111','Hà Nội',ARRAY['Sốt','Ho']),
('Trần Thị B','0902222222','Hải Phòng',ARRAY['Đau đầu']),
('Lê Văn C','0903333333','Đà Nẵng',ARRAY['Ho']),
('Phạm Thị D','0904444444','Hồ Chí Minh',ARRAY['Sốt','Mệt']),
('Hoàng Văn E','0905555555','Cần Thơ',ARRAY['Đau bụng']);

INSERT INTO doctors(full_name, department)
VALUES
('BS Nguyễn A','Nội'),
('BS Trần B','Ngoại'),
('BS Lê C','Tai Mũi Họng'),
('BS Phạm D','Tim mạch'),
('BS Hoàng E','Nhi');

INSERT INTO appointments(patient_id,doctor_id,appointment_date,diagnosis,fee)
VALUES
(1,1,'2024-10-01','Cảm cúm',300000),
(2,2,'2024-10-02','Đau dạ dày',450000),
(3,3,'2024-10-03','Viêm họng',350000),
(4,4,'2024-10-04','Tim mạch',800000),
(5,5,'2024-10-05','Sốt virus',400000),
(1,2,'2024-10-06','Tái khám',500000),
(2,3,'2024-10-07','Viêm họng',350000),
(3,4,'2024-10-08','Khám tim',900000),
(4,5,'2024-10-09','Khám nhi',250000),
(5,1,'2024-10-10','Đau bụng',600000);
  
-- 2.
CREATE EXTENSION IF NOT EXISTS btree_gist;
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
--a
CREATE VIEW vw_top_3_patient_high_fee AS
SELECT p.*
FROM patients p
         JOIN appointments a on p.patient_id = a.patient_id
GROUP BY p.patient_id ORDER BY SUM(a.fee) DESC LIMIT 3;

SELECT * FROM vw_top_3_patient_high_fee;
--b
CREATE VIEW vw_total_visit_doctor AS
SELECT
    d.doctor_id,
    d.full_name,
    COUNT(a.appointment_id) AS total_visits
FROM doctors d
LEFT JOIN appointments a
ON d.doctor_id = a.doctor_id
GROUP BY d.doctor_id,d.full_name;
--5
CREATE VIEW vw_patients AS
SELECT
    patient_id,
    full_name,
    city
FROM patients;

--a
UPDATE vw_patients
SET city='Hà Nam'
WHERE patient_id=1;

SELECT * FROM patients;