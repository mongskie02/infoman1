-- Week 14 disposable transaction lab
-- Prerequisite: use only this disposable database and a MySQL account with DDL/DML rights.
-- MySQL 8 InnoDB expected.

CREATE DATABASE IF NOT EXISTS week14_lab
  CHARACTER SET utf8mb4 COLLATE utf8mb4_0900_ai_ci;
USE week14_lab;

DROP TABLE IF EXISTS stock_movements;
DROP TABLE IF EXISTS products;
DROP TABLE IF EXISTS product_categories;

CREATE TABLE product_categories (
  id BIGINT NOT NULL AUTO_INCREMENT,
  name VARCHAR(100) NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT uq_category_name UNIQUE (name)
) ENGINE=InnoDB;

CREATE TABLE products (
  id BIGINT NOT NULL AUTO_INCREMENT,
  name VARCHAR(150) NOT NULL,
  stock INT NOT NULL DEFAULT 0,
  category_id BIGINT NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT chk_product_stock_nonnegative CHECK (stock >= 0),
  CONSTRAINT fk_product_category FOREIGN KEY (category_id)
    REFERENCES product_categories(id)
) ENGINE=InnoDB;

CREATE TABLE stock_movements (
  id BIGINT NOT NULL AUTO_INCREMENT,
  product_id BIGINT NOT NULL,
  quantity INT NOT NULL,
  PRIMARY KEY (id),
  CONSTRAINT chk_movement_quantity_positive CHECK (quantity > 0),
  CONSTRAINT fk_movement_product FOREIGN KEY (product_id)
    REFERENCES products(id)
) ENGINE=InnoDB;

INSERT INTO product_categories (id, name) VALUES (1, 'Electronics');
INSERT INTO products (id, name, stock, category_id)
VALUES (1, 'USB-C Dock', 10, 1);

-- SUCCESS SCENARIO
-- Before: product 1 stock=10, movement count=0.
SELECT id, name, stock FROM products WHERE id = 1;
SELECT COUNT(*) AS movement_count_before FROM stock_movements WHERE product_id = 1;

START TRANSACTION;
SELECT id, stock FROM products WHERE id = 1 FOR UPDATE;

UPDATE products
SET stock = stock + 5
WHERE id = 1;
SELECT ROW_COUNT() AS stock_rows_changed;

INSERT INTO stock_movements (product_id, quantity)
VALUES (1, 5);
SELECT ROW_COUNT() AS movement_rows_changed;

COMMIT;

-- Expected after commit: stock=15 and one movement for quantity=5.
SELECT id, name, stock FROM products WHERE id = 1;
SELECT id, product_id, quantity FROM stock_movements WHERE product_id = 1;

-- CONTROLLED FULL-ROLLBACK SCENARIO
-- Before: stock=15, movement count=1.
SELECT id, stock FROM products WHERE id = 1;
SELECT COUNT(*) AS movement_count_before_failure
FROM stock_movements WHERE product_id = 1;

DROP PROCEDURE IF EXISTS week14_controlled_failure;
DELIMITER //
CREATE PROCEDURE week14_controlled_failure()
BEGIN
  DECLARE failure_detected BOOLEAN DEFAULT FALSE;

  START TRANSACTION;
  UPDATE products SET stock = stock + 7 WHERE id = 1;
  SELECT ROW_COUNT() AS first_write_rows;

  BEGIN
    DECLARE CONTINUE HANDLER FOR 3819 SET failure_detected = TRUE;
    -- Deliberate CHECK-constraint violation after the stock update.
    INSERT INTO stock_movements (product_id, quantity)
    VALUES (1, 0);
  END;

  IF failure_detected THEN
    ROLLBACK;
    SELECT 'EXPECTED: post-write CHECK failure; full rollback' AS failure_result;
  ELSE
    ROLLBACK;
    SELECT 'UNEXPECTED: invalid quantity was accepted' AS failure_result;
  END IF;
END//
DELIMITER ;

CALL week14_controlled_failure();
DROP PROCEDURE week14_controlled_failure;

-- Expected after rollback: stock=15 and movement count remains 1.
SELECT id, stock FROM products WHERE id = 1;
SELECT COUNT(*) AS movement_count_after_failure
FROM stock_movements WHERE product_id = 1;

-- SAVEPOINT SCENARIO
-- Before: product name='USB-C Dock', category name='Electronics'.
SELECT id, name FROM products WHERE id = 1;
SELECT id, name FROM product_categories WHERE id = 1;

START TRANSACTION;
UPDATE products SET name = 'USB-C Dock Before Savepoint' WHERE id = 1;
SELECT ROW_COUNT() AS product_rows_changed;

SAVEPOINT after_product_update;

UPDATE product_categories SET name = 'Electronics After Savepoint' WHERE id = 1;
SELECT ROW_COUNT() AS category_rows_changed;

-- Intermediate state in the same transaction:
SELECT id, name FROM products WHERE id = 1;
SELECT id, name FROM product_categories WHERE id = 1;

ROLLBACK TO SAVEPOINT after_product_update;

-- Partial rollback state: product update remains, category update is undone.
SELECT id, name FROM products WHERE id = 1;
SELECT id, name FROM product_categories WHERE id = 1;

ROLLBACK;

-- Final full rollback state: both original seed values return.
SELECT id, name FROM products WHERE id = 1;
SELECT id, name FROM product_categories WHERE id = 1;

