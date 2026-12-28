-- Day 8, Set 2: Airline Seat Booking (MySQL 8.4)
-- Run this file first. ranking_report.sql uses these tables.

DROP DATABASE IF EXISTS airline_db;
CREATE DATABASE airline_db;
USE airline_db;

CREATE TABLE seats (
    flight_no VARCHAR(10),
    seat_no   VARCHAR(5),
    status    VARCHAR(10) NOT NULL DEFAULT 'AVAILABLE',
    PRIMARY KEY (flight_no, seat_no)
);

CREATE TABLE bookings (
    booking_id     INT AUTO_INCREMENT PRIMARY KEY,
    flight_no      VARCHAR(10) NOT NULL,
    seat_no        VARCHAR(5) NOT NULL,
    passenger_name VARCHAR(50) NOT NULL,
    fare           DECIMAL(10,2) NOT NULL,
    UNIQUE (flight_no, seat_no),                -- extra safety: one booking per seat
    FOREIGN KEY (flight_no, seat_no) REFERENCES seats(flight_no, seat_no)
);

INSERT INTO seats (flight_no, seat_no) VALUES
('AI101','1A'),('AI101','1B'),('AI101','1C'),('AI101','2A'),('AI101','2B'),('AI101','2C'),
('AI202','1A'),('AI202','1B'),('AI202','1C'),('AI202','2A'),('AI202','2B');


-- Task 1: booking transaction
DROP PROCEDURE IF EXISTS book_seat;
DELIMITER $$
CREATE PROCEDURE book_seat(
    IN p_flight VARCHAR(10),
    IN p_seat VARCHAR(5),
    IN p_name VARCHAR(50),
    IN p_fare DECIMAL(10,2)
)
BEGIN
    DECLARE v_status VARCHAR(10);

    DECLARE EXIT HANDLER FOR SQLEXCEPTION
    BEGIN
        ROLLBACK;
        SELECT 'FAILED: error occurred, booking rolled back' AS result;
    END;

    START TRANSACTION;

    -- Lock the seat row so that no one else can book it at the same time
    SELECT status INTO v_status
    FROM seats
    WHERE flight_no = p_flight AND seat_no = p_seat
    FOR UPDATE;

    IF v_status = 'AVAILABLE' THEN
        INSERT INTO bookings (flight_no, seat_no, passenger_name, fare)
        VALUES (p_flight, p_seat, p_name, p_fare);

        UPDATE seats SET status = 'BOOKED'
        WHERE flight_no = p_flight AND seat_no = p_seat;

        COMMIT;
        SELECT CONCAT('SUCCESS: ', p_seat, ' booked for ', p_name) AS result;
    ELSE
        ROLLBACK;
        SELECT CONCAT('FAILED: seat ', p_seat, ' is not available') AS result;
    END IF;
END $$
DELIMITER ;

CALL book_seat('AI101','1A','Meena', 6500);
CALL book_seat('AI101','1B','Rahul', 6500);   -- same fare as Meena (tie)
CALL book_seat('AI101','1C','Sneha', 5000);
CALL book_seat('AI101','2A','Vijay', 4500);
CALL book_seat('AI101','2B','Priya', 4500);   -- another tie
CALL book_seat('AI202','1A','Imran', 8000);
CALL book_seat('AI202','1B','Lakshmi', 7200);
CALL book_seat('AI202','1C','Joseph', 7200);
CALL book_seat('AI202','2A','Anita', 6000);
CALL book_seat('AI101','1A','Suresh', 7000);  -- already booked, must fail

SELECT * FROM bookings;


-- Task 2: two customers booking the same seat
-- These lines are comments. Open two separate connections (two sessions).
--
--   Step 1  Session A:  USE airline_db;
--                       START TRANSACTION;
--                       SELECT status FROM seats
--                       WHERE flight_no='AI101' AND seat_no='2C' FOR UPDATE;
--   Step 2  Session B:  USE airline_db;
--                       CALL book_seat('AI101','2C','Customer B', 4800);
--                       -- this keeps waiting
--   Step 3  Session A:  INSERT INTO bookings (flight_no, seat_no, passenger_name, fare)
--                       VALUES ('AI101','2C','Customer A', 4800);
--                       UPDATE seats SET status='BOOKED'
--                       WHERE flight_no='AI101' AND seat_no='2C';
--                       COMMIT;
--   Step 4  Session B now continues and shows: FAILED: seat 2C is not available
--
-- Run Step 3 within 50 seconds, otherwise Session B gets a lock wait timeout.
