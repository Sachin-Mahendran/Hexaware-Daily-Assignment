-- Set 3, Tasks 2, 3 and 5 (run views.sql first)
USE telecom_db;

DROP PROCEDURE IF EXISTS sp_recharge;
DROP FUNCTION IF EXISTS fn_validity_days_left;

DELIMITER $$

-- Task 2 and Task 5
CREATE PROCEDURE sp_recharge(
    IN p_subscriber_id INT,
    IN p_plan_id INT,
    IN p_amount DECIMAL(10,2),
    OUT p_new_balance DECIMAL(10,2)
)
BEGIN
    DECLARE v_type VARCHAR(10);
    DECLARE v_amount DECIMAL(10,2);
    DECLARE v_days INT;
    DECLARE v_active INT;

    -- Task 5: catches SQL errors and our SIGNAL errors
    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SET p_new_balance = NULL;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT plan_type INTO v_type
    FROM subscribers WHERE subscriber_id = p_subscriber_id FOR UPDATE;

    IF v_type IS NULL OR v_type <> 'PREPAID' THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Prepaid subscriber not found';
    END IF;

    SELECT amount, validity_days, is_active INTO v_amount, v_days, v_active
    FROM plans WHERE plan_id = p_plan_id;

    IF v_active IS NULL OR v_active = 0 THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Plan is not available';
    END IF;

    IF p_amount IS NULL OR p_amount <> v_amount THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Amount does not match the plan';
    END IF;

    UPDATE subscribers
    SET balance = balance + p_amount,
        valid_till = GREATEST(COALESCE(valid_till, CURDATE()), CURDATE()) + INTERVAL v_days DAY
    WHERE subscriber_id = p_subscriber_id;

    INSERT INTO recharge_history (subscriber_id, plan_id, amount, recharge_time)
    VALUES (p_subscriber_id, p_plan_id, p_amount, NOW());

    SELECT balance INTO p_new_balance
    FROM subscribers WHERE subscriber_id = p_subscriber_id;

    COMMIT;
END $$

-- Task 3: days left, 0 if already expired
CREATE FUNCTION fn_validity_days_left(p_valid_till DATE)
RETURNS INT
NOT DETERMINISTIC
NO SQL
BEGIN
    RETURN GREATEST(DATEDIFF(COALESCE(p_valid_till, CURDATE()), CURDATE()), 0);
END $$

DELIMITER ;

CALL sp_recharge(1, 1, 99, @new_balance);
SELECT @new_balance AS new_balance;              -- 119.00

SELECT name, balance, valid_till,
       fn_validity_days_left(valid_till) AS days_left
FROM vw_prepaid_subscribers;

SELECT * FROM vw_recharge_summary;

-- Task 5: remove the -- and run one line at a time
-- CALL sp_recharge(1, 1, 50, @new_balance);   -- Amount does not match the plan
-- CALL sp_recharge(1, 3, 149, @new_balance);  -- Plan is not available
-- CALL sp_recharge(4, 1, 99, @new_balance);   -- Prepaid subscriber not found
