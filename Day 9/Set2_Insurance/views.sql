-- Day 9, Set 2: Insurance Premium Processing (MySQL 8.4)
-- Run order: views.sql, then procedures.sql, then cursor.sql

DROP DATABASE IF EXISTS insurance_db;
CREATE DATABASE insurance_db;
USE insurance_db;

CREATE TABLE customers (
    customer_id   INT PRIMARY KEY,
    customer_name VARCHAR(50) NOT NULL,
    phone         VARCHAR(15) NOT NULL,
    email         VARCHAR(50) NOT NULL,
    aadhaar_no    VARCHAR(12) NOT NULL,      -- sensitive
    bank_account  VARCHAR(20) NOT NULL       -- sensitive
);

CREATE TABLE policies (
    policy_id       INT PRIMARY KEY,
    customer_id     INT NOT NULL,
    policy_type     VARCHAR(20) NOT NULL,
    base_premium    DECIMAL(10,2) NOT NULL,  -- before discount
    premium         DECIMAL(10,2) NOT NULL,  -- amount to pay
    no_claim_years  INT NOT NULL,
    due_date        DATE NOT NULL,
    status          VARCHAR(10) NOT NULL,    -- ACTIVE or LAPSED
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

CREATE TABLE claims (
    claim_id  INT PRIMARY KEY,
    policy_id INT NOT NULL,
    status    VARCHAR(10) NOT NULL,          -- PENDING or SETTLED
    FOREIGN KEY (policy_id) REFERENCES policies(policy_id)
);

CREATE TABLE policy_audit (
    audit_id    INT AUTO_INCREMENT PRIMARY KEY,
    policy_id   INT NOT NULL,
    action      VARCHAR(20) NOT NULL,
    old_premium DECIMAL(10,2),
    new_premium DECIMAL(10,2),
    action_time DATETIME NOT NULL
);

-- Made-up sample data
INSERT INTO customers VALUES
(1,'Meena','9000000001','meena@example.com','111122223333','ACC001'),
(2,'Rahul','9000000002','rahul@example.com','222233334444','ACC002'),
(3,'Sneha','9000000003','sneha@example.com','333344445555','ACC003'),
(4,'Vijay','9000000004','vijay@example.com','444455556666','ACC004');

INSERT INTO policies VALUES
(101,1,'Health', 10000,10000,2, CURDATE() + INTERVAL 10 DAY, 'ACTIVE'),
(102,2,'Motor',   8000, 8000,0, CURDATE() + INTERVAL 20 DAY, 'ACTIVE'),
(103,3,'Health', 12000,12000,6, CURDATE() + INTERVAL 25 DAY, 'ACTIVE'),
(104,4,'Life',   15000,15000,1, CURDATE() - INTERVAL 15 DAY, 'ACTIVE'),
(105,1,'Motor',   6000, 6000,3, CURDATE() - INTERVAL 40 DAY, 'ACTIVE'),
(106,2,'Life',   20000,20000,4, CURDATE() + INTERVAL 90 DAY, 'ACTIVE');

INSERT INTO claims VALUES (1,102,'PENDING'), (2,103,'SETTLED');


-- Task 1: policies due in the next 30 days, without Aadhaar and bank details
CREATE VIEW vw_policy_due AS
SELECT p.policy_id, p.policy_type, p.premium, p.due_date,
       c.customer_name, c.phone, c.email
FROM policies p
JOIN customers c ON c.customer_id = p.customer_id
WHERE p.status = 'ACTIVE'
  AND p.due_date BETWEEN CURDATE() AND CURDATE() + INTERVAL 30 DAY;

SELECT * FROM vw_policy_due ORDER BY due_date;
