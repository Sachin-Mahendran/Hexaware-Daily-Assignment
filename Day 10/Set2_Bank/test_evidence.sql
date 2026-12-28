-- Day 10, Set 2: Test Evidence
-- Run triggers.sql first. Run these statements ONE BY ONE (Ctrl + Enter).
-- The output below each statement is from a test run on MySQL 8.4.2.
-- Your date, time and user name will be different.
-- Statements that must fail are commented. Remove the -- at the start to run them.

USE guard_db;

-- Test 1: AFTER INSERT writes an audit row and sets last_txn_date
INSERT INTO account_transaction VALUES (101, 1, 500, '2026-10-10');

INSERT INTO account_transaction VALUES (102, 1, 700, '2026-10-14');

SELECT account_id, last_txn_date FROM accounts WHERE account_id = 1;
--   +------------+---------------+
--   | account_id | last_txn_date |
--   +------------+---------------+
--   |          1 | 2026-10-14    |
--   +------------+---------------+

-- Test 2: AFTER UPDATE
UPDATE account_transaction SET amount = 900 WHERE txn_id = 102;

-- Test 3: AFTER DELETE. last_txn_date goes back to the earlier date
DELETE FROM account_transaction WHERE txn_id = 102;

SELECT account_id, last_txn_date FROM accounts WHERE account_id = 1;
--   +------------+---------------+
--   | account_id | last_txn_date |
--   +------------+---------------+
--   |          1 | 2026-10-10    |
--   +------------+---------------+

SELECT audit_id, action, account_id, txn_id, old_value, new_value FROM account_audit;
--   +----------+--------+------------+--------+-----------+-----------+
--   | audit_id | action | account_id | txn_id | old_value | new_value |
--   +----------+--------+------------+--------+-----------+-----------+
--   |        1 | INSERT |          1 |    101 |      NULL |    500.00 |
--   |        2 | INSERT |          1 |    102 |      NULL |    700.00 |
--   |        3 | UPDATE |          1 |    102 |    700.00 |    900.00 |
--   |        4 | DELETE |          1 |    102 |    900.00 |      NULL |
--   +----------+--------+------------+--------+-----------+-----------+

-- Test 4: batch update of five accounts. Account 3 has only 500
START TRANSACTION;

-- This statement succeeds (CURRENT account)
UPDATE accounts SET balance = balance - 100 WHERE account_id = 6;

-- This one fails because of account 3
-- UPDATE accounts SET balance = balance - 1000 WHERE account_id IN (1,2,3,4,5);
--   ERROR 1644 (45000): Savings balance cannot be negative

-- Accounts 1 to 5 are unchanged. Account 6 is still changed inside the transaction
SELECT account_id, balance FROM accounts;
--   +------------+---------+
--   | account_id | balance |
--   +------------+---------+
--   |          1 | 5000.00 |
--   |          2 | 8000.00 |
--   |          3 |  500.00 |
--   |          4 | 3000.00 |
--   |          5 | 9000.00 |
--   |          6 | 1900.00 |
--   +------------+---------+

ROLLBACK;

-- After ROLLBACK account 6 is back to 2000
SELECT account_id, balance FROM accounts;
--   +------------+---------+
--   | account_id | balance |
--   +------------+---------+
--   |          1 | 5000.00 |
--   |          2 | 8000.00 |
--   |          3 |  500.00 |
--   |          4 | 3000.00 |
--   |          5 | 9000.00 |
--   |          6 | 2000.00 |
--   +------------+---------+

-- Test 5: the CHECK constraint covers INSERT
-- INSERT INTO accounts (account_id, holder_name, account_type, balance)
-- VALUES (7, 'Test', 'SAVINGS', -50);
--   ERROR 3819 (HY000): Check constraint 'chk_savings' is violated.

-- Test 6: a valid balance change is audited
UPDATE accounts SET balance = balance - 1000 WHERE account_id = 2;

SELECT table_name, action, account_id, old_value, new_value FROM account_audit
WHERE table_name = 'accounts';
--   +------------+--------+------------+-----------+-----------+
--   | table_name | action | account_id | old_value | new_value |
--   +------------+--------+------------+-----------+-----------+
--   | accounts   | UPDATE |          2 |   8000.00 |   7000.00 |
--   +------------+--------+------------+-----------+-----------+
