-- Additive Migration for INFOMAN1/WEBDEV2 Week 17 Release
-- Version: 1.0.0-week17
-- Target Database: compro2_week17
-- Run Order: After initial schema installation, as needed for existing databases
-- Run once as an authorized schema maintainer after backing up the database.
-- This migration adds CHECK constraints and refreshes views for existing installations.

USE compro2_week17;

-- Add CHECK constraint for non-negative stock (idempotent)
ALTER TABLE products
    ADD CONSTRAINT IF NOT EXISTS chk_products_stock_nonnegative CHECK (stock >= 0);

-- Add CHECK constraint for positive movement quantity (idempotent)
ALTER TABLE stock_movements
    ADD CONSTRAINT IF NOT EXISTS chk_stock_movements_quantity_positive CHECK (quantity > 0);

-- Refresh views to ensure DEFINER matches current maintainer session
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

-- Migration log entry (manual tracking)
-- INSERT INTO schema_migrations (version, description, applied_at)
-- VALUES ('1.0.0-week17', 'Add CHECK constraints and refresh views', NOW(6));