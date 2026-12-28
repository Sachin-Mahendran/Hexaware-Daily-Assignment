-- Day 9, Set 3: Telecom Low-Balance Follow-up (MySQL 8.4)
-- Run order: views.sql, then procedures.sql, then cursor.sql

DROP DATABASE IF EXISTS telecom_db;
CREATE DATABASE telecom_db;
USE telecom_db;

CREATE TABLE subscribers (
    subscriber_id INT AUTO_INCREMENT PRIMARY KEY,
    name          VARCHAR(50) NOT NULL,
    mobile        VARCHAR(15) NOT NULL,
    plan_type     VARCHAR(10) NOT NULL,       -- PREPAID or POSTPAID
    balance       DECIMAL(10,2) NOT NULL,
    valid_till    DATE,
    aadhaar_no    VARCHAR(12),                -- sensitive
    address       VARCHAR(100)                -- sensitive
);

CREATE TABLE plans (
    plan_id       INT PRIMARY KEY,
    plan_name     VARCHAR(30) NOT NULL,
    amount        DECIMAL(10,2) NOT NULL,
    validity_days INT NOT NULL,
    is_active     INT NOT NULL                -- 1 = available
);

CREATE TABLE recharge_history (
    recharge_id   INT AUTO_INCREMENT PRIMARY KEY,
    subscriber_id INT NOT NULL,
    plan_id       INT NOT NULL,
    amount        DECIMAL(10,2) NOT NULL,
    recharge_time DATETIME NOT NULL,
    FOREIGN KEY (subscriber_id) REFERENCES subscribers(subscriber_id),
    FOREIGN KEY (plan_id) REFERENCES plans(plan_id)
);

CREATE TABLE notifications (
    notification_id INT AUTO_INCREMENT PRIMARY KEY,
    subscriber_id   INT NOT NULL,
    message         VARCHAR(100) NOT NULL,
    created_at      DATETIME NOT NULL,
    FOREIGN KEY (subscriber_id) REFERENCES subscribers(subscriber_id)
);

-- Made-up sample data
INSERT INTO subscribers (name, mobile, plan_type, balance, valid_till, aadhaar_no, address) VALUES
('Arun',  '9000000001','PREPAID',  20, CURDATE() + INTERVAL 5 DAY,  '111122223333','Chennai'),
('Divya', '9000000002','PREPAID', 150, CURDATE() + INTERVAL 20 DAY, '222233334444','Madurai'),
('Kumar', '9000000003','PREPAID',  45, CURDATE() - INTERVAL 2 DAY,  '333344445555','Salem'),
('Latha', '9000000004','POSTPAID', 10, NULL,                        '444455556666','Trichy');

INSERT INTO plans VALUES
(1,'Basic',  99, 14, 1),
(2,'Monthly',299, 28, 1),
(3,'Old Plan',149, 21, 0);


-- Task 1: only prepaid users, without Aadhaar and address
CREATE VIEW vw_prepaid_subscribers AS
SELECT subscriber_id, name, mobile, plan_type, balance, valid_till
FROM subscribers
WHERE plan_type = 'PREPAID'
WITH CHECK OPTION;

CREATE VIEW vw_recharge_summary AS
SELECT s.subscriber_id, s.name,
       COUNT(r.recharge_id) AS total_recharges,
       COALESCE(SUM(r.amount), 0) AS total_amount,
       MAX(r.recharge_time) AS last_recharge
FROM vw_prepaid_subscribers s
LEFT JOIN recharge_history r ON r.subscriber_id = s.subscriber_id
GROUP BY s.subscriber_id, s.name;

SELECT * FROM vw_prepaid_subscribers;
SELECT * FROM vw_recharge_summary;
