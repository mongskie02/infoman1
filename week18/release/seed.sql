-- INFOMAN1 Week 17 release — seed.sql
-- Fictional demonstration data only. No real customers, suppliers or prices.
-- Precondition: schema.sql has run and a project database is selected
-- (USE compro2_finals, or the restore target when reseeding a rehearsal DB).
-- Re-running is safe while the seed names remain absent: categories/suppliers
-- use INSERT IGNORE (unique/lookup names) and products are guarded by
-- WHERE NOT EXISTS on name. On a fresh database the generated IDs are
-- categories 1-2, suppliers 1-2, products 1-4 in the order below.
-- Deliberately NOT TRUNCATE/DELETE-based: a re-run must never wipe user data
-- entered after the first install.

INSERT IGNORE INTO product_categories (name) VALUES ('Electronics'), ('Office');
INSERT IGNORE INTO suppliers (name) VALUES ('Northstar Supply'), ('Cebu Tech');

INSERT INTO products (name, description, price, stock, category_id, supplier_id)
SELECT 'USB-C Dock', 'Eight-port aluminium desktop dock', 2499.00, 0,
       (SELECT id FROM product_categories WHERE name='Electronics'),
       (SELECT id FROM suppliers WHERE name='Northstar Supply')
WHERE NOT EXISTS (SELECT 1 FROM products WHERE name='USB-C Dock');

INSERT INTO products (name, description, price, stock, category_id, supplier_id)
SELECT 'Wireless Mouse', 'Silent ergonomic wireless mouse', 799.00, 0,
       (SELECT id FROM product_categories WHERE name='Electronics'),
       (SELECT id FROM suppliers WHERE name='Cebu Tech')
WHERE NOT EXISTS (SELECT 1 FROM products WHERE name='Wireless Mouse');

INSERT INTO products (name, description, price, stock, category_id, supplier_id)
SELECT 'Desk Lamp', 'Adjustable LED desk lamp', 1299.00, 0,
       (SELECT id FROM product_categories WHERE name='Office'),
       (SELECT id FROM suppliers WHERE name='Northstar Supply')
WHERE NOT EXISTS (SELECT 1 FROM products WHERE name='Desk Lamp');

INSERT INTO products (name, description, price, stock, category_id, supplier_id)
SELECT 'Notebook Set', 'Set of three ruled notebooks', 249.00, 0,
       (SELECT id FROM product_categories WHERE name='Office'),
       (SELECT id FROM suppliers WHERE name='Cebu Tech')
WHERE NOT EXISTS (SELECT 1 FROM products WHERE name='Notebook Set');
