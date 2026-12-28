-- Day 9, Set 1: Retail Order Fulfilment (MySQL 8.4)
-- Run order: views.sql, then procedures.sql, then cursor.sql

DROP DATABASE IF EXISTS fulfilment_db;
CREATE DATABASE fulfilment_db;
USE fulfilment_db;

CREATE TABLE products (
    product_id    INT PRIMARY KEY,
    product_name  VARCHAR(50) NOT NULL,
    price         DECIMAL(10,2) NOT NULL,
    cost_price    DECIMAL(10,2) NOT NULL,      -- private
    supplier_name VARCHAR(50) NOT NULL,        -- private
    stock         INT NOT NULL CHECK (stock >= 0)
);

CREATE TABLE orders (
    order_id      INT AUTO_INCREMENT PRIMARY KEY,
    customer_name VARCHAR(50) NOT NULL,
    order_date    DATE NOT NULL,
    status        VARCHAR(10) NOT NULL         -- PENDING or SHIPPED
);

CREATE TABLE order_lines (
    order_id   INT,
    product_id INT,
    quantity   INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(10,2) NOT NULL,
    PRIMARY KEY (order_id, product_id),
    FOREIGN KEY (order_id) REFERENCES orders(order_id),
    FOREIGN KEY (product_id) REFERENCES products(product_id)
);

CREATE TABLE follow_ups (
    followup_id   INT AUTO_INCREMENT PRIMARY KEY,
    order_id      INT NOT NULL,
    followup_date DATE NOT NULL,
    note          VARCHAR(100) NOT NULL,
    FOREIGN KEY (order_id) REFERENCES orders(order_id)
);

INSERT INTO products VALUES
(1,'Mouse',     500, 300,'Ram Traders', 40),
(2,'Keyboard',  900, 600,'Ram Traders',  6),
(3,'Headphones',1500,1000,'Sound House', 4),
(4,'Webcam',   2000,1400,'Vision Mart', 25);

-- Dates are based on today, so the data works on any day
INSERT INTO orders (customer_name, order_date, status) VALUES
('Ravi', CURDATE() - INTERVAL 10 DAY, 'PENDING'),
('Sana', CURDATE() - INTERVAL 5 DAY,  'PENDING'),
('John', CURDATE() - INTERVAL 1 DAY,  'PENDING'),
('Mary', CURDATE() - INTERVAL 8 DAY,  'SHIPPED');

INSERT INTO order_lines VALUES
(1,1,2,500), (1,4,1,2000), (2,2,1,900), (3,3,1,1500), (4,1,3,500);


-- Task 1: view without cost price and supplier
CREATE VIEW vw_order_summary AS
SELECT o.order_id, o.customer_name, o.order_date, o.status,
       p.product_name, l.quantity, l.unit_price,
       l.quantity * l.unit_price AS line_total
FROM orders o
JOIN order_lines l ON l.order_id = o.order_id
JOIN products p    ON p.product_id = l.product_id;

-- Updatable view: only products with stock below 10
CREATE VIEW vw_low_stock AS
SELECT product_id, product_name, price, stock
FROM products
WHERE stock < 10
WITH CHECK OPTION;

SELECT * FROM vw_order_summary ORDER BY order_id;
SELECT * FROM vw_low_stock;

-- Allowed: new stock is still below 10
UPDATE vw_low_stock SET stock = 8 WHERE product_id = 3;
SELECT * FROM vw_low_stock;

-- Not allowed: stock 50 would move the row out of the view.
-- Remove the -- and run this line alone to see the error.
-- UPDATE vw_low_stock SET stock = 50 WHERE product_id = 3;
-- Result: ERROR 1369 (HY000): CHECK OPTION failed 'fulfilment_db.vw_low_stock'
