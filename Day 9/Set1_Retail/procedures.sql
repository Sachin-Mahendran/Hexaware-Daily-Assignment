-- Set 1, Tasks 2, 3 and 5 (run views.sql first)
USE fulfilment_db;

DROP PROCEDURE IF EXISTS sp_place_order;
DROP FUNCTION IF EXISTS fn_order_total_with_tax;

DELIMITER $$

-- Task 2: place an order with two different products
CREATE PROCEDURE sp_place_order(
    IN p_customer VARCHAR(50),
    IN p_product1 INT, IN p_qty1 INT,
    IN p_product2 INT, IN p_qty2 INT,
    OUT p_order_no INT
)
BEGIN
    DECLARE v_stock1 INT;
    DECLARE v_stock2 INT;

    -- Any error: undo everything and pass the error to the caller
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_order_no = NULL;
        RESIGNAL;
    END;

    START TRANSACTION;

    IF p_customer IS NULL OR p_qty1 IS NULL OR p_qty2 IS NULL
       OR p_qty1 <= 0 OR p_qty2 <= 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Customer and positive quantities are required';
    END IF;

    IF p_product1 = p_product2 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Choose two different products';
    END IF;

    SELECT stock INTO v_stock1 FROM products WHERE product_id = p_product1 FOR UPDATE;
    SELECT stock INTO v_stock2 FROM products WHERE product_id = p_product2 FOR UPDATE;

    IF v_stock1 IS NULL OR v_stock2 IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Product not found';
    END IF;

    -- Task 5: business error
    IF v_stock1 < p_qty1 OR v_stock2 < p_qty2 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Insufficient stock';
    END IF;

    INSERT INTO orders (customer_name, order_date, status)
    VALUES (p_customer, CURDATE(), 'PENDING');
    SET p_order_no = LAST_INSERT_ID();

    INSERT INTO order_lines
    SELECT p_order_no, product_id, p_qty1, price FROM products WHERE product_id = p_product1;
    INSERT INTO order_lines
    SELECT p_order_no, product_id, p_qty2, price FROM products WHERE product_id = p_product2;

    UPDATE products SET stock = stock - p_qty1 WHERE product_id = p_product1;
    UPDATE products SET stock = stock - p_qty2 WHERE product_id = p_product2;

    COMMIT;
END $$

-- Task 3: order total including 18% tax
CREATE FUNCTION fn_order_total_with_tax(p_order_id INT)
RETURNS DECIMAL(10,2)
READS SQL DATA
BEGIN
    DECLARE v_total DECIMAL(10,2);

    SELECT COALESCE(SUM(quantity * unit_price), 0) INTO v_total
    FROM order_lines WHERE order_id = p_order_id;

    RETURN v_total * 1.18;
END $$

DELIMITER ;

CALL sp_place_order('Asha', 1, 2, 4, 1, @order_no);
SELECT @order_no AS new_order_number;
SELECT * FROM vw_order_summary WHERE order_id = @order_no;

SELECT order_id, customer_name, fn_order_total_with_tax(order_id) AS total_with_tax
FROM orders
ORDER BY order_id;


-- Task 3: Function vs Procedure
--   Point              Function                     Procedure
--   How to call        inside SELECT, WHERE         CALL
--   Returns            exactly one value (RETURN)   zero or more OUT values / result sets
--   Parameters         IN only                      IN, OUT, INOUT
--   COMMIT/ROLLBACK    not allowed                  allowed
--   Used for           calculations                 business operations


-- Task 5: how the caller sees the error
-- Remove the -- and run these lines one by one.
-- SET @order_no = NULL;
-- CALL sp_place_order('Bala', 1, 1, 3, 100, @order_no);
-- Result: ERROR 1644 (45000): Insufficient stock
-- SELECT @order_no;     -- NULL, and no order or stock change was saved
