-- Set 3, Tasks 2 to 4 (run reservation.sql first)
USE retail_db;

-- Task 2: products with stock below their category average (correlated subquery)
SELECT p.category, p.product_name, p.stock
FROM products p
WHERE p.stock < (
    SELECT AVG(x.stock)
    FROM products x
    WHERE x.category = p.category
)
ORDER BY p.category, p.stock;


-- Task 3: top 3 products by sales value in each category
WITH product_sales AS (
    SELECT p.category, p.product_name,
           SUM(ol.quantity * ol.unit_price) AS total_sales
    FROM products p
    JOIN order_lines ol ON ol.product_id = p.product_id
    GROUP BY p.product_id, p.category, p.product_name
),
ranked AS (
    SELECT category, product_name, total_sales,
           ROW_NUMBER() OVER (PARTITION BY category
                              ORDER BY total_sales DESC, product_name) AS position_no
    FROM product_sales
)
SELECT * FROM ranked
WHERE position_no <= 3
ORDER BY category, position_no;


-- Task 4: month-on-month change for each product using LAG and LEAD
-- (every product in the sample data has sales in every month)
WITH monthly AS (
    SELECT p.product_name,
           DATE_FORMAT(o.order_date, '%Y-%m') AS sales_month,
           SUM(ol.quantity * ol.unit_price) AS sales
    FROM order_lines ol
    JOIN orders o   ON o.order_id = ol.order_id
    JOIN products p ON p.product_id = ol.product_id
    GROUP BY p.product_name, DATE_FORMAT(o.order_date, '%Y-%m')
)
SELECT
    product_name,
    sales_month,
    sales,
    LAG(sales)  OVER (PARTITION BY product_name ORDER BY sales_month) AS previous_month,
    sales - LAG(sales) OVER (PARTITION BY product_name ORDER BY sales_month) AS change_amount,
    LEAD(sales) OVER (PARTITION BY product_name ORDER BY sales_month) AS next_month
FROM monthly
ORDER BY product_name, sales_month;
