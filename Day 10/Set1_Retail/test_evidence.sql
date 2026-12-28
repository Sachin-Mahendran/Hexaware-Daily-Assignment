-- Day 10, Set 1: Test Evidence
-- Run triggers.sql first. Run these statements ONE BY ONE (Ctrl + Enter).
-- The output below each statement is from a test run on MySQL 8.4.2.
-- Your date, time and user name will be different.
-- Statements that must fail are commented. Remove the -- at the start to run them.

USE price_db;

-- Turn off Workbench safe update mode for the multi-row tests
SET SQL_SAFE_UPDATES = 0;

-- Test 1: single-row update
UPDATE product_price SET price = 550 WHERE product_id = 1;

SELECT * FROM price_audit;
--   +----------+------------+-----------+-----------+----------------+---------------------+
--   | audit_id | product_id | old_price | new_price | changed_by     | changed_at          |
--   +----------+------------+-----------+-----------+----------------+---------------------+
--   |        1 |          1 |    500.00 |    550.00 | root@localhost | 2026-12-27 14:34:13 |
--   +----------+------------+-----------+-----------+----------------+---------------------+

-- Test 2: multi-row update. 4 rows changed, so 4 more audit rows (row-level trigger)
UPDATE product_price SET price = price + 100;

SELECT * FROM price_audit;
--   +----------+------------+-----------+-----------+----------------+---------------------+
--   | audit_id | product_id | old_price | new_price | changed_by     | changed_at          |
--   +----------+------------+-----------+-----------+----------------+---------------------+
--   |        1 |          1 |    500.00 |    550.00 | root@localhost | 2026-12-27 14:34:13 |
--   |        2 |          1 |    550.00 |    650.00 | root@localhost | 2026-12-27 14:34:13 |
--   |        3 |          2 |    900.00 |   1000.00 | root@localhost | 2026-12-27 14:34:13 |
--   |        4 |          3 |   1500.00 |   1600.00 | root@localhost | 2026-12-27 14:34:13 |
--   |        5 |          4 |   2000.00 |   2100.00 | root@localhost | 2026-12-27 14:34:13 |
--   +----------+------------+-----------+-----------+----------------+---------------------+

-- Test 3: single row below cost
-- UPDATE product_price SET price = 100 WHERE product_id = 2;
--   ERROR 1644 (45000): Price cannot be below cost price

-- Test 4: multi-row update. Some rows would go below cost, so nothing changes
-- UPDATE product_price SET price = price - 400;
--   ERROR 1644 (45000): Price cannot be below cost price

SELECT * FROM product_price;
--   +------------+--------------+------------+---------+
--   | product_id | product_name | cost_price | price   |
--   +------------+--------------+------------+---------+
--   |          1 | Mouse        |     300.00 |  650.00 |
--   |          2 | Keyboard     |     600.00 | 1000.00 |
--   |          3 | Headphones   |    1000.00 | 1600.00 |
--   |          4 | Webcam       |    1400.00 | 2100.00 |
--   +------------+--------------+------------+---------+

SELECT COUNT(*) AS audit_rows FROM price_audit;
--   +------------+
--   | audit_rows |
--   +------------+
--   |          5 |
--   +------------+

-- Test 5: new product below cost
-- INSERT INTO product_price VALUES (5, 'Speaker', 800, 700);
--   ERROR 1644 (45000): Price cannot be below cost price

-- Test 6: audit rows are protected
-- UPDATE price_audit SET new_price = 1 WHERE audit_id = 1;
--   ERROR 1644 (45000): Audit rows cannot be changed

-- DELETE FROM price_audit WHERE audit_id = 1;
--   ERROR 1644 (45000): Audit rows cannot be deleted

-- Task 5: list the triggers from information_schema
SELECT TRIGGER_NAME, ACTION_TIMING, EVENT_MANIPULATION, EVENT_OBJECT_TABLE
FROM information_schema.TRIGGERS
WHERE TRIGGER_SCHEMA = 'price_db'
ORDER BY EVENT_OBJECT_TABLE, TRIGGER_NAME;
--   +-------------------------+---------------+--------------------+--------------------+
--   | TRIGGER_NAME            | ACTION_TIMING | EVENT_MANIPULATION | EVENT_OBJECT_TABLE |
--   +-------------------------+---------------+--------------------+--------------------+
--   | trg_audit_no_delete     | BEFORE        | DELETE             | price_audit        |
--   | trg_audit_no_update     | BEFORE        | UPDATE             | price_audit        |
--   | trg_price_after_update  | AFTER         | UPDATE             | product_price      |
--   | trg_price_before_insert | BEFORE        | INSERT             | product_price      |
--   | trg_price_before_update | BEFORE        | UPDATE             | product_price      |
--   +-------------------------+---------------+--------------------+--------------------+
