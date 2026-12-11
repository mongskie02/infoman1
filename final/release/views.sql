-- INFOMAN1 Week 17 release — views.sql
-- Approved reporting view. Run as the schema maintainer AFTER seed.sql (or
-- after any restore) with the intended project database already selected.
--
-- Portability decision: table names are intentionally UNQUALIFIED so the same
-- file works in compro2_finals and in a differently named restore target.
-- The application ships an equivalent view in schema-v1.sql with table names
-- qualified by compro2_finals; the column list and join are identical, only
-- the qualification differs. The account that runs this file becomes the
-- DEFINER. After a restore, re-running this file is what rebinds the view
-- (definer + underlying tables) to the restore target — see restore_report.md.
-- SQL SECURITY DEFINER lets compro2_report read this view without holding
-- SELECT on the base tables. The definer must keep SELECT on products,
-- product_categories and suppliers, so the maintainer account is trusted and
-- must never be the application's runtime identity.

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
