-- INFOMAN1 Week 18 evidence — SQL savepoint (partial vs full rollback)
-- Adapted from week14/transactions.sql to the FINAL schema (compro2_finals).
-- Run as maintainer against a disposable database only. Everything happens
-- inside one transaction that ends in a full ROLLBACK, so the database state
-- after this script is byte-identical to the state before it.
-- Story: rename product 1, SAVEPOINT, rename its category, roll back only
-- to the savepoint (product rename stays, category rename is undone),
-- then roll back everything (both original names return).

SELECT id, name FROM products WHERE id = 1;
SELECT id, name FROM product_categories WHERE id = 1;

START TRANSACTION;
UPDATE products SET name = 'USB-C Dock Before Savepoint' WHERE id = 1;
SELECT ROW_COUNT() AS product_rows_changed;

SAVEPOINT after_product_update;

UPDATE product_categories SET name = 'Electronics After Savepoint' WHERE id = 1;
SELECT ROW_COUNT() AS category_rows_changed;

-- Intermediate state in the same transaction: both renames visible.
SELECT id, name FROM products WHERE id = 1;
SELECT id, name FROM product_categories WHERE id = 1;

ROLLBACK TO SAVEPOINT after_product_update;

-- Partial rollback: product rename remains, category rename undone.
SELECT id, name FROM products WHERE id = 1;
SELECT id, name FROM product_categories WHERE id = 1;

ROLLBACK;

-- Full rollback: both original seed values return.
SELECT id, name FROM products WHERE id = 1;
SELECT id, name FROM product_categories WHERE id = 1;
