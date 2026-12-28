# Set 1 – Retail Inventory Management

## Business problem
The original spreadsheet stores SKU, product name, category, supplier name, supplier phone, warehouse, quantity and reorder level in one row. Repeating supplier, category and warehouse details for many products causes duplicate data.

## 1. Normalisation to 3NF
We split the original sheet into four simple tables:
- `suppliers`: one row for each supplier and phone number.
- `categories`: one row for each product category.
- `warehouses`: one row for each warehouse.
- `products`: one row for each SKU. It stores product details and IDs that refer to the other tables.

Each table has a primary key. Product rows use foreign keys to connect to suppliers, categories and warehouses. This avoids repeating supplier phone, category name and warehouse name for every product.

### Anomalies in the original spreadsheet
- **Insert anomaly:** A new supplier cannot be saved unless a product row is also entered.
- **Update anomaly:** If a supplier changes phone number, several product rows may need to be changed. Missing one row creates inconsistent phone numbers.
- **Delete anomaly:** Deleting the last product supplied by a supplier may also remove the only stored copy of that supplier's details.

## 2. ER diagram
See `ER_Diagram.mmd`. One supplier, category or warehouse can be connected to many products.

## 3. Constraints used
- Primary keys identify each row.
- Foreign keys keep related IDs valid.
- `UNIQUE` prevents duplicate supplier phone numbers, category names, warehouse names and SKUs.
- `CHECK (quantity >= 0)` prevents negative stock.
- `DEFAULT 0` is used for quantity and `DEFAULT 5` for reorder level.
- `ON DELETE RESTRICT` prevents deleting a supplier/category/warehouse while products still refer to it.
- `ON UPDATE CASCADE` updates related foreign-key values if a parent key changes.

## 4. Sample data
`seed_data.sql` inserts 10 suppliers, 10 categories, 10 warehouses and 10 products.

## 5. Failing insert practice
`failing_inserts.sql` contains four statements that should fail:
1. Duplicate SKU.
2. Product with a supplier ID that does not exist.
3. Negative quantity.
4. NULL product name.

Run each statement separately after running the schema and seed scripts. The expected reason is recorded in `failing_insert_evidence.txt`. MySQL Workbench may show a different error number depending on the exact constraint name/version, but the reason should match.

## 6. Update and delete demonstration
Run `operations.sql`. It selects the supplier phone before and after the update, then selects a discontinued SKU before and after deleting it.

## 7. System databases and table information
The last part of `operations.sql` contains simple queries to view the four MySQL system databases and to list this schema's tables, storage engine and estimated row count from `information_schema`.
