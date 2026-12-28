-- Day 7 | Set 2 : Bank Loan Portfolio (MySQL)
DROP DATABASE IF EXISTS bank_db;
CREATE DATABASE bank_db;
USE bank_db;

CREATE TABLE branches  (branch_id INT PRIMARY KEY, branch_name VARCHAR(30) NOT NULL);
CREATE TABLE customers (customer_id INT PRIMARY KEY, customer_name VARCHAR(30) NOT NULL);
CREATE TABLE loans (
    loan_id INT PRIMARY KEY, customer_id INT NOT NULL, branch_id INT NOT NULL,
    amount DECIMAL(12,2) NOT NULL CHECK (amount > 0),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (branch_id) REFERENCES branches(branch_id)
);
CREATE TABLE repayments (            -- one row for each instalment
    repayment_id INT PRIMARY KEY AUTO_INCREMENT, loan_id INT NOT NULL,
    due_date DATE NOT NULL, paid_date DATE,   -- NULL means not paid
    amount DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id)
);
CREATE TABLE guarantors (
    loan_id INT, customer_id INT,
    PRIMARY KEY (loan_id, customer_id),
    FOREIGN KEY (loan_id) REFERENCES loans(loan_id),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);

INSERT INTO branches VALUES (1,'Anna Nagar'),(2,'KK Nagar'),(3,'RS Puram'),(4,'Fairlands');
INSERT INTO customers VALUES
(1,'Arun'),(2,'Priya'),(3,'Karthik'),(4,'Divya'),(5,'Suresh'),(6,'Meena'),(7,'Vijay');
INSERT INTO loans VALUES
(1,1,1,500000),(2,1,2,200000),(3,2,1,100000),(4,3,2,900000),
(5,4,3,300000),(6,5,3,1500000),(7,6,1,250000);
INSERT INTO repayments (loan_id, due_date, paid_date, amount) VALUES
(1,'2026-08-05','2026-08-04',10000),(1,'2026-09-05','2026-09-05',10000),(1,'2026-10-05','2026-10-03',10000),
(2,'2026-06-10',NULL,5000),(2,'2026-07-10',NULL,5000),(2,'2026-08-10',NULL,5000),
(2,'2026-09-10',NULL,5000),(2,'2026-10-10',NULL,5000),
(3,'2026-09-07','2026-09-07',3000),(3,'2026-10-07','2026-10-07',3000),
(4,'2026-06-15','2026-06-15',20000),(4,'2026-07-15',NULL,20000),(4,'2026-08-15',NULL,20000),
(5,'2026-09-20','2026-09-19',8000),
(6,'2026-07-01','2026-07-01',30000),(6,'2026-08-01',NULL,30000),(6,'2026-09-01',NULL,30000),
(6,'2026-10-01',NULL,30000);
-- Loan 7 (Meena) is new and has no instalments yet
INSERT INTO guarantors VALUES (1,2),(4,7),(5,1),(6,4),(7,5);

-- Fixed report date (use CURDATE() for live reports)
SET @report_date = '2026-10-14';

-- ========== Q1. Loans overdue by more than 3 instalments ==========
SELECT l.loan_id, c.customer_name, COUNT(r.repayment_id) AS overdue_instalments
FROM loans l
INNER JOIN customers c ON l.customer_id = c.customer_id
INNER JOIN repayments r ON l.loan_id = r.loan_id
WHERE r.paid_date IS NULL AND r.due_date < @report_date
GROUP BY l.loan_id, c.customer_name
HAVING COUNT(r.repayment_id) > 3;

-- ========== Q2. Customers with loans in more than one branch ==========
SELECT c.customer_name, COUNT(DISTINCT l.branch_id) AS branch_count
FROM customers c
INNER JOIN loans l ON c.customer_id = l.customer_id
GROUP BY c.customer_id, c.customer_name
HAVING COUNT(DISTINCT l.branch_id) > 1;

-- ========== Q3. Guarantors who are also borrowers (self join on loans) ==========
SELECT DISTINCT c.customer_name AS guarantor,
       own.loan_id AS own_loan, other.loan_id AS guaranteed_loan
FROM loans other
INNER JOIN guarantors g ON other.loan_id = g.loan_id
INNER JOIN loans own ON own.customer_id = g.customer_id
INNER JOIN customers c ON c.customer_id = g.customer_id
ORDER BY guarantor, own_loan;

