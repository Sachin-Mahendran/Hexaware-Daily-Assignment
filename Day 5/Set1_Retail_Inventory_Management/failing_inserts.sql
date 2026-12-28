USE retail_inventory;

-- Run ONE statement at a time. Every statement below is expected to fail.

-- 1. Duplicate primary key: SKU101 already exists.
INSERT INTO products
(sku, product_name, category_id, supplier_id, warehouse_id, quantity, reorder_level)
VALUES ('SKU101', 'Duplicate Notebook', 1, 1, 1, 10, 2);

-- 2. Missing parent: supplier_id 999 does not exist.
INSERT INTO products
(sku, product_name, category_id, supplier_id, warehouse_id, quantity, reorder_level)
VALUES ('SKU201', 'Unknown Supplier Item', 1, 999, 1, 10, 2);

-- 3. Negative quantity is blocked by the CHECK constraint.
INSERT INTO products
(sku, product_name, category_id, supplier_id, warehouse_id, quantity, reorder_level)
VALUES ('SKU202', 'Negative Stock Item', 1, 1, 1, -5, 2);

-- 4. NULL in a mandatory column is blocked by NOT NULL.
INSERT INTO products
(sku, product_name, category_id, supplier_id, warehouse_id, quantity, reorder_level)
VALUES ('SKU203', NULL, 1, 1, 1, 10, 2);
