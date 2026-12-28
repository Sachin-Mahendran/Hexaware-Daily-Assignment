-- Day 10, Set 1: Retail Price Change Audit (MySQL 8.4)
-- Run this file first, then test_evidence.sql

DROP DATABASE IF EXISTS price_db;
CREATE DATABASE price_db;
USE price_db;

CREATE TABLE product_price (
    product_id   INT PRIMARY KEY,
    product_name VARCHAR(50) NOT NULL,
    cost_price   DECIMAL(10,2) NOT NULL,
    price        DECIMAL(10,2) NOT NULL
);

CREATE TABLE price_audit (
    audit_id   INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    old_price  DECIMAL(10,2) NOT NULL,
    new_price  DECIMAL(10,2) NOT NULL,
    changed_by VARCHAR(100) NOT NULL,
    changed_at DATETIME NOT NULL
);

INSERT INTO product_price VALUES
(1,'Mouse',      300,  500),
(2,'Keyboard',   600,  900),
(3,'Headphones',1000, 1500),
(4,'Webcam',    1400, 2000);

DELIMITER $$

-- Task 1: record every price change
CREATE TRIGGER trg_price_after_update
AFTER UPDATE ON product_price
FOR EACH ROW
BEGIN
    IF OLD.price <> NEW.price THEN
        INSERT INTO price_audit (product_id, old_price, new_price, changed_by, changed_at)
        VALUES (OLD.product_id, OLD.price, NEW.price, USER(), NOW());
    END IF;
END $$

-- Task 2: price must not go below cost
CREATE TRIGGER trg_price_before_update
BEFORE UPDATE ON product_price
FOR EACH ROW
BEGIN
    IF NEW.price < NEW.cost_price THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Price cannot be below cost price';
    END IF;
END $$

-- Same rule for new products
CREATE TRIGGER trg_price_before_insert
BEFORE INSERT ON product_price
FOR EACH ROW
BEGIN
    IF NEW.price < NEW.cost_price THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Price cannot be below cost price';
    END IF;
END $$

-- Protect the history: audit rows cannot be edited or deleted
CREATE TRIGGER trg_audit_no_update
BEFORE UPDATE ON price_audit
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Audit rows cannot be changed';
END $$

CREATE TRIGGER trg_audit_no_delete
BEFORE DELETE ON price_audit
FOR EACH ROW
BEGIN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Audit rows cannot be deleted';
END $$

DELIMITER ;
