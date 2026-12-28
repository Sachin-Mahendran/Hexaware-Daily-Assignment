-- Day 10, Set 3: Hospital Bed Capacity Control (MySQL 8.4)
-- Run this file first, then test_evidence.sql

DROP DATABASE IF EXISTS hospital_db;
CREATE DATABASE hospital_db;
USE hospital_db;

CREATE TABLE wards (
    ward_id       INT PRIMARY KEY,
    ward_name     VARCHAR(30) NOT NULL,
    capacity      INT NOT NULL,
    occupied_beds INT NOT NULL DEFAULT 0,
    CONSTRAINT chk_beds CHECK (occupied_beds >= 0 AND occupied_beds <= capacity)
);

CREATE TABLE admissions (
    admission_id INT PRIMARY KEY,
    patient_name VARCHAR(50) NOT NULL,
    ward_id      INT NOT NULL,
    status       VARCHAR(12) NOT NULL,        -- ADMITTED or DISCHARGED
    CONSTRAINT chk_status CHECK (status IN ('ADMITTED','DISCHARGED')),
    FOREIGN KEY (ward_id) REFERENCES wards(ward_id)
);

CREATE TABLE admission_audit (
    audit_id     INT AUTO_INCREMENT PRIMARY KEY,
    admission_id INT NOT NULL,
    action       VARCHAR(10) NOT NULL,
    old_ward     INT,
    new_ward     INT,
    old_status   VARCHAR(12),
    new_status   VARCHAR(12),
    changed_by   VARCHAR(100) NOT NULL,
    changed_at   DATETIME NOT NULL
);

INSERT INTO wards (ward_id, ward_name, capacity) VALUES
(1,'General', 3),
(2,'ICU',     1);

DELIMITER $$

-- Task 1: block admission when the ward is full
CREATE TRIGGER trg_admission_before_insert
BEFORE INSERT ON admissions
FOR EACH ROW
BEGIN
    DECLARE v_capacity INT;
    DECLARE v_occupied INT;

    IF NEW.status = 'ADMITTED' THEN
        -- FOR UPDATE locks the ward, so two users cannot take the last bed together
        SELECT capacity, occupied_beds INTO v_capacity, v_occupied
        FROM wards WHERE ward_id = NEW.ward_id FOR UPDATE;

        IF v_occupied >= v_capacity THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ward is full. Admission not allowed';
        END IF;
    END IF;
END $$

-- Same check when a patient is moved to another ward or admitted again
CREATE TRIGGER trg_admission_before_update
BEFORE UPDATE ON admissions
FOR EACH ROW
BEGIN
    DECLARE v_capacity INT;
    DECLARE v_occupied INT;

    IF NEW.status = 'ADMITTED' AND (OLD.status <> 'ADMITTED' OR OLD.ward_id <> NEW.ward_id) THEN
        SELECT capacity, occupied_beds INTO v_capacity, v_occupied
        FROM wards WHERE ward_id = NEW.ward_id FOR UPDATE;

        IF v_occupied >= v_capacity THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Ward is full. Admission not allowed';
        END IF;
    END IF;
END $$

-- Task 2: audit and bed count
CREATE TRIGGER trg_admission_after_insert
AFTER INSERT ON admissions
FOR EACH ROW
BEGIN
    IF NEW.status = 'ADMITTED' THEN
        UPDATE wards SET occupied_beds = occupied_beds + 1 WHERE ward_id = NEW.ward_id;
    END IF;

    INSERT INTO admission_audit (admission_id, action, old_ward, new_ward, old_status, new_status, changed_by, changed_at)
    VALUES (NEW.admission_id, 'INSERT', NULL, NEW.ward_id, NULL, NEW.status, USER(), NOW());
END $$

CREATE TRIGGER trg_admission_after_update
AFTER UPDATE ON admissions
FOR EACH ROW
BEGIN
    -- free the old bed, then take the new bed
    IF OLD.status = 'ADMITTED' THEN
        UPDATE wards SET occupied_beds = occupied_beds - 1 WHERE ward_id = OLD.ward_id;
    END IF;
    IF NEW.status = 'ADMITTED' THEN
        UPDATE wards SET occupied_beds = occupied_beds + 1 WHERE ward_id = NEW.ward_id;
    END IF;

    INSERT INTO admission_audit (admission_id, action, old_ward, new_ward, old_status, new_status, changed_by, changed_at)
    VALUES (NEW.admission_id, 'UPDATE', OLD.ward_id, NEW.ward_id, OLD.status, NEW.status, USER(), NOW());
END $$

CREATE TRIGGER trg_admission_after_delete
AFTER DELETE ON admissions
FOR EACH ROW
BEGIN
    IF OLD.status = 'ADMITTED' THEN
        UPDATE wards SET occupied_beds = occupied_beds - 1 WHERE ward_id = OLD.ward_id;
    END IF;

    INSERT INTO admission_audit (admission_id, action, old_ward, new_ward, old_status, new_status, changed_by, changed_at)
    VALUES (OLD.admission_id, 'DELETE', OLD.ward_id, NULL, OLD.status, NULL, USER(), NOW());
END $$

DELIMITER ;
