-- Set 2, Tasks 3 to 5 (run booking_transaction.sql first)
USE airline_db;

-- Task 3: RANK and DENSE_RANK
SELECT
    flight_no,
    passenger_name,
    fare,
    RANK()       OVER (PARTITION BY flight_no ORDER BY fare DESC) AS fare_rank,
    DENSE_RANK() OVER (PARTITION BY flight_no ORDER BY fare DESC) AS fare_dense_rank
FROM bookings
ORDER BY flight_no, fare DESC, booking_id;

-- Difference when fares are tied:
-- Both functions give the same number to equal fares.
-- RANK skips the next numbers: AI101 gives 1, 1, 3, 4, 4
-- DENSE_RANK does not skip:    AI101 gives 1, 1, 2, 3, 3


-- Task 4: same report as a CTE, with running total of revenue per flight
WITH ranked AS (
    SELECT
        booking_id,
        flight_no,
        passenger_name,
        fare,
        RANK()       OVER (PARTITION BY flight_no ORDER BY fare DESC) AS fare_rank,
        DENSE_RANK() OVER (PARTITION BY flight_no ORDER BY fare DESC) AS fare_dense_rank
    FROM bookings
)
SELECT
    flight_no,
    passenger_name,
    fare,
    fare_rank,
    fare_dense_rank,
    -- booking_id is added so that tied fares are totalled one row at a time
    SUM(fare) OVER (PARTITION BY flight_no ORDER BY fare DESC, booking_id) AS running_revenue
FROM ranked
ORDER BY flight_no, fare DESC, booking_id;


-- Task 5: passengers who paid more than their flight's average (correlated subquery)
SELECT b.flight_no, b.passenger_name, b.fare
FROM bookings b
WHERE b.fare > (
    SELECT AVG(x.fare)
    FROM bookings x
    WHERE x.flight_no = b.flight_no      -- uses the outer row's flight
)
ORDER BY b.flight_no, b.fare DESC;
