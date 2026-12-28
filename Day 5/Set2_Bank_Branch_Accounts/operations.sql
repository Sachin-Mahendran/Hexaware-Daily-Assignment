USE bank_branch_accounts;

-- Basic INSERT example (a new customer).
INSERT INTO customers (customer_name, address, phone)
VALUES ('Kumaravel N', '7 New Street, Madurai', '8000000011');

-- UPDATE example.
UPDATE accounts
SET balance = 30000.00
WHERE account_id = 1;

-- DELETE example: remove the extra customer inserted above.
DELETE FROM customers
WHERE phone = '8000000011';

-- Example last-quarter date range based on the assignment date (14 Oct 2026): 2026-07-01 to 2026-09-30.
-- AND: both conditions must be true.
SELECT * FROM accounts
WHERE opened_date BETWEEN '2026-07-01' AND '2026-09-30'
  AND balance > 20000;

-- OR: either condition can be true.
SELECT * FROM accounts
WHERE account_type = 'CURRENT' OR account_type = 'SALARY';

-- IN: match any value in the list.
SELECT * FROM accounts
WHERE account_type IN ('SAVINGS', 'SALARY');

-- BETWEEN: find balances within a range.
SELECT * FROM accounts
WHERE balance BETWEEN 20000 AND 80000;

-- LIKE: find account numbers starting with ACC100.
SELECT * FROM accounts
WHERE account_number LIKE 'ACC100%';

-- ALTER TABLE: add a KYC status column with a default value.
ALTER TABLE accounts
ADD COLUMN kyc_status VARCHAR(20) NOT NULL DEFAULT 'PENDING';

-- Show the new column.
DESCRIBE accounts;

-- Create and rename a small practice table.
CREATE TABLE account_note_temp (
    note_id INT AUTO_INCREMENT PRIMARY KEY,
    note_text VARCHAR(100)
);
RENAME TABLE account_note_temp TO account_notes;
SHOW TABLES LIKE 'account_notes';

-- Drop a named CHECK constraint. The balance column remains, but this check is removed.
-- Run this after reviewing the constraint in schema.sql.
ALTER TABLE accounts
DROP CHECK chk_account_balance;

-- ---------------------------------------------------------
-- DROP, TRUNCATE and DELETE demonstration on a separate table
-- ---------------------------------------------------------

CREATE TABLE command_test (
    id INT AUTO_INCREMENT PRIMARY KEY,
    note VARCHAR(30)
) ENGINE=InnoDB;

INSERT INTO command_test (note) VALUES ('First'), ('Second'), ('Third');
SELECT * FROM command_test;

-- DELETE can be rolled back when it is inside a transaction.
START TRANSACTION;
DELETE FROM command_test WHERE id = 1;
SELECT * FROM command_test;
ROLLBACK;
SELECT * FROM command_test; -- The first row is back after ROLLBACK.

-- DELETE: removes selected rows. The table remains.
DELETE FROM command_test WHERE id = 2;
SELECT * FROM command_test;

-- Insert another row and check the next generated ID.
INSERT INTO command_test (note) VALUES ('After DELETE');
SELECT * FROM command_test;

-- TRUNCATE: removes every row and resets AUTO_INCREMENT in MySQL.
-- This is a DDL operation and causes an implicit commit.
TRUNCATE TABLE command_test;
INSERT INTO command_test (note) VALUES ('After TRUNCATE');
SELECT * FROM command_test;

-- DROP: removes the table definition and its data.
DROP TABLE command_test;
SHOW TABLES LIKE 'command_test';
