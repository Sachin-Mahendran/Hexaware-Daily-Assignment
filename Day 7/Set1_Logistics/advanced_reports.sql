-- Day 7 | Set 1 : Logistics Shipment Analysis (MySQL)
DROP DATABASE IF EXISTS logistics_db;
CREATE DATABASE logistics_db;
USE logistics_db;

CREATE TABLE hubs      (hub_id INT PRIMARY KEY, hub_name VARCHAR(30) NOT NULL);
CREATE TABLE carriers  (carrier_id INT PRIMARY KEY, carrier_name VARCHAR(30) NOT NULL);
CREATE TABLE customers (customer_id INT PRIMARY KEY, customer_name VARCHAR(30) NOT NULL);
CREATE TABLE employees (
    emp_id INT PRIMARY KEY, emp_name VARCHAR(30) NOT NULL,
    hub_id INT NOT NULL, supervisor_id INT,
    FOREIGN KEY (hub_id) REFERENCES hubs(hub_id),
    FOREIGN KEY (supervisor_id) REFERENCES employees(emp_id)
);
CREATE TABLE shipments (
    shipment_id INT PRIMARY KEY, customer_id INT NOT NULL,
    origin_hub INT NOT NULL, dest_hub INT NOT NULL, carrier_id INT NOT NULL,
    ship_date DATE NOT NULL, promised_date DATE NOT NULL, cost DECIMAL(8,2) NOT NULL,
    FOREIGN KEY (customer_id) REFERENCES customers(customer_id),
    FOREIGN KEY (origin_hub) REFERENCES hubs(hub_id),
    FOREIGN KEY (dest_hub) REFERENCES hubs(hub_id),
    FOREIGN KEY (carrier_id) REFERENCES carriers(carrier_id)
);
CREATE TABLE delivery_events (
    event_id INT PRIMARY KEY AUTO_INCREMENT, shipment_id INT NOT NULL,
    event_type VARCHAR(20) NOT NULL, event_date DATE NOT NULL,
    FOREIGN KEY (shipment_id) REFERENCES shipments(shipment_id)
);

INSERT INTO hubs VALUES (1,'Chennai'),(2,'Madurai'),(3,'Coimbatore'),(4,'Salem');
INSERT INTO carriers VALUES (1,'BlueDart'),(2,'DTDC'),(3,'Delhivery'),(4,'Ecom');
INSERT INTO customers VALUES (1,'Arun'),(2,'Priya'),(3,'Karthik'),(4,'Divya'),(5,'Suresh');
INSERT INTO employees VALUES
(1,'Ramesh',1,NULL),(2,'Lakshmi',1,1),(3,'Farook',2,1),(4,'Anitha',2,3),(5,'John',3,1);
-- Salem (hub 4) sends no shipments
INSERT INTO shipments VALUES
(101,1,1,2,1,'2026-09-01','2026-09-03',500),
(102,1,2,3,2,'2026-09-02','2026-09-05',700),
(103,1,3,4,1,'2026-09-04','2026-09-07',900),
(104,1,1,1,3,'2026-09-06','2026-09-07',300),
(105,2,1,2,2,'2026-09-08','2026-09-10',650),
(106,2,2,1,3,'2026-09-09','2026-09-12',800),
(107,3,3,2,2,'2026-09-11','2026-09-14',450),
(108,3,1,3,1,'2026-09-15','2026-09-17',1200),
(109,4,2,4,3,'2026-09-18','2026-09-21',550),
(110,4,3,1,1,'2026-09-20','2026-09-23',600);
-- Shipment 110 is still in transit
INSERT INTO delivery_events (shipment_id, event_type, event_date) VALUES
(101,'DELIVERED','2026-09-03'),(102,'DELIVERED','2026-09-09'),
(103,'DELIVERED','2026-09-07'),(104,'DELIVERED','2026-09-07'),
(105,'DELIVERED','2026-09-15'),(106,'DELIVERED','2026-09-13'),
(107,'DELIVERED','2026-09-20'),(108,'DELIVERED','2026-09-18'),
(109,'DELIVERED','2026-09-22'),(110,'IN_TRANSIT','2026-09-22');

-- Delay = delivered date - promised date

-- ========== Q1. Shipments delayed by more than 2 days, with carrier ==========
SELECT s.shipment_id, c.carrier_name, DATEDIFF(e.event_date, s.promised_date) AS delay_days
FROM shipments s
INNER JOIN carriers c ON s.carrier_id = c.carrier_id
INNER JOIN delivery_events e ON s.shipment_id = e.shipment_id AND e.event_type = 'DELIVERED'
WHERE DATEDIFF(e.event_date, s.promised_date) > 2
ORDER BY delay_days DESC;

-- ========== Q2. Hubs with no outbound shipments ==========
SELECT h.hub_name
FROM hubs h
LEFT JOIN shipments s ON h.hub_id = s.origin_hub
WHERE s.shipment_id IS NULL;

-- ========== Q3. Employees with their supervisors ==========
SELECT e.emp_name AS employee, IFNULL(m.emp_name, 'No supervisor') AS supervisor
FROM employees e
LEFT JOIN employees m ON e.supervisor_id = m.emp_id
ORDER BY e.emp_id;

