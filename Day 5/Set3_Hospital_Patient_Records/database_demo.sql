-- CAUTION: This file drops only the separate practice database named
-- hospital_drop_recreate_demo. Do not change this to a database containing
-- important data.

CREATE DATABASE IF NOT EXISTS hospital_drop_recreate_demo;
USE hospital_drop_recreate_demo;

CREATE TABLE demo_table (
    demo_id INT AUTO_INCREMENT PRIMARY KEY,
    demo_value VARCHAR(50)
);

INSERT INTO demo_table (demo_value) VALUES ('This row will be removed');
SELECT * FROM demo_table;

-- DROP DATABASE removes the practice database and its tables/data.
DROP DATABASE hospital_drop_recreate_demo;

-- Recreate the same empty database.
CREATE DATABASE hospital_drop_recreate_demo;
SHOW DATABASES LIKE 'hospital_drop_recreate_demo';

-- The table and row do not return automatically; the recreated database is empty.
USE hospital_drop_recreate_demo;
SHOW TABLES;

-- Optional cleanup after checking the result:
-- DROP DATABASE hospital_drop_recreate_demo;
