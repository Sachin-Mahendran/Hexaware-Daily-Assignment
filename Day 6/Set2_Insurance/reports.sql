-- Day 6 | Set 2 : Insurance Policy Reporting (MySQL)
-- Run the whole file from top to bottom.

DROP DATABASE IF EXISTS insurance_db;
CREATE DATABASE insurance_db;
USE insurance_db;

-- ========== TABLES ==========
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    first_name  VARCHAR(30) NOT NULL,
    last_name   VARCHAR(30) NOT NULL,
    dob         DATE NOT NULL
);
CREATE TABLE products (
    product_id   INT PRIMARY KEY,
    product_name VARCHAR(40) NOT NULL UNIQUE
);
CREATE TABLE agents (
    agent_id   INT PRIMARY KEY,
    agent_name VARCHAR(40) NOT NULL
);
CREATE TABLE policies (
    policy_id   INT PRIMARY KEY,
    policy_no   VARCHAR(12) NOT NULL UNIQUE,
    customer_id INT NOT NULL,
    product_id  INT NOT NULL,
    agent_id    INT NOT NULL,
    start_date  DATE NOT NULL,
    end_date    DATE NOT NULL,
    status      VARCHAR(10) NOT NULL CHECK (status IN ('ACTIVE','EXPIRED')),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id),
    FOREIGN KEY (agent_id) REFERENCES agents(agent_id)
);
CREATE TABLE premiums (
    premium_id INT PRIMARY KEY,
    policy_id  INT NOT NULL,
    amount     DECIMAL(10,2) NOT NULL CHECK (amount > 0),
    paid_date  DATE NOT NULL,
    FOREIGN KEY (policy_id) REFERENCES policies(policy_id)
);
CREATE TABLE claims (
    claim_id     INT PRIMARY KEY,
    policy_id    INT NOT NULL,
    claim_amount DECIMAL(10,2) NOT NULL,
    claim_date   DATE NOT NULL,
    FOREIGN KEY (policy_id) REFERENCES policies(policy_id)
);

-- ========== SAMPLE DATA ==========
INSERT INTO customers VALUES
(1,'Arun','Kumar','1998-03-12'),
(2,'Priya','Raman','1990-07-25'),
(3,'Karthik','Selvam','1982-01-08'),
(4,'Divya','Mohan','1975-11-30'),
(5,'Suresh','Babu','1962-05-17'),
(6,'Meena','Ravi','2000-09-09');

INSERT INTO products VALUES (1,'Health'),(2,'Motor'),(3,'Life'),(4,'Travel');

INSERT INTO agents VALUES
(1,'Ramesh'),(2,'Lakshmi'),(3,'Farook'),(4,'Anitha'),(5,'John'),(6,'Kavya');

INSERT INTO policies VALUES
(1,'POL2025001',1,1,1,'2025-10-20','2026-10-19','ACTIVE'),
(2,'POL2025002',1,2,2,'2025-11-05','2026-11-04','ACTIVE'),
(3,'POL2026003',2,1,3,'2026-01-15','2027-01-14','ACTIVE'),
(4,'POL2026004',2,3,4,'2026-02-10','2036-02-09','ACTIVE'),
(5,'POL2026005',3,2,5,'2026-03-01','2027-02-28','ACTIVE'),
(6,'POL2026006',4,3,1,'2026-05-20','2036-05-19','ACTIVE'),
(7,'POL2026007',5,1,6,'2026-07-01','2027-06-30','ACTIVE'),
(8,'POL2026008',6,4,2,'2026-08-12','2026-11-11','ACTIVE'),
(9,'POL2025009',3,4,3,'2025-06-01','2025-08-31','EXPIRED');

INSERT INTO premiums VALUES
(1,1,12000,'2025-10-20'),
(2,2,8000,'2025-11-05'),
(3,3,15000,'2026-01-15'),
(4,4,25000,'2026-02-10'),
(5,5,9000,'2026-03-01'),
(6,6,30000,'2026-05-20'),
(7,7,22000,'2026-07-01'),
(8,8,3000,'2026-08-12'),
(9,9,2000,'2025-06-01');

INSERT INTO claims VALUES
(1,1,9000,'2026-04-10'),
(2,7,28000,'2026-09-05'),
(3,2,4000,'2026-06-15'),
(4,5,8000,'2026-08-20'),
(5,8,1000,'2026-09-30');

-- Fixed report date (use CURDATE() for live reports)
SET @report_date = '2026-10-14';

-- ========== Q1. Policies expiring in the next 30 days ==========
SELECT CONCAT(SUBSTRING(p.policy_no, 1, 3), '****', SUBSTRING(p.policy_no, 8)) AS masked_policy_no,
       CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
       p.end_date,
       DATEDIFF(p.end_date, @report_date) AS days_left
FROM policies p
INNER JOIN customers c ON p.customer_id = c.customer_id
WHERE p.status = 'ACTIVE'
  AND p.end_date BETWEEN @report_date AND DATE_ADD(@report_date, INTERVAL 30 DAY)
