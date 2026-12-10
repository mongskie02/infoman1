-- Additive MySQL 8 migration for Week 16.
-- Run only by an authorized schema maintainer after backing up compro2_finals.
-- This migration does not modify, drop, or reorder seed data.

USE compro2_finals;

-- Preconditions: existing products.stock values must be >= 0.
SELECT id, stock
FROM products
WHERE stock < 0
ORDER BY id;
-- Stop and repair these rows if the query returns any result.

ALTER TABLE products
    ADD CONSTRAINT chk_products_stock_nonnegative CHECK (stock >= 0);

-- Preconditions: existing stock_movements.quantity values must be > 0.
SELECT id, quantity
FROM stock_movements
WHERE quantity <= 0
ORDER BY id;
-- Stop and repair these rows if the query returns any result.

ALTER TABLE stock_movements
    ADD CONSTRAINT chk_stock_movements_quantity_positive CHECK (quantity > 0);

CREATE OR REPLACE SQL SECURITY DEFINER
VIEW compro2_finals.inventory_report AS
SELECT
    p.id AS product_id,
    p.name AS product_name,
    c.name AS category_name,
    s.name AS supplier_name,
    p.price AS price,
    p.stock AS stock
FROM compro2_finals.products AS p
JOIN compro2_finals.product_categories AS c
    ON c.id = p.category_id
JOIN compro2_finals.suppliers AS s
    ON s.id = p.supplier_id;

SHOW CREATE VIEW compro2_finals.inventory_report;