-- ========== Q4. Shipment details with customer and hub names ==========
SELECT s.shipment_id, c.customer_name, o.hub_name AS from_hub, d.hub_name AS to_hub, s.cost
FROM shipments s
INNER JOIN customers c ON s.customer_id = c.customer_id
INNER JOIN hubs o ON s.origin_hub = o.hub_id
INNER JOIN hubs d ON s.dest_hub = d.hub_id
ORDER BY s.shipment_id;

-- ========== Q5. Shipment count for every carrier ==========
SELECT c.carrier_name, COUNT(s.shipment_id) AS shipments
FROM shipments s
RIGHT JOIN carriers c ON s.carrier_id = c.carrier_id
GROUP BY c.carrier_id, c.carrier_name
ORDER BY shipments DESC, c.carrier_name;

-- ========== Q6. Customers who never shipped ==========
SELECT c.customer_name
FROM customers c
LEFT JOIN shipments s ON c.customer_id = s.customer_id
WHERE s.shipment_id IS NULL;

-- ========== Q7. Shipments not yet delivered ==========
SELECT s.shipment_id, s.ship_date, s.promised_date
FROM shipments s
LEFT JOIN delivery_events e ON s.shipment_id = e.shipment_id AND e.event_type = 'DELIVERED'
WHERE e.event_id IS NULL;

-- ========== Q8. Employees working in the same hub (pairs) ==========
SELECT a.emp_name AS employee_1, b.emp_name AS employee_2, h.hub_name
FROM employees a
INNER JOIN employees b ON a.hub_id = b.hub_id AND a.emp_id < b.emp_id
INNER JOIN hubs h ON a.hub_id = h.hub_id
ORDER BY h.hub_id;

-- ========== Q9. Total shipping cost from every hub ==========
SELECT h.hub_name, IFNULL(SUM(s.cost), 0) AS total_cost
FROM shipments s
RIGHT JOIN hubs h ON s.origin_hub = h.hub_id
GROUP BY h.hub_id, h.hub_name
ORDER BY total_cost DESC;

-- ========== Q10. Average delay per carrier ==========
SELECT c.carrier_name,
       ROUND(AVG(DATEDIFF(e.event_date, s.promised_date)), 2) AS avg_delay_days
FROM carriers c
INNER JOIN shipments s ON c.carrier_id = s.carrier_id
INNER JOIN delivery_events e ON s.shipment_id = e.shipment_id AND e.event_type = 'DELIVERED'
GROUP BY c.carrier_id, c.carrier_name
ORDER BY avg_delay_days DESC;

-- ========== S1. Customers who shipped to every hub (NOT EXISTS) ==========
-- Meaning: there is no hub that this customer has not shipped to
SELECT c.customer_name
FROM customers c
WHERE NOT EXISTS (
    SELECT 1 FROM hubs h
    WHERE NOT EXISTS (
        SELECT 1 FROM shipments s
        WHERE s.customer_id = c.customer_id AND s.dest_hub = h.hub_id));

-- ========== S2. Carriers with average delay above overall average (IN) ==========
SELECT carrier_name
FROM carriers
WHERE carrier_id IN (
    SELECT s.carrier_id
    FROM shipments s
    INNER JOIN delivery_events e ON s.shipment_id = e.shipment_id AND e.event_type = 'DELIVERED'
    GROUP BY s.carrier_id
    HAVING AVG(DATEDIFF(e.event_date, s.promised_date)) > (
        SELECT AVG(DATEDIFF(e2.event_date, s2.promised_date))
        FROM shipments s2
        INNER JOIN delivery_events e2 ON s2.shipment_id = e2.shipment_id AND e2.event_type = 'DELIVERED'));

-- ========== S3. Shipments costlier than ANY Delhivery shipment ==========
SELECT shipment_id, cost
FROM shipments
WHERE cost > ANY (SELECT cost FROM shipments WHERE carrier_id = 3)
  AND carrier_id <> 3
ORDER BY cost;

-- ========== S4. Shipments costlier than ALL Delhivery shipments ==========
SELECT shipment_id, cost
FROM shipments
WHERE cost > ALL (SELECT cost FROM shipments WHERE carrier_id = 3)
ORDER BY cost;

-- ========== R1a. Customers who have shipped (subquery) ==========
SELECT customer_name FROM customers
WHERE EXISTS (SELECT 1 FROM shipments s WHERE s.customer_id = customers.customer_id)
ORDER BY customer_name;

-- ========== R1b. Same as R1a using a join ==========
SELECT DISTINCT c.customer_name
FROM customers c
INNER JOIN shipments s ON s.customer_id = c.customer_id
ORDER BY c.customer_name;

-- ========== R2a. Hubs that have sent shipments (subquery) ==========
SELECT hub_name FROM hubs
WHERE hub_id IN (SELECT origin_hub FROM shipments)
ORDER BY hub_name;

-- ========== R2b. Same as R2a using a join ==========
SELECT DISTINCT h.hub_name
FROM hubs h
INNER JOIN shipments s ON s.origin_hub = h.hub_id
ORDER BY h.hub_name;

-- ========== N1. Second-highest shipping cost per hub (nested) ==========
SELECT h.hub_name, MAX(s.cost) AS second_highest_cost
FROM shipments s
INNER JOIN hubs h ON s.origin_hub = h.hub_id
WHERE s.cost < (SELECT MAX(s2.cost) FROM shipments s2 WHERE s2.origin_hub = s.origin_hub)
GROUP BY h.hub_id, h.hub_name;
