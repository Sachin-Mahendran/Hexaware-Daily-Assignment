-- Set 2, Tasks 4 and 5 (run views.sql and procedures.sql first)
-- A policy is treated as lapsed when it is ACTIVE but its due date has passed.
USE insurance_db;
SET SQL_SAFE_UPDATES = 0;   -- Workbench blocks some updates without this

DROP PROCEDURE IF EXISTS sp_lapse_policies_cursor;
DELIMITER $$
CREATE PROCEDURE sp_lapse_policies_cursor(INOUT p_count INT)
BEGIN
    DECLARE v_policy_id INT;
    DECLARE v_premium DECIMAL(10,2);
    DECLARE v_done INT DEFAULT 0;

    DECLARE cur CURSOR FOR
        SELECT policy_id, premium FROM policies
        WHERE status = 'ACTIVE' AND due_date < CURDATE()
        FOR UPDATE;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        RESIGNAL;
    END;

    START TRANSACTION;
    OPEN cur;
    read_loop: LOOP
        FETCH cur INTO v_policy_id, v_premium;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        UPDATE policies SET status = 'LAPSED' WHERE policy_id = v_policy_id;

        INSERT INTO policy_audit (policy_id, action, old_premium, new_premium, action_time)
        VALUES (v_policy_id, 'LAPSED', v_premium, v_premium, NOW());

        SET p_count = COALESCE(p_count, 0) + 1;
    END LOOP;
    CLOSE cur;
    COMMIT;
END $$
DELIMITER ;

-- Cursor version. @processed continues from procedures.sql
-- if both files are run in the same connection.
CALL sp_lapse_policies_cursor(@processed);
SELECT @processed AS policies_processed;      -- 4 (2 renewed + 2 lapsed), or 2 in a new connection
SELECT policy_id, status FROM policies WHERE policy_id IN (104, 105);
SELECT * FROM policy_audit WHERE action = 'LAPSED';

-- Reset the two policies to test the set-based version
UPDATE policies SET status = 'ACTIVE' WHERE policy_id IN (104, 105);
DELETE FROM policy_audit WHERE action = 'LAPSED' AND policy_id IN (104, 105);

-- Set-based version: log first, then update
START TRANSACTION;

INSERT INTO policy_audit (policy_id, action, old_premium, new_premium, action_time)
SELECT policy_id, 'LAPSED', premium, premium, NOW()
FROM policies
WHERE status = 'ACTIVE' AND due_date < CURDATE();

UPDATE policies SET status = 'LAPSED'
WHERE status = 'ACTIVE' AND due_date < CURDATE();

SELECT ROW_COUNT() AS policies_lapsed;
COMMIT;

SELECT policy_id, status FROM policies WHERE policy_id IN (104, 105);
SELECT * FROM policy_audit WHERE action = 'LAPSED';
