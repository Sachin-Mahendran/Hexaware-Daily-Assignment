-- Set 3, Task 4 (run views.sql and procedures.sql first)
-- To run this file again, start again from views.sql, or the test users get added twice.
USE telecom_db;

-- Add 5000 test subscribers so that the time difference can be seen
INSERT INTO subscribers (name, mobile, plan_type, balance)
WITH digits AS (
    SELECT 0 AS d UNION ALL SELECT 1 UNION ALL SELECT 2 UNION ALL SELECT 3 UNION ALL SELECT 4
    UNION ALL SELECT 5 UNION ALL SELECT 6 UNION ALL SELECT 7 UNION ALL SELECT 8 UNION ALL SELECT 9
)
SELECT 'Test User', '9999999999', 'PREPAID', b.d * 10
FROM digits a, digits b, digits c, digits e
WHERE e.d < 5;

DROP PROCEDURE IF EXISTS sp_low_balance_cursor;
DELIMITER $$
CREATE PROCEDURE sp_low_balance_cursor()
BEGIN
    DECLARE v_id INT;
    DECLARE v_done INT DEFAULT 0;

    DECLARE cur CURSOR FOR
        SELECT subscriber_id FROM vw_prepaid_subscribers WHERE balance < 50;

    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    OPEN cur;
    read_loop: LOOP
        FETCH cur INTO v_id;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        INSERT INTO notifications (subscriber_id, message, created_at)
        VALUES (v_id, 'Low balance. Please recharge.', NOW());
    END LOOP;
    CLOSE cur;
END $$
DELIMITER ;

-- Method 1: cursor
SET @start = NOW(6);
START TRANSACTION;
CALL sp_low_balance_cursor();
COMMIT;
SELECT TIMESTAMPDIFF(MICROSECOND, @start, NOW(6)) / 1000 AS cursor_time_ms;
SELECT COUNT(*) AS rows_added_by_cursor FROM notifications;

TRUNCATE TABLE notifications;

-- Method 2: one INSERT ... SELECT
SET @start = NOW(6);
START TRANSACTION;
INSERT INTO notifications (subscriber_id, message, created_at)
SELECT subscriber_id, 'Low balance. Please recharge.', NOW()
FROM vw_prepaid_subscribers
WHERE balance < 50;
COMMIT;
SELECT TIMESTAMPDIFF(MICROSECOND, @start, NOW(6)) / 1000 AS insert_select_time_ms;
SELECT COUNT(*) AS rows_added_by_insert_select FROM notifications;