-- ========== Q4. Branches with no loans ==========
SELECT b.branch_name
FROM branches b
LEFT JOIN loans l ON b.branch_id = l.branch_id
WHERE l.loan_id IS NULL;

-- ========== Q5. Loan list with customer and branch ==========
SELECT l.loan_id, c.customer_name, b.branch_name, l.amount
FROM loans l
INNER JOIN customers c ON l.customer_id = c.customer_id
INNER JOIN branches b ON l.branch_id = b.branch_id
ORDER BY l.loan_id;

-- ========== Q6. Total loan amount of every branch ==========
SELECT b.branch_name, COUNT(l.loan_id) AS loan_count, IFNULL(SUM(l.amount), 0) AS total_amount
FROM loans l
RIGHT JOIN branches b ON l.branch_id = b.branch_id
GROUP BY b.branch_id, b.branch_name
ORDER BY total_amount DESC;

-- ========== Q7. Customers with no loan ==========
SELECT c.customer_name
FROM customers c
LEFT JOIN loans l ON c.customer_id = l.customer_id
WHERE l.loan_id IS NULL;

-- ========== Q8. Loans with no instalment records ==========
SELECT l.loan_id, l.amount
FROM loans l
LEFT JOIN repayments r ON l.loan_id = r.loan_id
WHERE r.repayment_id IS NULL;

-- ========== Q9. Overdue amount per branch ==========
SELECT b.branch_name, SUM(r.amount) AS overdue_amount
FROM branches b
INNER JOIN loans l ON b.branch_id = l.branch_id
INNER JOIN repayments r ON l.loan_id = r.loan_id
WHERE r.paid_date IS NULL AND r.due_date < @report_date
GROUP BY b.branch_id, b.branch_name
ORDER BY overdue_amount DESC;

-- ========== Q10. Each loan with its guarantor ==========
SELECT l.loan_id, b.customer_name AS borrower, gc.customer_name AS guarantor
FROM loans l
INNER JOIN customers b ON l.customer_id = b.customer_id
LEFT JOIN guarantors g ON l.loan_id = g.loan_id
LEFT JOIN customers gc ON g.customer_id = gc.customer_id
ORDER BY l.loan_id;

-- Exposure = total loan amount of one customer in one branch
-- Branch average = average exposure of the customers in that branch

-- ========== S1. Exposure above branch average (correlated) ==========
SELECT c.customer_name, l.branch_id, SUM(l.amount) AS exposure
FROM customers c
INNER JOIN loans l ON c.customer_id = l.customer_id
GROUP BY c.customer_id, c.customer_name, l.branch_id
HAVING SUM(l.amount) > (
    SELECT SUM(x.amount) / COUNT(DISTINCT x.customer_id)
    FROM loans x
    WHERE x.branch_id = l.branch_id)
ORDER BY l.branch_id;

-- ========== S2. Exposure above branch average (uncorrelated) ==========
SELECT c.customer_name, t.branch_id, t.exposure
FROM (SELECT customer_id, branch_id, SUM(amount) AS exposure
      FROM loans GROUP BY customer_id, branch_id) t
INNER JOIN (SELECT branch_id, SUM(amount) / COUNT(DISTINCT customer_id) AS avg_exposure
            FROM loans GROUP BY branch_id) a ON t.branch_id = a.branch_id
INNER JOIN customers c ON c.customer_id = t.customer_id
WHERE t.exposure > a.avg_exposure
ORDER BY t.branch_id;

-- ========== E1. Has a loan but no repayment in the last 60 days ==========
SELECT c.customer_name
FROM customers c
WHERE EXISTS (SELECT 1 FROM loans l WHERE l.customer_id = c.customer_id)
  AND NOT EXISTS (
      SELECT 1 FROM loans l
      INNER JOIN repayments r ON l.loan_id = r.loan_id
      WHERE l.customer_id = c.customer_id
        AND r.paid_date BETWEEN DATE_SUB(@report_date, INTERVAL 60 DAY) AND @report_date);

-- ========== N1. Branch maximum above the average of all branch maximums ==========
SELECT b.branch_name, MAX(l.amount) AS highest_loan
FROM branches b
INNER JOIN loans l ON b.branch_id = l.branch_id
GROUP BY b.branch_id, b.branch_name
HAVING MAX(l.amount) > (
    SELECT AVG(m.max_amount)
    FROM (SELECT MAX(amount) AS max_amount FROM loans GROUP BY branch_id) m);
