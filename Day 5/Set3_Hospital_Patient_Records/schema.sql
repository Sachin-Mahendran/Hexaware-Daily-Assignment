CREATE DATABASE IF NOT EXISTS hospital_records;
USE hospital_records;

CREATE TABLE patients (
    patient_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_name VARCHAR(80) NOT NULL,
    address VARCHAR(150) NOT NULL,
    phone VARCHAR(15) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE departments (
    department_id INT AUTO_INCREMENT PRIMARY KEY,
    department_name VARCHAR(60) NOT NULL UNIQUE
) ENGINE=InnoDB;

CREATE TABLE doctors (
    doctor_id INT AUTO_INCREMENT PRIMARY KEY,
    doctor_name VARCHAR(80) NOT NULL,
    department_id INT NOT NULL,
    CONSTRAINT fk_doctor_department FOREIGN KEY (department_id)
        REFERENCES departments(department_id)
) ENGINE=InnoDB;

CREATE TABLE visits (
    visit_id INT AUTO_INCREMENT PRIMARY KEY,
    patient_id INT NOT NULL,
    doctor_id INT NOT NULL,
    visit_date DATE NOT NULL,
    diagnosis VARCHAR(150) NOT NULL,
    prescription VARCHAR(150) NOT NULL,
    CONSTRAINT chk_visit_date CHECK
        (visit_date >= '2000-01-01' AND visit_date <= '2099-12-31'),
    CONSTRAINT fk_visit_patient FOREIGN KEY (patient_id)
        REFERENCES patients(patient_id),
    CONSTRAINT fk_visit_doctor FOREIGN KEY (doctor_id)
        REFERENCES doctors(doctor_id)
) ENGINE=InnoDB;

CREATE TABLE billing (
    billing_id INT AUTO_INCREMENT PRIMARY KEY,
    visit_id INT NOT NULL UNIQUE,
    bill_amount DECIMAL(10,2) NOT NULL DEFAULT 0.00,
    bill_status VARCHAR(20) NOT NULL DEFAULT 'OPEN',
    CONSTRAINT chk_bill_amount CHECK (bill_amount >= 0),
    CONSTRAINT chk_bill_status CHECK (bill_status IN ('OPEN', 'PAID', 'PENDING')),
    CONSTRAINT fk_billing_visit FOREIGN KEY (visit_id)
        REFERENCES visits(visit_id)
) ENGINE=InnoDB;
