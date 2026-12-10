-- Setup for the Olist project (MySQL)
-- Run order: 00_setup.sql, then 01_analysis_queries.sql

-- 1. Database
CREATE DATABASE IF NOT EXISTS olist_project;
USE olist_project;

-- 2. Load data
-- I loaded the 8 clean CSV files from data/clean/ with the DBeaver import tool.
-- DBeaver created one table per file, with the same name:
-- customers_clean, orders_clean, order_items_clean, payments_clean,
-- reviews_clean, products_clean, seller_clean, category_name_clean

-- 3. Fix date types in orders_clean
-- The import read the dates as text, so I changed them to DATETIME.
ALTER TABLE orders_clean
    MODIFY order_purchase_timestamp DATETIME,
    MODIFY order_approved_at DATETIME,
    MODIFY order_delivered_carrier_date DATETIME,
    MODIFY order_delivered_customer_date DATETIME,
    MODIFY order_estimated_delivery_date DATETIME;

-- 4. Add delivery_status column to orders_clean
ALTER TABLE orders_clean ADD COLUMN delivery_status VARCHAR(20);
UPDATE orders_clean
SET delivery_status = CASE
    WHEN is_late = 1 THEN 'late'
    WHEN is_late = 0 THEN 'On time'
    ELSE 'Not delivered'
END;

-- 5. Fix reviews_clean
-- The first import had two comment columns that the clean file does not have.
-- I emptied the table, dropped the two columns, then imported the clean file again.
TRUNCATE TABLE reviews_clean;
ALTER TABLE reviews_clean
    DROP COLUMN review_comment_title,
    DROP COLUMN review_comment_message;

-- 6. Checks
SELECT COUNT(*) FROM reviews_clean;
DESCRIBE reviews_clean;