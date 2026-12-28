-- Day 8, Set 1: Bank Funds Transfer (MySQL 8.4)
-- Run this file first. statement_cte.sql uses these tables.

DROP DATABASE IF EXISTS bank_db;
CREATE DATABASE bank_db;
USE bank_db;

CREATE TABLE accounts (
    account_id  INT PRIMARY KEY,
    holder_name VARCHAR(50) NOT NULL,
    balance     DECIMAL(10,2) NOT NULL,
    status      VARCHAR(10) NOT NULL          -- ACTIVE or FROZEN
);

CREATE TABLE account_txns (
    txn_id        INT AUTO_INCREMENT PRIMARY KEY,
    account_id    INT NOT NULL,
    txn_date      DATE NOT NULL,
    description   VARCHAR(50) NOT NULL,
    amount        DECIMAL(10,2) NOT NULL,     -- minus = debit, plus = credit
    balance_after DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (account_id) REFERENCES accounts(account_id)
);

INSERT INTO accounts VALUES
(101, 'Arun',  20000, 'ACTIVE'),
(102, 'Divya', 10000, 'ACTIVE'),
(103, 'Karthik', 5000, 'FROZEN'),
(999, 'Bank Fee Account', 0, 'ACTIVE');

INSERT INTO account_txns (account_id, txn_date, description, amount, balance_after) VALUES
(101, '2026-09-05', 'Opening deposit', 18000, 18000),
(101, '2026-09-28', 'Salary credit',    7000, 25000),
(101, '2026-10-03', 'Rent payment',    -6000, 19000),
(101, '2026-10-09', 'Cash deposit',     1000, 20000),
(102, '2026-10-01', 'Opening deposit', 10000, 10000);


-- Task 1: transfer with validation
-- IF works only inside a stored procedure in MySQL, so we use one.
DROP PROCEDURE IF EXISTS transfer_funds;
DELIMITER $$
CREATE PROCEDURE transfer_funds(
    IN p_from INT,
    IN p_to INT,
    IN p_amount DECIMAL(10,2),
    IN p_force_fail INT              -- 1 = fail on purpose after the debit
)
BEGIN
    DECLARE v_balance DECIMAL(10,2);
    DECLARE v_from_status VARCHAR(10);
    DECLARE v_to_status VARCHAR(10);

    -- If any error happens, undo everything
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'FAILED: error occurred, transaction rolled back' AS result;
    END;

    START TRANSACTION;

    -- FOR UPDATE locks these rows until COMMIT or ROLLBACK
    SELECT balance, status INTO v_balance, v_from_status
    FROM accounts WHERE account_id = p_from FOR UPDATE;

    SELECT status INTO v_to_status
    FROM accounts WHERE account_id = p_to FOR UPDATE;

    IF p_amount <= 0 THEN
        ROLLBACK;
        SELECT 'FAILED: amount must be more than zero' AS result;
    ELSEIF v_from_status IS NULL OR v_to_status IS NULL THEN
        ROLLBACK;
        SELECT 'FAILED: account not found' AS result;
    ELSEIF v_from_status <> 'ACTIVE' OR v_to_status <> 'ACTIVE' THEN
        ROLLBACK;
        SELECT 'FAILED: account is not active' AS result;
    ELSEIF v_balance < p_amount THEN
        ROLLBACK;
        SELECT 'FAILED: insufficient balance' AS result;
    ELSE
        UPDATE accounts SET balance = balance - p_amount WHERE account_id = p_from;

        IF p_force_fail = 1 THEN
            SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Deliberate failure after debit';
        END IF;

        UPDATE accounts SET balance = balance + p_amount WHERE account_id = p_to;

        INSERT INTO account_txns (account_id, txn_date, description, amount, balance_after)
        SELECT account_id, '2026-10-14', 'Transfer sent', -p_amount, balance
        FROM accounts WHERE account_id = p_from;

        INSERT INTO account_txns (account_id, txn_date, description, amount, balance_after)
        SELECT account_id, '2026-10-14', 'Transfer received', p_amount, balance
        FROM accounts WHERE account_id = p_to;

        COMMIT;
        SELECT 'SUCCESS: transfer completed' AS result;
    END IF;
END $$
DELIMITER ;

