-- Day 6 | Set 3 : Telecom Usage and Billing (MySQL)
-- Run the whole file from top to bottom.

DROP DATABASE IF EXISTS telecom_db;
CREATE DATABASE telecom_db;
USE telecom_db;

-- ========== TABLES ==========
CREATE TABLE plans (
    plan_id       INT PRIMARY KEY,
    plan_name     VARCHAR(30) NOT NULL UNIQUE,
    data_limit_mb INT NOT NULL CHECK (data_limit_mb > 0),  -- monthly limit
    monthly_fee   DECIMAL(8,2) NOT NULL
);
CREATE TABLE subscribers (
    subscriber_id INT PRIMARY KEY,
    name          VARCHAR(40) NOT NULL,
    circle        VARCHAR(30) NOT NULL,
    plan_id       INT NOT NULL,
    FOREIGN KEY (plan_id) REFERENCES plans(plan_id)
);
CREATE TABLE call_records (
    record_id     INT PRIMARY KEY AUTO_INCREMENT,
    subscriber_id INT NOT NULL,
    usage_date    DATE NOT NULL,
    call_minutes  INT NOT NULL,
    data_mb       INT NOT NULL,
    FOREIGN KEY (subscriber_id) REFERENCES subscribers(subscriber_id)
);
CREATE TABLE invoices (
    invoice_id    INT PRIMARY KEY,
    subscriber_id INT NOT NULL,
    invoice_date  DATE NOT NULL,
    due_date      DATE NOT NULL,
    amount        DECIMAL(8,2) NOT NULL,
    paid_date     DATE,              -- NULL means not paid
    FOREIGN KEY (subscriber_id) REFERENCES subscribers(subscriber_id)
);

-- ========== SAMPLE DATA ==========
INSERT INTO plans VALUES
(1,'Basic',2000,199),(2,'Smart',5000,399),(3,'Max',10000,699);

INSERT INTO subscribers VALUES
(1,'Arun','Chennai',1),(2,'Priya','Chennai',2),(3,'Karthik','Chennai',3),
(4,'Divya','Madurai',1),(5,'Suresh','Madurai',2),(6,'Meena','Madurai',3),
(7,'Vijay','Coimbatore',1),(8,'Anitha','Coimbatore',2),(9,'Farook','Coimbatore',3),
(10,'John','Chennai',2),(11,'Kavya','Madurai',2),(12,'Ravi','Coimbatore',1),
(13,'Sneha','Chennai',1),(14,'Mani','Madurai',3);

-- Subscribers 13 and 14 have no usage
INSERT INTO call_records (subscriber_id, usage_date, call_minutes, data_mb) VALUES
(1,'2026-09-05',120,1500),(1,'2026-09-20',80,900),
(2,'2026-09-08',200,3000),
(3,'2026-09-09',350,7000),(3,'2026-09-25',150,4500),
(4,'2026-09-11',90,800),
(5,'2026-09-12',110,5600),
(6,'2026-09-14',300,6200),
(7,'2026-09-15',60,2300),
(8,'2026-09-16',140,4100),
(9,'2026-09-18',400,9800),
(10,'2026-10-02',130,2700),
(11,'2026-10-03',75,1900),
(12,'2026-10-04',50,600);

INSERT INTO invoices VALUES
(1,1,'2026-08-01','2026-08-15',199,'2026-08-10'),
(2,2,'2026-08-01','2026-08-15',399,'2026-08-14'),
(3,3,'2026-08-01','2026-08-15',699,NULL),
(4,4,'2026-09-01','2026-09-15',199,NULL),
(5,5,'2026-09-01','2026-09-15',399,'2026-09-12'),
(6,6,'2026-09-01','2026-09-15',699,'2026-09-15'),
(7,7,'2026-09-01','2026-09-15',199,NULL),
(8,8,'2026-09-01','2026-09-15',399,'2026-09-20'),
(9,9,'2026-09-01','2026-09-15',699,'2026-09-10'),
(10,10,'2026-10-01','2026-10-15',399,NULL),
(11,11,'2026-10-01','2026-10-15',399,'2026-10-08'),
(12,12,'2026-10-01','2026-10-05',199,NULL);

-- Fixed report date (use CURDATE() for live reports)
SET @report_date = '2026-10-14';

-- Revenue = total invoiced amount (paid and unpaid)

-- ========== Q1. Total call minutes per plan ==========
SELECT p.plan_name,
       IFNULL(SUM(cr.call_minutes), 0) AS total_minutes
FROM plans p
LEFT JOIN subscribers s ON p.plan_id = s.plan_id
LEFT JOIN call_records cr ON s.subscriber_id = cr.subscriber_id
GROUP BY p.plan_id, p.plan_name
ORDER BY total_minutes DESC;

-- ========== Q2. Subscribers exceeding their monthly data limit ==========
SELECT s.name,
       p.plan_name,
       DATE_FORMAT(cr.usage_date, '%Y-%m') AS usage_month,
       SUM(cr.data_mb) AS used_mb,
       p.data_limit_mb,
       SUM(cr.data_mb) - p.data_limit_mb AS extra_mb
