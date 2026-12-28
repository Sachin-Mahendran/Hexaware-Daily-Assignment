USE retail_inventory;

-- View the supplier phone number before the update.
SELECT supplier_id, supplier_name, supplier_phone
FROM suppliers
WHERE supplier_id = 1;

-- Correct the supplier phone number.
UPDATE suppliers
SET supplier_phone = '9111110001'
WHERE supplier_id = 1;

-- View the supplier phone number after the update.
SELECT supplier_id, supplier_name, supplier_phone
FROM suppliers
WHERE supplier_id = 1;

-- View the discontinued SKU before deleting it.
SELECT * FROM products WHERE sku = 'SKU110';

-- Remove the discontinued SKU.
DELETE FROM products
WHERE sku = 'SKU110';

-- Confirm that the SKU has been removed.
SELECT * FROM products WHERE sku = 'SKU110';

-- Explore the MySQL system databases.
SHOW DATABASES;
SHOW TABLES FROM information_schema;
SHOW TABLES FROM mysql;
SHOW TABLES FROM performance_schema;
SHOW TABLES FROM sys;

-- List tables in this schema, their storage engine and estimated row count.
SELECT TABLE_NAME, ENGINE, TABLE_ROWS
FROM information_schema.TABLES
WHERE TABLE_SCHEMA = 'retail_inventory';
