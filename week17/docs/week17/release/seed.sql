-- Fictional Seed Data for INFOMAN1/WEBDEV2 Week 17 Release
-- Version: 1.0.0-week17
-- Target Database: compro2_week17
-- Run Order: 2 of 4 (after schema.sql, before views.sql)
-- All data is fabricated. No real personal or business information.
-- Re-running is safe: INSERT IGNORE / WHERE NOT EXISTS protects against duplicates.

USE compro2_week17;

-- Product Categories
INSERT IGNORE INTO product_categories (name) VALUES
    ('Electronics'),
    ('Office Supplies'),
    ('Accessories'),
    ('Storage');

-- Suppliers
INSERT IGNORE INTO suppliers (name) VALUES
    ('Northstar Supply'),
    ('Cebu Tech'),
    ('Metro Distributors'),
    ('Prime Logistics');

-- Products (fictional inventory)
-- Electronics
INSERT INTO products (name, description, price, stock, category_id, supplier_id)
SELECT 'USB-C Dock', 'Eight-port aluminium desktop dock with HDMI, Ethernet, and 100W PD', 2499.00, 12,
       (SELECT id FROM product_categories WHERE name='Electronics'),
       (SELECT id FROM suppliers WHERE name='Northstar Supply')
WHERE NOT EXISTS (SELECT 1 FROM products WHERE name='USB-C Dock');

INSERT INTO products (name, description, price, stock, category_id, supplier_id)
SELECT 'Wireless Mouse', 'Silent ergonomic wireless mouse, 2.4GHz + Bluetooth', 799.00, 25,
       (SELECT id FROM product_categories WHERE name='Electronics'),
       (SELECT id FROM suppliers WHERE name='Cebu Tech')
WHERE NOT EXISTS (SELECT 1 FROM products WHERE name='Wireless Mouse');

INSERT INTO products (name, description, price, stock, category_id, supplier_id)
SELECT 'Mechanical Keyboard', 'Hot-swappable TKL mechanical keyboard, Gateron switches', 3499.00, 8,
       (SELECT id FROM product_categories WHERE name='Electronics'),
       (SELECT id FROM suppliers WHERE name='Northstar Supply')
WHERE NOT EXISTS (SELECT 1 FROM products WHERE name='Mechanical Keyboard');

INSERT INTO products (name, description, price, stock, category_id, supplier_id)
SELECT '27" 4K Monitor', 'IPS 27-inch 4K UHD monitor, USB-C 90W PD', 18999.00, 5,
       (SELECT id FROM product_categories WHERE name='Electronics'),
       (SELECT id FROM suppliers WHERE name='Metro Distributors')
WHERE NOT EXISTS (SELECT 1 FROM products WHERE name='27" 4K Monitor');

-- Office Supplies
INSERT INTO products (name, description, price, stock, category_id, supplier_id)
SELECT 'Desk Lamp', 'Adjustable LED desk lamp with wireless charging base', 1299.00, 15,
       (SELECT id FROM product_categories WHERE name='Office Supplies'),
       (SELECT id FROM suppliers WHERE name='Northstar Supply')
WHERE NOT EXISTS (SELECT 1 FROM products WHERE name='Desk Lamp');

INSERT INTO products (name, description, price, stock, category_id, supplier_id)
SELECT 'Notebook Set', 'Set of three A5 ruled notebooks, 80gsm paper', 249.00, 50,
       (SELECT id FROM product_categories WHERE name='Office Supplies'),
       (SELECT id FROM suppliers WHERE name='Cebu Tech')
WHERE NOT EXISTS (SELECT 1 FROM products WHERE name='Notebook Set');

INSERT INTO products (name, description, price, stock, category_id, supplier_id)
SELECT 'Document Organizer', 'Expanding file organizer with 13 pockets', 399.00, 30,
       (SELECT id FROM product_categories WHERE name='Office Supplies'),
       (SELECT id FROM suppliers WHERE name='Prime Logistics')
