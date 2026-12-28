-- Set 2, Tasks 2, 3 and 5 (run views.sql first)
USE insurance_db;

DROP PROCEDURE IF EXISTS sp_renew_policy;
DROP FUNCTION IF EXISTS fn_premium_with_no_claim_discount;

DELIMITER $$

-- Task 3: 5% discount for each no-claim year, maximum 25%
CREATE FUNCTION fn_premium_with_no_claim_discount(
    p_premium DECIMAL(10,2),
    p_years INT
)
RETURNS DECIMAL(10,2)
DETERMINISTIC
NO SQL
BEGIN
    RETURN p_premium - (p_premium * LEAST(p_years * 5, 25) / 100);
END $$

-- Task 2 and Task 5
CREATE PROCEDURE sp_renew_policy(
    IN p_policy_id INT,
    INOUT p_count INT               -- running count of renewed policies
)
BEGIN
    DECLARE v_status VARCHAR(10);
    DECLARE v_due DATE;
    DECLARE v_base DECIMAL(10,2);
    DECLARE v_old DECIMAL(10,2);
    DECLARE v_new DECIMAL(10,2);
    DECLARE v_years INT;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;

    SELECT status, due_date, base_premium, premium, no_claim_years
    INTO v_status, v_due, v_base, v_old, v_years
    FROM policies WHERE policy_id = p_policy_id FOR UPDATE;

    IF v_status IS NULL THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Policy not found';
    END IF;

    IF v_status <> 'ACTIVE' OR v_due < CURDATE() THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Policy is not active';
    END IF;

    IF v_due > CURDATE() + INTERVAL 30 DAY THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Policy is not yet due for renewal';
    END IF;

    IF EXISTS (SELECT 1 FROM claims WHERE policy_id = p_policy_id AND status = 'PENDING') THEN
        SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT = 'Policy has a pending claim';
    END IF;

    -- Base premium goes up 5% on renewal, then the discount is applied
    SET v_base = v_base * 1.05;
    SET v_new = fn_premium_with_no_claim_discount(v_base, v_years);

    UPDATE policies
    SET base_premium = v_base,
        premium = v_new,
        due_date = due_date + INTERVAL 1 YEAR
    WHERE policy_id = p_policy_id;

    INSERT INTO policy_audit (policy_id, action, old_premium, new_premium, action_time)
    VALUES (p_policy_id, 'RENEWED', v_old, v_new, NOW());

    COMMIT;
    SET p_count = COALESCE(p_count, 0) + 1;
END $$

DELIMITER ;

-- Task 3: report using the function
SELECT policy_id, policy_type, base_premium, no_claim_years,
       fn_premium_with_no_claim_discount(base_premium, no_claim_years) AS discounted_premium
FROM policies
ORDER BY policy_id;

-- Task 2 and 5: the same variable keeps counting
SET @processed = 0;
CALL sp_renew_policy(101, @processed);
CALL sp_renew_policy(103, @processed);
SELECT @processed AS policies_processed;      -- 2

SELECT * FROM policy_audit;

-- Error cases: remove the -- and run one line at a time
-- CALL sp_renew_policy(102, @processed);   -- Policy has a pending claim
-- CALL sp_renew_policy(105, @processed);   -- Policy is not active (due date is over)
-- CALL sp_renew_policy(101, @processed);   -- Policy is not yet due (already renewed)
-- CALL sp_renew_policy(999, @processed);   -- Policy not found