FROM subscribers s
INNER JOIN plans p ON s.plan_id = p.plan_id
INNER JOIN call_records cr ON s.subscriber_id = cr.subscriber_id
GROUP BY s.subscriber_id, s.name, p.plan_name, p.data_limit_mb,
         DATE_FORMAT(cr.usage_date, '%Y-%m')
HAVING SUM(cr.data_mb) > p.data_limit_mb
ORDER BY extra_mb DESC;

-- ========== Q3. Month-wise revenue ==========
SELECT DATE_FORMAT(invoice_date, '%Y-%m') AS bill_month,
       COUNT(*) AS invoice_count,
       SUM(amount) AS revenue
FROM invoices
GROUP BY DATE_FORMAT(invoice_date, '%Y-%m')
ORDER BY bill_month;

-- ========== Q4. Unpaid invoices overdue by more than 15 days ==========
SELECT CONCAT('INV-', DATE_FORMAT(i.invoice_date, '%Y%m'), '-', LPAD(i.invoice_id, 4, '0')) AS invoice_no,
       UPPER(s.name) AS subscriber,
       i.amount,
       i.due_date,
       DATEDIFF(@report_date, i.due_date) AS overdue_days
FROM invoices i
INNER JOIN subscribers s ON i.subscriber_id = s.subscriber_id
WHERE i.paid_date IS NULL
  AND DATEDIFF(@report_date, i.due_date) > 15
ORDER BY overdue_days DESC;

-- ========== Q5. Subscribers with no usage ==========
SELECT s.subscriber_id, s.name, s.circle
FROM subscribers s
LEFT JOIN call_records cr ON s.subscriber_id = cr.subscriber_id
WHERE cr.record_id IS NULL
ORDER BY s.subscriber_id;

-- ========== Q6. ARPU (average revenue per user) by circle ==========
-- ARPU here = all invoiced amount / all subscribers in the circle
SELECT s.circle,
       COUNT(DISTINCT s.subscriber_id) AS subscribers,
       IFNULL(SUM(i.amount), 0) AS revenue,
       ROUND(IFNULL(SUM(i.amount), 0) / COUNT(DISTINCT s.subscriber_id), 2) AS arpu
FROM subscribers s
LEFT JOIN invoices i ON s.subscriber_id = i.subscriber_id
GROUP BY s.circle
ORDER BY arpu DESC;

-- ========== Q7. Plan popularity ==========
SELECT p.plan_name,
       COUNT(s.subscriber_id) AS subscriber_count
FROM plans p
LEFT JOIN subscribers s ON p.plan_id = s.plan_id
GROUP BY p.plan_id, p.plan_name
ORDER BY subscriber_count DESC, p.plan_name;

-- ========== Q8. Top 10 data consumers ==========
SELECT s.name,
       s.circle,
       SUM(cr.data_mb) AS total_mb,
       ROUND(SUM(cr.data_mb) / 1024, 2) AS total_gb
FROM subscribers s
INNER JOIN call_records cr ON s.subscriber_id = cr.subscriber_id
GROUP BY s.subscriber_id, s.name, s.circle
ORDER BY total_mb DESC
LIMIT 10;

-- ========== Task 2. Invoice number format and due-date status ==========
SELECT CONCAT('INV-', DATE_FORMAT(invoice_date, '%Y%m'), '-', LPAD(invoice_id, 4, '0')) AS invoice_no,
       DATE_FORMAT(due_date, '%d-%b-%Y') AS due_on,
       CASE
           WHEN paid_date <= due_date THEN 'Paid on time'
           WHEN paid_date > due_date THEN 'Paid late'
           WHEN due_date < @report_date THEN 'Overdue'
           ELSE 'Not yet due'
       END AS due_status
FROM invoices
ORDER BY invoice_id;

-- ========== Task 3. Effect of NULL on SUM and AVG ==========
-- One total per subscriber; users with no usage rows get NULL
SELECT COUNT(*) AS all_subscribers,
       COUNT(u.used_mb) AS with_usage,
       SUM(u.used_mb) AS sum_with_null,
       SUM(IFNULL(u.used_mb, 0)) AS sum_fixed,
       ROUND(AVG(u.used_mb), 2) AS avg_with_null,
       ROUND(AVG(COALESCE(u.used_mb, 0)), 2) AS avg_fixed
FROM subscribers s
LEFT JOIN (SELECT subscriber_id, SUM(data_mb) AS used_mb
           FROM call_records GROUP BY subscriber_id) u
       ON s.subscriber_id = u.subscriber_id;

-- Same thing per subscriber: SUM gives NULL when there are no rows
SELECT s.name,
       SUM(cr.data_mb) AS used_with_null,
       IFNULL(SUM(cr.data_mb), 0) AS used_fixed
FROM subscribers s
LEFT JOIN call_records cr ON s.subscriber_id = cr.subscriber_id
WHERE s.subscriber_id IN (12, 13, 14)
GROUP BY s.subscriber_id, s.name
ORDER BY s.subscriber_id;

-- ========== Task 4. Revenue per plan and circle ==========
SELECT p.plan_name,
       s.circle,
       SUM(i.amount) AS revenue
FROM invoices i
INNER JOIN subscribers s ON i.subscriber_id = s.subscriber_id
INNER JOIN plans p ON s.plan_id = p.plan_id
GROUP BY p.plan_id, p.plan_name, s.circle
ORDER BY p.plan_id, s.circle;
