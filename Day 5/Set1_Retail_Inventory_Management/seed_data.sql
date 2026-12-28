USE retail_inventory;

INSERT INTO suppliers (supplier_name, supplier_phone) VALUES
('ABC Traders', '9000000001'),
('Bright Supplies', '9000000002'),
('City Wholesale', '9000000003'),
('Delta Distributors', '9000000004'),
('Evergreen Supply', '9000000005'),
('Fast Track Traders', '9000000006'),
('Global Goods', '9000000007'),
('Home Needs Supply', '9000000008'),
('India Retail Source', '9000000009'),
('Jupiter Suppliers', '9000000010');

INSERT INTO categories (category_name) VALUES
('Stationery'), ('Electronics'), ('Kitchen'), ('Furniture'), ('Cleaning'),
('Personal Care'), ('Groceries'), ('Clothing'), ('Toys'), ('Sports');

INSERT INTO warehouses (warehouse_name) VALUES
('North Warehouse'), ('South Warehouse'), ('East Warehouse'), ('West Warehouse'),
('Central Warehouse'), ('City Warehouse'), ('Airport Warehouse'), ('Market Warehouse'),
('Industrial Warehouse'), ('Main Warehouse');

INSERT INTO products
(sku, product_name, category_id, supplier_id, warehouse_id, quantity, reorder_level) VALUES
('SKU101', 'Notebook', 1, 1, 1, 120, 20),
('SKU102', 'Wireless Mouse', 2, 2, 2, 45, 10),
('SKU103', 'Water Bottle', 3, 3, 3, 80, 15),
('SKU104', 'Office Chair', 4, 4, 4, 18, 5),
('SKU105', 'Floor Cleaner', 5, 5, 5, 60, 12),
('SKU106', 'Hand Wash', 6, 6, 6, 75, 15),
('SKU107', 'Rice Bag', 7, 7, 7, 100, 25),
('SKU108', 'Cotton Shirt', 8, 8, 8, 35, 8),
('SKU109', 'Building Blocks', 9, 9, 9, 22, 5),
('SKU110', 'Football', 10, 10, 10, 28, 6);
