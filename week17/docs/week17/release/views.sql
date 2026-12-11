-- Views for INFOMAN1/WEBDEV2 Week 17 Release
-- Version: 1.0.0-week17
-- Target Database: compro2_week17
-- Run Order: 3 of 4 (after seed.sql, before access_control.sql)
-- View DEFINER is set to the schema owner executing this script.
-- On restore, re-run this file as the authorized maintainer to reset DEFINER.

USE compro2_week17;

-- Inventory Report View
-- Joins products with categories and suppliers for read-only reporting
-- Granted SELECT to compro2_report@localhost via access_control.sql
CREATE OR REPLACE
    SQL SECURITY DEFINER
VIEW inventory_report AS
SELECT
    p.id AS product_id,
    p.name AS product_name,
    p.description AS product_description,
    p.price AS price,
    p.stock AS stock,
    c.id AS category_id,
    c.name AS category_name,
    s.id AS supplier_id,
    s.name AS supplier_name
FROM products p
JOIN product_categories c ON c.id = p.category_id
JOIN suppliers s ON s.id = p.supplier_id;

-- Low Stock Alert View
-- Products with stock below a threshold (configurable via WHERE clause)
CREATE OR REPLACE
    SQL SECURITY DEFINER
VIEW low_stock_alert AS
SELECT
    p.id AS product_id,
    p.name AS product_name,
    p.stock AS current_stock,
    c.name AS category_name,
    s.name AS supplier_name
FROM products p
JOIN product_categories c ON c.id = p.category_id
JOIN suppliers s ON s.id = p.supplier_id
WHERE p.stock < 10;

-- Stock Movement Summary View
-- Aggregated movements per product for reporting
CREATE OR REPLACE
    SQL SECURITY DEFINER
VIEW stock_movement_summary AS
SELECT
    p.id AS product_id,
    p.name AS product_name,
    COUNT(sm.id) AS movement_count,
    SUM(sm.quantity) AS total_quantity_received,
    MAX(sm.created_at) AS last_movement_at
FROM products p
LEFT JOIN stock_movements sm ON sm.product_id = p.id
GROUP BY p.id, p.name;