WHERE NOT EXISTS (SELECT 1 FROM products WHERE name='Document Organizer');

-- Accessories
INSERT INTO products (name, description, price, stock, category_id, supplier_id)
SELECT 'Laptop Stand', 'Aluminium foldable laptop stand, 6 height levels', 899.00, 18,
       (SELECT id FROM product_categories WHERE name='Accessories'),
       (SELECT id FROM suppliers WHERE name='Cebu Tech')
WHERE NOT EXISTS (SELECT 1 FROM products WHERE name='Laptop Stand');

INSERT INTO products (name, description, price, stock, category_id, supplier_id)
SELECT 'Cable Management Kit', 'Velcro ties, clips, and sleeves for desk cable routing', 199.00, 40,
       (SELECT id FROM product_categories WHERE name='Accessories'),
       (SELECT id FROM suppliers WHERE name='Prime Logistics')
WHERE NOT EXISTS (SELECT 1 FROM products WHERE name='Cable Management Kit');

-- Storage
INSERT INTO products (name, description, price, stock, category_id, supplier_id)
SELECT '2TB Portable SSD', 'USB 3.2 Gen 2x2 portable SSD, 2000MB/s', 5499.00, 10,
       (SELECT id FROM product_categories WHERE name='Storage'),
       (SELECT id FROM suppliers WHERE name='Metro Distributors')
WHERE NOT EXISTS (SELECT 1 FROM products WHERE name='2TB Portable SSD');

INSERT INTO products (name, description, price, stock, category_id, supplier_id)
SELECT '4-Bay NAS Enclosure', 'Tool-less 4-bay SATA HDD/SSD enclosure, USB-C', 6999.00, 3,
       (SELECT id FROM product_categories WHERE name='Storage'),
       (SELECT id FROM suppliers WHERE name='Northstar Supply')
WHERE NOT EXISTS (SELECT 1 FROM products WHERE name='4-Bay NAS Enclosure');

-- Stock Movements (historical receipts for seeded products)
-- USB-C Dock (id resolved via subquery)
INSERT INTO stock_movements (product_id, quantity, created_at)
SELECT id, 12, DATE_SUB(NOW(6), INTERVAL 30 DAY)
FROM products WHERE name='USB-C Dock'
AND NOT EXISTS (SELECT 1 FROM stock_movements sm JOIN products p ON p.id=sm.product_id WHERE p.name='USB-C Dock' AND sm.quantity=12);

INSERT INTO stock_movements (product_id, quantity, created_at)
SELECT id, 5, DATE_SUB(NOW(6), INTERVAL 15 DAY)
FROM products WHERE name='Wireless Mouse'
AND NOT EXISTS (SELECT 1 FROM stock_movements sm JOIN products p ON p.id=sm.product_id WHERE p.name='Wireless Mouse' AND sm.quantity=5);

INSERT INTO stock_movements (product_id, quantity, created_at)
SELECT id, 8, DATE_SUB(NOW(6), INTERVAL 10 DAY)
FROM products WHERE name='Mechanical Keyboard'
AND NOT EXISTS (SELECT 1 FROM stock_movements sm JOIN products p ON p.id=sm.product_id WHERE p.name='Mechanical Keyboard' AND sm.quantity=8);

INSERT INTO stock_movements (product_id, quantity, created_at)
SELECT id, 15, DATE_SUB(NOW(6), INTERVAL 20 DAY)
FROM products WHERE name='Desk Lamp'
AND NOT EXISTS (SELECT 1 FROM stock_movements sm JOIN products p ON p.id=sm.product_id WHERE p.name='Desk Lamp' AND sm.quantity=15);

INSERT INTO stock_movements (product_id, quantity, created_at)
SELECT id, 50, DATE_SUB(NOW(6), INTERVAL 5 DAY)
FROM products WHERE name='Notebook Set'
AND NOT EXISTS (SELECT 1 FROM stock_movements sm JOIN products p ON p.id=sm.product_id WHERE p.name='Notebook Set' AND sm.quantity=50);