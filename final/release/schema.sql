-- INFOMAN1 Week 17 release — schema.sql
-- Schema v1 for webdev2-finals 1.0.0-finals. MySQL 8, InnoDB.
-- Source of truth in the application: finals/src/main/resources/schema-v1.sql
-- (this file is the same table definitions, split out for the release bundle;
--  the view moved to views.sql and the seed rows moved to seed.sql).
-- Run once, as an authorized schema maintainer, on a fresh install.
-- CREATE TABLE IF NOT EXISTS makes a re-run harmless but also means this file
-- will NOT retrofit constraints onto pre-existing tables — use
-- migrations/001_week16_checks_and_view.sql for those.

CREATE DATABASE IF NOT EXISTS compro2_finals
    CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;

USE compro2_finals;

CREATE TABLE IF NOT EXISTS product_categories (
    id BIGINT NOT NULL AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    PRIMARY KEY (id),
    UNIQUE KEY uk_product_categories_name (name)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS suppliers (
    id BIGINT NOT NULL AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    PRIMARY KEY (id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS products (
    id BIGINT NOT NULL AUTO_INCREMENT,
    name VARCHAR(255) NOT NULL,
    description VARCHAR(1000),
    price DECIMAL(12,2) NOT NULL,
    stock INT NOT NULL,
    category_id BIGINT NOT NULL,
    supplier_id BIGINT NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT chk_products_stock_nonnegative CHECK (stock >= 0),
    CONSTRAINT fk_products_category
        FOREIGN KEY (category_id) REFERENCES product_categories(id),
    CONSTRAINT fk_products_supplier
        FOREIGN KEY (supplier_id) REFERENCES suppliers(id)
) ENGINE=InnoDB;

CREATE TABLE IF NOT EXISTS stock_movements (
    id BIGINT NOT NULL AUTO_INCREMENT,
    product_id BIGINT NOT NULL,
    quantity INT NOT NULL,
    created_at DATETIME(6) NOT NULL,
    PRIMARY KEY (id),
    CONSTRAINT chk_stock_movements_quantity_positive CHECK (quantity > 0),
    CONSTRAINT fk_stock_movements_product
        FOREIGN KEY (product_id) REFERENCES products(id)
) ENGINE=InnoDB;
