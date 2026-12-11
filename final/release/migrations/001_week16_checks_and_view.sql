-- INFOMAN1 Week 17 release — migrations/001_week16_checks_and_view.sql
-- Additive migration for a database created BEFORE Week 16 (tables exist but
-- the two CHECK constraints and the inventory_report view may be missing).
-- Fresh installs do NOT need this file: schema.sql + views.sql already
-- contain everything below.
-- Run once, as maintainer, AFTER a verified backup of compro2_finals.
-- Each ALTER fails if its constraint already exists — treat that error as
-- "already migrated", not as a reason to add GRANT OPTION or ALTER to the
-- runtime account.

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
VIEW inventory_report AS
SELECT
    p.id AS product_id,
    p.name AS product_name,
    c.name AS category_name,
    s.name AS supplier_name,
    p.price AS price,
    p.stock AS stock
FROM products AS p
JOIN product_categories AS c
    ON c.id = p.category_id
JOIN suppliers AS s
    ON s.id = p.supplier_id;

SHOW CREATE VIEW inventory_report;
