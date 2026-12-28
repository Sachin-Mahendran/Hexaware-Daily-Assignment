-- Day 10, Set 2: Bank Account Balance Guard (MySQL 8.4)
-- Run this file first, then test_evidence.sql

DROP DATABASE IF EXISTS guard_db;
CREATE DATABASE guard_db;
USE guard_db;

CREATE TABLE accounts (
    account_id    INT PRIMARY KEY,
    holder_name   VARCHAR(50) NOT NULL,
    account_type  VARCHAR(10) NOT NULL,       -- SAVINGS or CURRENT
    balance       DECIMAL(10,2) NOT NULL,
    last_txn_date DATE,
    -- Task 4: constraint as a second safety check
    CONSTRAINT chk_savings CHECK (account_type <> 'SAVINGS' OR balance >= 0)
);

CREATE TABLE account_transaction (
    txn_id     INT PRIMARY KEY,
    account_id INT NOT NULL,
    amount     DECIMAL(10,2) NOT NULL,
    txn_date   DATE NOT NULL,
    FOREIGN KEY (account_id) REFERENCES accounts(account_id)
);

CREATE TABLE account_audit (
    audit_id   INT AUTO_INCREMENT PRIMARY KEY,
    table_name VARCHAR(30) NOT NULL,
    action     VARCHAR(10) NOT NULL,
    account_id INT NOT NULL,
    txn_id     INT,
    old_value  DECIMAL(10,2),
    new_value  DECIMAL(10,2),
    changed_by VARCHAR(100) NOT NULL,
    changed_at DATETIME NOT NULL
);

INSERT INTO accounts (account_id, holder_name, account_type, balance) VALUES
(1,'Arun',   'SAVINGS', 5000),
(2,'Divya',  'SAVINGS', 8000),
(3,'Karthik','SAVINGS',  500),
(4,'Meena',  'SAVINGS', 3000),
(5,'Rahul',  'SAVINGS', 9000),
(6,'Sneha',  'CURRENT', 2000);

DELIMITER $$

-- Task 1: audit rows for account_transaction
CREATE TRIGGER trg_txn_after_insert
AFTER INSERT ON account_transaction
FOR EACH ROW
BEGIN
    INSERT INTO account_audit (table_name, action, account_id, txn_id, old_value, new_value, changed_by, changed_at)
    VALUES ('account_transaction', 'INSERT', NEW.account_id, NEW.txn_id, NULL, NEW.amount, USER(), NOW());

    -- Task 5: keep last_txn_date current
    UPDATE accounts
    SET last_txn_date = (SELECT MAX(txn_date) FROM account_transaction WHERE account_id = NEW.account_id)
    WHERE account_id = NEW.account_id;
END $$

CREATE TRIGGER trg_txn_after_update
AFTER UPDATE ON account_transaction
FOR EACH ROW
BEGIN
    INSERT INTO account_audit (table_name, action, account_id, txn_id, old_value, new_value, changed_by, changed_at)
    VALUES ('account_transaction', 'UPDATE', NEW.account_id, NEW.txn_id, OLD.amount, NEW.amount, USER(), NOW());

    -- OLD and NEW accounts are both refreshed, in case the account was changed
    UPDATE accounts a
    SET a.last_txn_date = (SELECT MAX(t.txn_date) FROM account_transaction t WHERE t.account_id = a.account_id)
    WHERE a.account_id IN (OLD.account_id, NEW.account_id);
END $$

CREATE TRIGGER trg_txn_after_delete
AFTER DELETE ON account_transaction
FOR EACH ROW
BEGIN
    INSERT INTO account_audit (table_name, action, account_id, txn_id, old_value, new_value, changed_by, changed_at)
    VALUES ('account_transaction', 'DELETE', OLD.account_id, OLD.txn_id, OLD.amount, NULL, USER(), NOW());

    UPDATE accounts
    SET last_txn_date = (SELECT MAX(txn_date) FROM account_transaction WHERE account_id = OLD.account_id)
    WHERE account_id = OLD.account_id;
END $$

-- Task 2: savings balance cannot be negative
CREATE TRIGGER trg_account_before_update
BEFORE UPDATE ON accounts
FOR EACH ROW
BEGIN
    IF NEW.account_type = 'SAVINGS' AND NEW.balance < 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Savings balance cannot be negative';
    END IF;
END $$

-- The bank wants every balance change audited
CREATE TRIGGER trg_account_after_update
AFTER UPDATE ON accounts
FOR EACH ROW
BEGIN
    IF OLD.balance <> NEW.balance THEN
        INSERT INTO account_audit (table_name, action, account_id, txn_id, old_value, new_value, changed_by, changed_at)
        VALUES ('accounts', 'UPDATE', NEW.account_id, NULL, OLD.balance, NEW.balance, USER(), NOW());
    END IF;
END $$

DELIMITER ;