SELECT 'Start balances' AS step;
SELECT * FROM accounts;

CALL transfer_funds(101, 102, 2000, 0);     -- success
CALL transfer_funds(101, 102, 500000, 0);   -- not enough money
CALL transfer_funds(103, 102, 100, 0);      -- frozen account


-- Task 2: ROLLBACK evidence
SELECT 'Before deliberate failure' AS step;
SELECT account_id, balance FROM accounts WHERE account_id IN (101, 102);

CALL transfer_funds(101, 102, 3000, 1);

SELECT 'After rollback (must be same as before)' AS step;
SELECT account_id, balance FROM accounts WHERE account_id IN (101, 102);


-- Task 3: SAVEPOINT (keep the transfer, undo only the fee)
START TRANSACTION;

UPDATE accounts SET balance = balance - 1000 WHERE account_id = 101 AND status = 'ACTIVE' AND balance >= 1050;
UPDATE accounts SET balance = balance + 1000 WHERE account_id = 102;
INSERT INTO account_txns (account_id, txn_date, description, amount, balance_after)
SELECT account_id, '2026-10-14', 'Transfer sent', -1000, balance FROM accounts WHERE account_id = 101;
INSERT INTO account_txns (account_id, txn_date, description, amount, balance_after)
SELECT account_id, '2026-10-14', 'Transfer received', 1000, balance FROM accounts WHERE account_id = 102;

SAVEPOINT before_fee;

UPDATE accounts SET balance = balance - 50 WHERE account_id = 101;
UPDATE accounts SET balance = balance + 50 WHERE account_id = 999;

SELECT 'Fee posted, not yet committed' AS step;
SELECT account_id, balance FROM accounts WHERE account_id IN (101, 102, 999);

ROLLBACK TO SAVEPOINT before_fee;
COMMIT;

SELECT 'Transfer kept, fee removed' AS step;
SELECT account_id, balance FROM accounts WHERE account_id IN (101, 102, 999);


-- Task 5: autocommit
SELECT @@autocommit;                -- 1 means every statement is saved immediately

UPDATE accounts SET balance = balance + 1 WHERE account_id = 102;
ROLLBACK;                           -- too late, already committed
SELECT 'autocommit = 1, rollback had no effect' AS step, balance FROM accounts WHERE account_id = 102;

SET autocommit = 0;
UPDATE accounts SET balance = balance + 1 WHERE account_id = 102;
ROLLBACK;                           -- works now
SELECT 'autocommit = 0, rollback worked' AS step, balance FROM accounts WHERE account_id = 102;
SET autocommit = 1;


-- Task 5: two-session experiment
-- These lines are comments. Open two separate connections (two sessions)
-- and run the lines one by one in the order of the step numbers.
--
-- Test A: READ COMMITTED
--   Step 1  Session A:  USE bank_db;
--                       SET SESSION TRANSACTION ISOLATION LEVEL READ COMMITTED;
--                       START TRANSACTION;
--                       SELECT balance FROM accounts WHERE account_id = 102;
--   Step 2  Session B:  USE bank_db;
--                       UPDATE accounts SET balance = balance + 500 WHERE account_id = 102;
--   Step 3  Session A:  SELECT balance FROM accounts WHERE account_id = 102;  -- new value
--                       COMMIT;
--
-- Test B: REPEATABLE READ (InnoDB default)
--   Step 4  Session A:  SET SESSION TRANSACTION ISOLATION LEVEL REPEATABLE READ;
--                       START TRANSACTION;
--                       SELECT balance FROM accounts WHERE account_id = 102;
--   Step 5  Session B:  UPDATE accounts SET balance = balance + 500 WHERE account_id = 102;
--   Step 6  Session A:  SELECT balance FROM accounts WHERE account_id = 102;  -- old value
--                       COMMIT;
--                       SELECT balance FROM accounts WHERE account_id = 102;  -- new value


-- ROLLBACK EVIDENCE (output from a test run on MySQL 8.4.2)
--
-- Before deliberate failure:  101 = 18000.00    102 = 12000.00
-- CALL transfer_funds(101, 102, 3000, 1);
--   FAILED: error occurred, transaction rolled back
-- After rollback:             101 = 18000.00    102 = 12000.00
