-- Day 10, Set 3: Test Evidence
-- Run triggers.sql first. Run these statements ONE BY ONE (Ctrl + Enter).
-- The output below each statement is from a test run on MySQL 8.4.2.
-- Your date, time and user name will be different.
-- Statements that must fail are commented. Remove the -- at the start to run them.

USE hospital_db;

-- Test 1: one normal admission
INSERT INTO admissions VALUES (1, 'Ravi', 1, 'ADMITTED');

-- Test 2: multi-row insert. General ward has 2 free beds, we try to admit 3
-- INSERT INTO admissions VALUES
-- (2, 'Sana', 1, 'ADMITTED'),
-- (3, 'John', 1, 'ADMITTED'),
-- (4, 'Mary', 1, 'ADMITTED');
--   ERROR 1644 (45000): Ward is full. Admission not allowed

-- InnoDB undoes the whole statement, including the first two rows
SELECT * FROM admissions;
--   +--------------+--------------+---------+----------+
--   | admission_id | patient_name | ward_id | status   |
--   +--------------+--------------+---------+----------+
--   |            1 | Ravi         |       1 | ADMITTED |
--   +--------------+--------------+---------+----------+

SELECT * FROM wards;
--   +---------+-----------+----------+---------------+
--   | ward_id | ward_name | capacity | occupied_beds |
--   +---------+-----------+----------+---------------+
--   |       1 | General   |        3 |             1 |
--   |       2 | ICU       |        1 |             0 |
--   +---------+-----------+----------+---------------+

SELECT COUNT(*) AS audit_rows FROM admission_audit;
--   +------------+
--   | audit_rows |
--   +------------+
--   |          1 |
--   +------------+

-- Test 3: fill the ward with 2 patients
INSERT INTO admissions VALUES
(2, 'Sana', 1, 'ADMITTED'),
(3, 'John', 1, 'ADMITTED');

-- Test 4: ward is now full
-- INSERT INTO admissions VALUES (4, 'Mary', 1, 'ADMITTED');
--   ERROR 1644 (45000): Ward is full. Admission not allowed

-- Test 5: discharge frees a bed
UPDATE admissions SET status = 'DISCHARGED' WHERE admission_id = 1;

INSERT INTO admissions VALUES (4, 'Mary', 1, 'ADMITTED');

-- Test 6: transfer to ICU (1 bed) works once, then ICU is full
UPDATE admissions SET ward_id = 2 WHERE admission_id = 2;

-- UPDATE admissions SET ward_id = 2 WHERE admission_id = 3;
--   ERROR 1644 (45000): Ward is full. Admission not allowed

-- Test 7: delete an admission
DELETE FROM admissions WHERE admission_id = 4;

SELECT * FROM wards;
--   +---------+-----------+----------+---------------+
--   | ward_id | ward_name | capacity | occupied_beds |
--   +---------+-----------+----------+---------------+
--   |       1 | General   |        3 |             1 |
--   |       2 | ICU       |        1 |             1 |
--   +---------+-----------+----------+---------------+

-- Gaps in audit_id are normal: numbers used by rolled back rows are not reused
SELECT audit_id, admission_id, action, old_ward, new_ward, old_status, new_status
FROM admission_audit;
--   +----------+--------------+--------+----------+----------+------------+------------+
--   | audit_id | admission_id | action | old_ward | new_ward | old_status | new_status |
--   +----------+--------------+--------+----------+----------+------------+------------+
--   |        1 |            1 | INSERT |     NULL |        1 | NULL       | ADMITTED   |
--   |        4 |            2 | INSERT |     NULL |        1 | NULL       | ADMITTED   |
--   |        5 |            3 | INSERT |     NULL |        1 | NULL       | ADMITTED   |
--   |        6 |            1 | UPDATE |        1 |        1 | ADMITTED   | DISCHARGED |
--   |        7 |            4 | INSERT |     NULL |        1 | NULL       | ADMITTED   |
--   |        8 |            2 | UPDATE |        1 |        2 | ADMITTED   | ADMITTED   |
--   |        9 |            4 | DELETE |        1 |     NULL | ADMITTED   | NULL       |
--   +----------+--------------+--------+----------+----------+------------+------------+
