-- Day 6 | Set 1 : Retail Sales Reporting (MySQL)
-- Run the whole file from top to bottom.

DROP DATABASE IF EXISTS retail_db;
CREATE DATABASE retail_db;
USE retail_db;

-- ========== TABLES ==========
CREATE TABLE customers (
    customer_id INT PRIMARY KEY,
    first_name  VARCHAR(30) NOT NULL,
    last_name   VARCHAR(30) NOT NULL,
    city        VARCHAR(30) NOT NULL,
    email       VARCHAR(60) UNIQUE
);
CREATE TABLE products (
    product_id   INT PRIMARY KEY,
    product_name VARCHAR(50) NOT NULL,
    category     VARCHAR(30) NOT NULL,
    price        DECIMAL(10,2) NOT NULL CHECK (price > 0)
);
CREATE TABLE orders (
    order_id    INT PRIMARY KEY,
    customer_id INT NOT NULL,
    order_date  DATE NOT NULL,
    coupon_discount DECIMAL(10,2),   -- NULL means no coupon
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id)
);
CREATE TABLE order_items (
    order_id   INT,
    product_id INT,
    quantity   INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);
CREATE TABLE payments (
    payment_id   INT PRIMARY KEY,
    order_id     INT NOT NULL,
    payment_date DATE NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

-- ========== SAMPLE DATA ==========
INSERT INTO customers VALUES
(1,'arun','kumar','Chennai','arun@mail.com'),
(2,'priya','raman','Madurai','priya@mail.com'),
(3,'karthik','selvam','Coimbatore','karthik@mail.com'),
(4,'divya','mohan','Chennai','divya@mail.com'),
(5,'suresh','babu','Madurai',NULL),
(6,'meena','ravi','Trichy','meena@mail.com'),
(7,'vijay','anand','Coimbatore',NULL);

INSERT INTO products VALUES
(101,'Laptop','Electronics',45000),
(102,'Headphones','Electronics',2000),
(103,'Mixer Grinder','Appliances',3500),
(104,'Electric Kettle','Appliances',1200),
(105,'Office Chair','Furniture',5500),
(106,'Study Table','Furniture',4000),
(107,'Backpack','Accessories',900);

INSERT INTO orders VALUES
(1001,1,'2026-07-05',500),
(1002,2,'2026-07-12',NULL),
(1003,1,'2026-08-03',NULL),
(1004,3,'2026-08-15',200),
(1005,1,'2026-08-21',NULL),
(1006,2,'2026-09-02',NULL),
(1007,4,'2026-09-10',1000),
(1008,1,'2026-09-18',NULL),
(1009,2,'2026-09-25',NULL),
(1010,5,'2026-10-01',NULL),
(1011,2,'2026-10-05',100),
(1012,3,'2026-10-10',NULL);

INSERT INTO order_items VALUES
(1001,101,1,45000),(1001,107,2,900),
(1002,103,1,3500),(1002,104,2,1200),
(1003,102,2,2000),
(1004,105,2,5500),
(1005,104,1,1200),(1005,107,1,900),
(1006,102,1,2000),
(1007,101,1,45000),(1007,106,1,4000),
(1008,106,1,4000),
(1009,103,2,3500),
(1010,107,3,900),
(1011,105,1,5500),
(1012,102,3,2000);

-- Orders 1005, 1009 and 1012 are not paid yet
INSERT INTO payments VALUES
(1,1001,'2026-07-05'),(2,1002,'2026-07-13'),(3,1003,'2026-08-03'),
(4,1004,'2026-08-18'),(5,1006,'2026-09-02'),(6,1007,'2026-09-10'),
(7,1008,'2026-09-20'),(8,1010,'2026-10-01'),(9,1011,'2026-10-06');

-- Fixed report date, so the output is the same every time.
-- For live reports, use CURDATE() instead.
SET @report_date = '2026-10-14';

-- Note: revenue = quantity * unit_price (before coupon discount)

-- ========== Q1. Top 5 products by revenue ==========
SELECT UPPER(p.product_name) AS product,
       SUM(oi.quantity) AS units_sold,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS revenue
FROM products p
INNER JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.product_id, p.product_name
ORDER BY revenue DESC
LIMIT 5;

-- ========== Q2. Month-wise sales ==========
SELECT DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
       COUNT(DISTINCT o.order_id) AS total_orders,
       ROUND(SUM(oi.quantity * oi.unit_price), 2) AS total_sales
FROM orders o
INNER JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY DATE_FORMAT(o.order_date, '%Y-%m')
ORDER BY sales_month;

-- ========== Q3. Customers with more than 3 orders ==========
SELECT UPPER(CONCAT(c.first_name, ' ', c.last_name)) AS customer_name,
       COUNT(o.order_id) AS order_count
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
GROUP BY c.customer_id, c.first_name, c.last_name
HAVING COUNT(o.order_id) > 3
ORDER BY order_count DESC, customer_name;

-- ========== Q4. Average basket value per city ==========
-- Basket value = total amount of one order
SELECT c.city,
       COUNT(b.order_id) AS total_orders,
       ROUND(AVG(b.basket_value), 2) AS avg_basket_value
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
INNER JOIN (
    SELECT order_id, SUM(quantity * unit_price) AS basket_value
    FROM order_items
    GROUP BY order_id
) b ON o.order_id = b.order_id
GROUP BY c.city
ORDER BY avg_basket_value DESC;

-- ========== Q5. Orders without payment (LEFT JOIN) ==========
SELECT CONCAT('ORD-', o.order_id) AS order_no,
       UPPER(c.first_name) AS customer,
       DATE_FORMAT(o.order_date, '%d-%b-%Y') AS ordered_on,
       DATEDIFF(@report_date, o.order_date) AS days_pending
FROM orders o
INNER JOIN customers c ON o.customer_id = c.customer_id
LEFT JOIN payments p ON o.order_id = p.order_id
WHERE p.payment_id IS NULL
ORDER BY days_pending DESC;

-- ========== Q6. Customers with no orders ==========
SELECT c.customer_id,
       UPPER(CONCAT(c.first_name, ' ', c.last_name)) AS customer_name,
       c.city
FROM customers c
LEFT JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_id IS NULL
ORDER BY c.customer_id;

-- ========== Q7. Revenue share by product category ==========
SELECT p.category,
       SUM(oi.quantity * oi.unit_price) AS revenue,
       CONCAT(ROUND(SUM(oi.quantity * oi.unit_price) * 100 /
              (SELECT SUM(quantity * unit_price) FROM order_items), 2), '%') AS revenue_share
FROM products p
INNER JOIN order_items oi ON p.product_id = oi.product_id
GROUP BY p.category
ORDER BY revenue DESC;

-- ========== Q8. Day with the highest sales ==========
SELECT DATE_FORMAT(o.order_date, '%d %M %Y') AS best_day,
       SUM(oi.quantity * oi.unit_price) AS total_sales
FROM orders o
INNER JOIN order_items oi ON o.order_id = oi.order_id
GROUP BY o.order_date
ORDER BY total_sales DESC
LIMIT 1;

-- ========== NULL behaviour demo ==========
SELECT COUNT(*) AS all_orders,
       COUNT(coupon_discount) AS orders_with_coupon,
       SUM(coupon_discount) AS total_discount,
       ROUND(AVG(coupon_discount), 2) AS avg_ignoring_null,
       ROUND(AVG(IFNULL(coupon_discount, 0)), 2) AS avg_null_as_zero
FROM orders;

-- ========== WHERE vs HAVING ==========
-- WHERE filters rows first, HAVING filters groups afterwards
SELECT UPPER(c.first_name) AS customer,
       COUNT(o.order_id) AS orders_since_aug
FROM customers c
INNER JOIN orders o ON c.customer_id = o.customer_id
WHERE o.order_date >= '2026-08-01'
GROUP BY c.customer_id, c.first_name
HAVING COUNT(o.order_id) >= 3
ORDER BY orders_since_aug DESC, customer;
