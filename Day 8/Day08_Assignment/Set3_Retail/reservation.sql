-- Day 8, Set 3: Retail Inventory Reservation (MySQL 8.4)
-- Run this file first. rank_report.sql uses these tables.

DROP DATABASE IF EXISTS retail_db;
CREATE DATABASE retail_db;
USE retail_db;

CREATE TABLE products (
    product_id   INT PRIMARY KEY,
    product_name VARCHAR(50) NOT NULL,
    category     VARCHAR(30) NOT NULL,
    price        DECIMAL(10,2) NOT NULL,
    stock        INT NOT NULL CHECK (stock >= 0)
);

CREATE TABLE orders (
    order_id      INT PRIMARY KEY,
    customer_name VARCHAR(50) NOT NULL,
    order_date    DATE NOT NULL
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

INSERT INTO products VALUES
(1,'Mouse','Electronics',500,40),
(2,'Keyboard','Electronics',900,15),
(3,'Headphones','Electronics',1500,8),
(4,'Webcam','Electronics',2000,25),
(5,'Notebook','Stationery',60,200),
(6,'Pen Pack','Stationery',100,50),
(7,'Marker Set','Stationery',150,30),
(8,'File Folder','Stationery',40,120);

-- Past sales (August to October) for the reports
INSERT INTO orders VALUES
(1,'Ravi','2026-08-10'), (2,'Sana','2026-09-12'), (3,'John','2026-10-05');

INSERT INTO order_lines VALUES
(1,1,10,500),(1,2,4,900),(1,3,3,1500),(1,4,1,2000),(1,5,50,60),(1,6,20,100),(1,7,5,150),(1,8,30,40),
(2,1,14,500),(2,2,6,900),(2,3,2,1500),(2,4,2,2000),(2,5,40,60),(2,6,25,100),(2,7,8,150),(2,8,20,40),
(3,1,12,500),(3,2,9,900),(3,3,5,1500),(3,4,1,2000),(3,5,70,60),(3,6,15,100),(3,7,10,150),(3,8,25,40);


-- Task 1: one order with two products (two order lines)
DROP PROCEDURE IF EXISTS place_order;
DELIMITER $$
CREATE PROCEDURE place_order(
    IN p_order_id INT,
    IN p_customer VARCHAR(50),
    IN p_product1 INT, IN p_qty1 INT,
    IN p_product2 INT, IN p_qty2 INT,
    IN p_payment_ok INT                 -- 1 = payment success, 0 = payment failed
)
BEGIN
    DECLARE v_rows INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'FAILED: error occurred, order rolled back' AS result;
    END;

    START TRANSACTION;

    INSERT INTO orders VALUES (p_order_id, p_customer, '2026-10-14');

    -- Reduce stock only if enough is available
    UPDATE products SET stock = stock - p_qty1
    WHERE product_id = p_product1 AND stock >= p_qty1;
    SET v_rows = ROW_COUNT();

    UPDATE products SET stock = stock - p_qty2
    WHERE product_id = p_product2 AND stock >= p_qty2;
    SET v_rows = v_rows + ROW_COUNT();

    IF v_rows < 2 THEN
        ROLLBACK;
        SELECT 'FAILED: insufficient stock, order rolled back' AS result;
    ELSE
        INSERT INTO order_lines
        SELECT p_order_id, product_id, p_qty1, price FROM products WHERE product_id = p_product1;

        INSERT INTO order_lines
        SELECT p_order_id, product_id, p_qty2, price FROM products WHERE product_id = p_product2;

        IF p_payment_ok = 1 THEN
            COMMIT;
            SELECT 'SUCCESS: order placed' AS result;
        ELSE
            ROLLBACK;
            SELECT 'FAILED: payment failed, stock released' AS result;
        END IF;
    END IF;
END $$
DELIMITER ;

SELECT 'Start stock' AS step;
SELECT product_id, stock FROM products WHERE product_id IN (1,3);

CALL place_order(101,'Asha', 1,2, 3,1, 1);      -- success

SELECT 'Before insufficient stock order' AS step;
SELECT product_id, stock FROM products WHERE product_id IN (1,3);

CALL place_order(102,'Bala', 1,5, 3,100, 1);    -- only 7 headphones left

SELECT 'After rollback (same stock, no order 102)' AS step;
SELECT product_id, stock FROM products WHERE product_id IN (1,3);
SELECT * FROM orders WHERE order_id = 102;
SELECT * FROM order_lines WHERE order_id = 102;

CALL place_order(103,'Charan', 1,3, 3,2, 0);    -- payment fails

SELECT 'After payment failure' AS step;
SELECT product_id, stock FROM products WHERE product_id IN (1,3);


-- Task 5: how a non-transactional table breaks ACID
-- MyISAM does not support transactions, so ROLLBACK cannot undo it.
CREATE TABLE stock_myisam (product_id INT PRIMARY KEY, stock INT) ENGINE = MyISAM;
INSERT INTO stock_myisam VALUES (1, 10);

START TRANSACTION;
UPDATE stock_myisam SET stock = stock - 4 WHERE product_id = 1;
ROLLBACK;                    -- gives only a warning

SELECT 'MyISAM after rollback: 6 instead of 10' AS step, stock FROM stock_myisam;
