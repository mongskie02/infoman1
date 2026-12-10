-- INFOMAN1 Week 16 - MySQL verification
-- Run only against the disposable database compro2_finals.
-- Use an authorized schema maintainer for DDL and account setup.

CREATE DATABASE IF NOT EXISTS compro2_finals
    CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE compro2_finals;

-- FRESH-SETUP PREREQUISITES
-- 1. Run finals/src/main/resources/schema-v1.sql as schema maintainer.
-- 2. Re-run the report view and account script only after schema setup.

START TRANSACTION;
SELECT COUNT(*) AS seed_product_count FROM products;
SELECT COUNT(*) AS seed_category_count FROM product_categories;
SELECT COUNT(*) AS seed_supplier_count FROM suppliers;
COMMIT;

-- Report expected seed: 4 product rows.
-- USB-C Dock and Notebook Set expose different categories/supplier combinations.
SELECT p.id, p.name, c.name AS category_name, s.name AS supplier_name,
       p.price, p.stock
FROM products p
JOIN product_categories c ON c.id = p.category_id
JOIN suppliers s ON s.id = p.supplier_id
ORDER BY p.id;

SELECT COUNT(*) AS filtered_usb_count
FROM compro2_finals.inventory_report
WHERE product_name LIKE '%USB%';

SELECT COUNT(*) AS empty_search_count
FROM compro2_finals.inventory_report
WHERE product_name LIKE '%No-Such-Product%';

SELECT COUNT(*) AS distinct_products,
       COUNT(*) AS joined_rows
FROM compro2_finals.inventory_report;

-- Constraint probes. Deliberate errors are expected.
-- Negative stock must fail CHECK.
START TRANSACTION;
SELECT 'BEFORE negative stock probe' AS phase, id, stock
FROM products WHERE id = 1 FOR UPDATE;
UPDATE products SET stock = -1 WHERE id = 1;
ROLLBACK;
SELECT 'AFTER negative stock probe' AS phase, id, stock
FROM products WHERE id = 1;

-- Zero movement quantity must fail CHECK.
START TRANSACTION;
INSERT INTO stock_movements (product_id, quantity, created_at)
VALUES (1, 0, NOW(6));
ROLLBACK;
SELECT COUNT(*) AS movement_count_after_zero_quantity_probe
FROM stock_movements;

-- Invalid FK must fail.
START TRANSACTION;
INSERT INTO products (name, price, stock, category_id, supplier_id)
VALUES ('Invalid FK probe', 1.00, 0, 999999, 999999);
ROLLBACK;

-- Duplicate category must fail UNIQUE.
START TRANSACTION;
INSERT INTO product_categories (name) VALUES ('Electronics');
ROLLBACK;

-- Successful atomic restock.
START TRANSACTION;
SELECT id, stock FROM products WHERE id = 1 FOR UPDATE;
SET @stock_before = (SELECT stock FROM products WHERE id = 1);
SET @movement_before = (SELECT COUNT(*) FROM stock_movements WHERE product_id = 1);

UPDATE products SET stock = stock + 5 WHERE id = 1;
INSERT INTO stock_movements (product_id, quantity, created_at)
VALUES (1, 5, NOW(6));
COMMIT;

SELECT id, stock,
       (stock - @stock_before) AS stock_delta
FROM products WHERE id = 1;
SELECT (COUNT(*) - @movement_before) AS movement_delta
FROM stock_movements WHERE product_id = 1;

-- Controlled failure after the first write.
-- Before values must be recorded immediately before this block.
SET @stock_before_failure = (SELECT stock FROM products WHERE id = 1);
SET @movement_before_failure = (SELECT COUNT(*) FROM stock_movements WHERE product_id = 1);

START TRANSACTION;
UPDATE products SET stock = stock + 7 WHERE id = 1;
INSERT INTO stock_movements (product_id, quantity, created_at)
VALUES (1, 0, NOW(6)); -- Deliberate CHECK violation.
COMMIT;

-- These post-rollback checks are executed after the RDBMS rejects the insert.
-- In the mysql client, ROLLBACK explicitly if the connection is still open.
ROLLBACK;
SELECT id, stock,
       (stock = @stock_before_failure) AS stock_unchanged
FROM products WHERE id = 1;
SELECT (COUNT(*) = @movement_before_failure) AS movement_count_unchanged
FROM stock_movements WHERE product_id = 1;

-- Least-privilege probes. Run from separate fresh sessions.
-- As compro2_app:
-- CREATE TABLE compro2_finals.week16_runtime_probe (id BIGINT);
-- Expected ERROR 1142.
-- As compro2_report:
-- SELECT * FROM compro2_finals.inventory_report; -- Expected 4 seed rows.
-- SELECT * FROM compro2_finals.products; -- Expected ERROR 1142.
-- UPDATE compro2_finals.products SET stock = stock WHERE id = 1;
-- Expected ERROR 1142.

-- EXPLAIN evidence
EXPLAIN
SELECT p.id, p.name, c.name AS category_name, s.name AS supplier_name,
       p.price, p.stock
FROM products p
JOIN product_categories c ON c.id = p.category_id
JOIN suppliers s ON s.id = p.supplier_id
WHERE p.name LIKE 'USB%';

-- Optional additive migration for an existing database.
-- Run only as maintainer and only after backing up:
-- ALTER TABLE products ADD CONSTRAINT chk_products_stock_nonnegative CHECK (stock >= 0);
-- ALTER TABLE stock_movements ADD CONSTRAINT chk_stock_movements_quantity_positive CHECK (quantity > 0);
