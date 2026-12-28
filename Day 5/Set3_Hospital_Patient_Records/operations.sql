USE hospital_records;

-- INSERT a new patient.
INSERT INTO patients (patient_name, address, phone)
VALUES ('Kavin M', '5 New Road, Madurai', '8222220011');

-- UPDATE a patient's address.
UPDATE patients
SET address = '10 Updated Road, Madurai'
WHERE patient_id = 1;

-- DELETE the extra patient inserted above.
DELETE FROM patients
WHERE phone = '8222220011';

-- Retrieve patients who visited in December 2026.
SELECT DISTINCT p.patient_id, p.patient_name, v.visit_date
FROM patients p
JOIN visits v ON p.patient_id = v.patient_id
WHERE v.visit_date >= '2026-12-01'
  AND v.visit_date < '2027-01-01';

-- Retrieve doctors by department.
SELECT d.doctor_name, dep.department_name
FROM doctors d
JOIN departments dep ON d.department_id = dep.department_id
WHERE dep.department_name = 'Cardiology';

-- Create a separate user-defined database.
CREATE DATABASE IF NOT EXISTS hospital_practice;
SHOW DATABASES LIKE 'hospital_practice';

-- Create and rename a simple table in the practice database.
USE hospital_practice;
CREATE TABLE patient_note_temp (
    note_id INT AUTO_INCREMENT PRIMARY KEY,
    note_text VARCHAR(100)
);
RENAME TABLE patient_note_temp TO patient_notes;
SHOW TABLES;

-- Return to the main assignment database.
USE hospital_records;
