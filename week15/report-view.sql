-- Run as the authorized schema maintainer after compro2_finals exists.
-- The account running this statement becomes the definer and must have
-- base-table SELECT privileges that may remain outside this view grant.
CREATE OR REPLACE
  SQL SECURITY DEFINER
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
