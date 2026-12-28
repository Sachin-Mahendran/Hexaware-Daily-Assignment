-- Day 7 | Set 3 : Retail Returns and Refunds (MySQL)
DROP DATABASE IF EXISTS returns_db;
CREATE DATABASE returns_db;
USE returns_db;

CREATE TABLE stores    (store_id INT PRIMARY KEY, store_name VARCHAR(30) NOT NULL, region VARCHAR(20) NOT NULL);
CREATE TABLE customers (customer_id INT PRIMARY KEY, customer_name VARCHAR(30) NOT NULL);
CREATE TABLE products  (product_id INT PRIMARY KEY, product_name VARCHAR(30) NOT NULL);
CREATE TABLE employees (
    emp_id INT PRIMARY KEY, emp_name VARCHAR(30) NOT NULL,
    store_id INT NOT NULL, manager_id INT,
    FOREIGN KEY (store_id) REFERENCES stores(store_id),
    FOREIGN KEY (manager_id) REFERENCES employees(emp_id)
);
CREATE TABLE sales (
    sale_id INT PRIMARY KEY, store_id INT NOT NULL,
    customer_id INT,                 -- NULL means a walk-in customer
    product_id INT NOT NULL, quantity INT NOT NULL,
    FOREIGN KEY (store_id) REFERENCES stores(store_id),
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);
CREATE TABLE product_returns (
    return_id INT PRIMARY KEY, sale_id INT NOT NULL,
    quantity INT NOT NULL, return_date DATE NOT NULL,
    FOREIGN KEY (sale_id) REFERENCES sales(sale_id)
);
CREATE TABLE refunds (
    refund_id INT PRIMARY KEY, return_id INT NOT NULL UNIQUE,
    amount DECIMAL(10,2) NOT NULL,
    FOREIGN KEY (return_id) REFERENCES product_returns(return_id)
);

INSERT INTO stores VALUES
(1,'T Nagar','North'),(2,'Velachery','North'),(3,'Adyar','North'),
(4,'Anna Bazaar','South'),(5,'Town Hall','South');
INSERT INTO customers VALUES (1,'Arun'),(2,'Priya'),(3,'Karthik'),(4,'Divya'),(5,'Suresh'),(6,'Meena');
INSERT INTO products VALUES (1,'Mixer'),(2,'Kettle'),(3,'Iron Box'),(4,'Fan'),(5,'Toaster');
INSERT INTO employees VALUES
(1,'Ramesh',1,NULL),(2,'Lakshmi',1,1),(3,'Farook',2,1),(4,'Anitha',4,1),(5,'John',4,4);
INSERT INTO sales VALUES
(1,1,1,1,10),(2,1,2,2,20),(3,2,3,3,25),(4,2,4,4,8),(5,3,5,1,10),
(6,4,1,2,10),(7,4,NULL,4,12),(8,5,2,3,15),(9,5,3,4,10);
INSERT INTO product_returns VALUES
(1,1,2,'2026-09-02'),(2,2,1,'2026-09-05'),(3,3,2,'2026-09-08'),(4,4,1,'2026-09-10'),
(5,6,3,'2026-09-15'),(6,7,2,'2026-09-18'),(7,8,1,'2026-09-25'),(8,5,1,'2026-09-28');
-- Returns 4 and 8 have not been refunded
INSERT INTO refunds VALUES
(1,1,5000),(2,2,1200),(3,3,1800),(4,5,3600),(5,6,4000),(6,7,900);

-- ========== Q1. Products with return rate above 10 percent ==========
SELECT p.product_name, SUM(s.quantity) AS sold,
       SUM(IFNULL(r.returned, 0)) AS returned,
       ROUND(SUM(IFNULL(r.returned, 0)) * 100 / SUM(s.quantity), 2) AS return_rate
FROM products p
INNER JOIN sales s ON p.product_id = s.product_id
LEFT JOIN (SELECT sale_id, SUM(quantity) AS returned
           FROM product_returns GROUP BY sale_id) r ON s.sale_id = r.sale_id
GROUP BY p.product_id, p.product_name
HAVING SUM(IFNULL(r.returned, 0)) * 100 / SUM(s.quantity) > 10
ORDER BY return_rate DESC;

-- ========== Q2. Customers with returns but no refund ==========
SELECT c.customer_name, r.return_id, r.return_date
FROM customers c
INNER JOIN sales s ON c.customer_id = s.customer_id
INNER JOIN product_returns r ON s.sale_id = r.sale_id
LEFT JOIN refunds f ON r.return_id = f.return_id
WHERE f.refund_id IS NULL
ORDER BY r.return_id;

-- ========== Q3. Store(s) with the highest refund value ==========
SELECT st.store_name, SUM(f.amount) AS refund_value
FROM stores st
INNER JOIN sales s ON st.store_id = s.store_id
INNER JOIN product_returns r ON s.sale_id = r.sale_id
INNER JOIN refunds f ON r.return_id = f.return_id
GROUP BY st.store_id, st.store_name
HAVING SUM(f.amount) >= ALL (
    SELECT SUM(f2.amount)
    FROM sales s2
    INNER JOIN product_returns r2 ON s2.sale_id = r2.sale_id
    INNER JOIN refunds f2 ON r2.return_id = f2.return_id
    GROUP BY s2.store_id);

