-- Set 1, Task 4 (run views.sql and procedures.sql first)
USE fulfilment_db;

DROP PROCEDURE IF EXISTS sp_follow_up_cursor;
DELIMITER $$
CREATE PROCEDURE sp_follow_up_cursor()
BEGIN
    DECLARE v_order_id INT;
    DECLARE v_done INT DEFAULT 0;

    DECLARE cur CURSOR FOR
        SELECT o.order_id FROM orders o
        WHERE o.status = 'PENDING'
          AND o.order_date < CURDATE() - INTERVAL 3 DAY
          AND NOT EXISTS (SELECT 1 FROM follow_ups f
                          WHERE f.order_id = o.order_id AND f.followup_date = CURDATE());

    -- Runs when there are no more rows to fetch
    DECLARE CONTINUE HANDLER FOR NOT FOUND SET v_done = 1;

    OPEN cur;
    read_loop: LOOP
        FETCH cur INTO v_order_id;
        IF v_done = 1 THEN
            LEAVE read_loop;
        END IF;

        INSERT INTO follow_ups (order_id, followup_date, note)
        VALUES (v_order_id, CURDATE(), 'Order pending for more than 3 days');
    END LOOP;
    CLOSE cur;
END $$
DELIMITER ;

-- Cursor version
CALL sp_follow_up_cursor();
SELECT 'Cursor version' AS method, order_id, followup_date, note FROM follow_ups;

-- Clear the rows so that the second method can be compared
TRUNCATE TABLE follow_ups;

-- Set-based version: one statement does the same work
INSERT INTO follow_ups (order_id, followup_date, note)
SELECT o.order_id, CURDATE(), 'Order pending for more than 3 days'
FROM orders o
WHERE o.status = 'PENDING'
  AND o.order_date < CURDATE() - INTERVAL 3 DAY
  AND NOT EXISTS (SELECT 1 FROM follow_ups f
                  WHERE f.order_id = o.order_id AND f.followup_date = CURDATE());

SELECT 'Set-based version' AS method, order_id, followup_date, note FROM follow_ups;