ORDER BY p.end_date;

-- ========== Q2. Premium per product ==========
SELECT pr.product_name,
       SUM(pm.amount) AS total_premium,
       ROUND(SUM(pm.amount) * 100 / t.grand_total, 2) AS share_percent
FROM products pr
INNER JOIN policies p ON pr.product_id = p.product_id
INNER JOIN premiums pm ON p.policy_id = pm.policy_id
CROSS JOIN (SELECT SUM(amount) AS grand_total FROM premiums) t
GROUP BY pr.product_id, pr.product_name, t.grand_total
ORDER BY total_premium DESC;

-- ========== Q3. Customers with more than one active policy ==========
SELECT CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
       COUNT(p.policy_id) AS active_policies
FROM customers c
INNER JOIN policies p ON c.customer_id = p.customer_id
WHERE p.status = 'ACTIVE'
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(p.policy_id) > 1
ORDER BY customer_name;

-- ========== Q4. Claim ratio per product ==========
-- Claim ratio = total claims / total premium * 100
-- Claims are totalled per policy first, so premiums are not counted twice
SELECT pr.product_name,
       SUM(pm.total_premium) AS total_premium,
       SUM(IFNULL(cl.total_claim, 0)) AS total_claim,
       ROUND(SUM(IFNULL(cl.total_claim, 0)) * 100 / SUM(pm.total_premium), 2) AS claim_ratio
FROM products pr
INNER JOIN policies p ON pr.product_id = p.product_id
INNER JOIN (SELECT policy_id, SUM(amount) AS total_premium
            FROM premiums GROUP BY policy_id) pm ON p.policy_id = pm.policy_id
LEFT JOIN (SELECT policy_id, SUM(claim_amount) AS total_claim
           FROM claims GROUP BY policy_id) cl ON p.policy_id = cl.policy_id
GROUP BY pr.product_id, pr.product_name
ORDER BY claim_ratio DESC;

-- ========== Q5. Policies without claims ==========
SELECT CONCAT(SUBSTRING(p.policy_no, 1, 3), '****', SUBSTRING(p.policy_no, 8)) AS masked_policy_no,
       CONCAT(c.first_name, ' ', c.last_name) AS customer_name,
       p.status
FROM policies p
INNER JOIN customers c ON p.customer_id = c.customer_id
LEFT JOIN claims cl ON p.policy_id = cl.policy_id
WHERE cl.claim_id IS NULL
ORDER BY p.policy_id;

-- ========== Q6. Average premium by age band ==========
SELECT CASE
           WHEN TIMESTAMPDIFF(YEAR, c.dob, @report_date) < 30 THEN 'Below 30'
           WHEN TIMESTAMPDIFF(YEAR, c.dob, @report_date) <= 45 THEN '30 to 45'
           WHEN TIMESTAMPDIFF(YEAR, c.dob, @report_date) <= 60 THEN '46 to 60'
           ELSE 'Above 60'
       END AS age_band,
       COUNT(pm.premium_id) AS premium_count,
       ROUND(AVG(pm.amount), 2) AS avg_premium
FROM customers c
INNER JOIN policies p ON c.customer_id = p.customer_id
INNER JOIN premiums pm ON p.policy_id = pm.policy_id
GROUP BY age_band
ORDER BY MIN(TIMESTAMPDIFF(YEAR, c.dob, @report_date));

-- ========== Q7. Monthly new policies ==========
SELECT DATE_FORMAT(start_date, '%Y-%m') AS start_month,
       COUNT(*) AS new_policies
FROM policies
GROUP BY DATE_FORMAT(start_date, '%Y-%m')
ORDER BY start_month;

-- ========== Q8. Top 5 agents by premium ==========
SELECT a.agent_name,
       SUM(pm.amount) AS total_premium
FROM agents a
INNER JOIN policies p ON a.agent_id = p.agent_id
INNER JOIN premiums pm ON p.policy_id = pm.policy_id
GROUP BY a.agent_id, a.agent_name
ORDER BY total_premium DESC
LIMIT 5;

-- ========== Task 3. Products with claim ratio above 60% ==========
SELECT pr.product_name,
       ROUND(SUM(IFNULL(cl.total_claim, 0)) * 100 / SUM(pm.total_premium), 2) AS claim_ratio
FROM products pr
INNER JOIN policies p ON pr.product_id = p.product_id
INNER JOIN (SELECT policy_id, SUM(amount) AS total_premium
            FROM premiums GROUP BY policy_id) pm ON p.policy_id = pm.policy_id
LEFT JOIN (SELECT policy_id, SUM(claim_amount) AS total_claim
           FROM claims GROUP BY policy_id) cl ON p.policy_id = cl.policy_id
GROUP BY pr.product_id, pr.product_name
HAVING SUM(IFNULL(cl.total_claim, 0)) * 100 / SUM(pm.total_premium) > 60
ORDER BY claim_ratio DESC;