-- ========== Q4. Employees and their managers ==========
SELECT e.emp_name AS employee, IFNULL(m.emp_name, 'No manager') AS manager
FROM employees e
LEFT JOIN employees m ON e.manager_id = m.emp_id
ORDER BY e.emp_id;

-- ========== Q5. Products that were never sold ==========
SELECT p.product_name
FROM products p
LEFT JOIN sales s ON p.product_id = s.product_id
WHERE s.sale_id IS NULL;

-- ========== Q6. Refund value of every store ==========
SELECT st.store_name, st.region, IFNULL(SUM(f.amount), 0) AS refund_value
FROM stores st
LEFT JOIN sales s ON st.store_id = s.store_id
LEFT JOIN product_returns r ON s.sale_id = r.sale_id
LEFT JOIN refunds f ON r.return_id = f.return_id
GROUP BY st.store_id, st.store_name, st.region
ORDER BY refund_value DESC;

-- ========== Q7. Number of returns by each customer ==========
SELECT c.customer_name, COUNT(r.return_id) AS return_count
FROM product_returns r
INNER JOIN sales s ON r.sale_id = s.sale_id
RIGHT JOIN customers c ON s.customer_id = c.customer_id
GROUP BY c.customer_id, c.customer_name
ORDER BY return_count DESC, c.customer_name;

-- ========== Q8. Return details with product and store ==========
SELECT r.return_id, p.product_name, st.store_name, r.quantity
FROM product_returns r
INNER JOIN sales s ON r.sale_id = s.sale_id
INNER JOIN products p ON s.product_id = p.product_id
INNER JOIN stores st ON s.store_id = st.store_id
ORDER BY r.return_id;

-- ========== Q9. Customers who never returned anything ==========
SELECT c.customer_name
FROM customers c
WHERE NOT EXISTS (
    SELECT 1 FROM sales s
    INNER JOIN product_returns r ON s.sale_id = r.sale_id
    WHERE s.customer_id = c.customer_id);

-- ========== Q10. Monthly refund total ==========
SELECT DATE_FORMAT(r.return_date, '%Y-%m') AS return_month, SUM(f.amount) AS refund_value
FROM product_returns r
INNER JOIN refunds f ON r.return_id = f.return_id
GROUP BY DATE_FORMAT(r.return_date, '%Y-%m');

-- ========== P1. NOT IN with a NULL value (wrong: returns nothing) ==========
-- One sale has a NULL customer_id, so NOT IN cannot be sure about anyone
SELECT customer_name FROM customers
WHERE customer_id NOT IN (SELECT customer_id FROM sales);

-- ========== P2. Corrected with NOT EXISTS ==========
SELECT c.customer_name FROM customers c
WHERE NOT EXISTS (SELECT 1 FROM sales s WHERE s.customer_id = c.customer_id);

-- ========== A1. Stores with refund above ANY other store in the region ==========
SELECT st.store_name, st.region, IFNULL(SUM(f.amount), 0) AS refund_value
FROM stores st
LEFT JOIN sales s ON st.store_id = s.store_id
LEFT JOIN product_returns r ON s.sale_id = r.sale_id
LEFT JOIN refunds f ON r.return_id = f.return_id
GROUP BY st.store_id, st.store_name, st.region
HAVING IFNULL(SUM(f.amount), 0) > ANY (
    SELECT IFNULL(SUM(f2.amount), 0)
    FROM stores st2
    LEFT JOIN sales s2 ON st2.store_id = s2.store_id
    LEFT JOIN product_returns r2 ON s2.sale_id = r2.sale_id
    LEFT JOIN refunds f2 ON r2.return_id = f2.return_id
    WHERE st2.region = st.region AND st2.store_id <> st.store_id
    GROUP BY st2.store_id)
ORDER BY st.region, refund_value DESC;

-- ========== A2. Stores with refund above ALL other stores in the region ==========
SELECT st.store_name, st.region, IFNULL(SUM(f.amount), 0) AS refund_value
FROM stores st
LEFT JOIN sales s ON st.store_id = s.store_id
LEFT JOIN product_returns r ON s.sale_id = r.sale_id
LEFT JOIN refunds f ON r.return_id = f.return_id
GROUP BY st.store_id, st.store_name, st.region
HAVING IFNULL(SUM(f.amount), 0) > ALL (
    SELECT IFNULL(SUM(f2.amount), 0)
    FROM stores st2
    LEFT JOIN sales s2 ON st2.store_id = s2.store_id
    LEFT JOIN product_returns r2 ON s2.sale_id = r2.sale_id
    LEFT JOIN refunds f2 ON r2.return_id = f2.return_id
    WHERE st2.region = st.region AND st2.store_id <> st.store_id
    GROUP BY st2.store_id)
ORDER BY st.region, refund_value DESC;

-- ========== N1. Customers who bought a product that had a high-value refund ==========
SELECT customer_name FROM customers
WHERE customer_id IN (
    SELECT customer_id FROM sales
    WHERE product_id IN (
        SELECT s.product_id FROM sales s
        INNER JOIN product_returns r ON s.sale_id = r.sale_id
        INNER JOIN refunds f ON r.return_id = f.return_id
        WHERE f.amount > 3000));

-- ========== N2. Refunds above the average refund of all refunds ==========
SELECT return_id, sale_id FROM product_returns
WHERE return_id IN (
    SELECT return_id FROM refunds
    WHERE amount > (SELECT AVG(amount) FROM refunds));
