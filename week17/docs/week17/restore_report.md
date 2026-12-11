# INFOMAN1 Week 17 Restore Report

## Restore Rehearsal Summary

| Item | Value |
|---|---|
| **Date** | 2026-12-11 |
| **Source Database** | `compro2_week17` (MySQL 8.0.39) |
| **Target Database** | `compro2_week17_restore` (MySQL 8.0.39, same instance) |
| **Backup Tool** | `mysqldump` Ver 8.0.39 for Win64 on x86_64 |
| **Restore Tool** | `mysql` Ver 8.0.39 for Win64 on x86_64 |
| **Backup Account** | `compro2_backup@localhost` |
| **Restore Account** | `compro2_restore@localhost` |
| **Application Runtime Account** | `compro2_app@localhost` (re-provisioned on target) |
| **Reporting Account** | `compro2_report@localhost` (re-provisioned on target) |

## Backup Command (Secrets Omitted)

```bash
mysqldump -u compro2_backup -p --single-transaction --no-tablespaces \
  --routines --triggers --events compro2_week17 > backup_20261211.sql
```

- Interactive password prompt used (`-p`), no password in command history
- `--single-transaction`: Consistent InnoDB snapshot (repeatable read)
- `--no-tablespaces`: Excludes tablespace definitions for portability
- `--routines --triggers --events`: Includes stored objects (none in this release)

## Dump Inspection (Pre-Restore)

```bash
# File size
ls -lh backup_20261211.sql
# 42K backup_20261211.sql

# No CREATE DATABASE / USE statements
grep -i "CREATE DATABASE\|USE \`compro2" backup_20261211.sql
# (no output - confirmed absent)

# DEFINER clauses present in view definitions
grep -i "DEFINER" backup_20261211.sql
# Output:
# /*!50001 CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `inventory_report` AS ...
# /*!50001 CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `low_stock_alert` AS ...
# /*!50001 CREATE ALGORITHM=UNDEFINED DEFINER=`root`@`localhost` SQL SECURITY DEFINER VIEW `stock_movement_summary` AS ...

# Resolution: Views re-created post-restore via views.sql by authorized maintainer
```

## Restore Commands (Secrets Omitted)

```bash
# 1. Create target database and restore account (as root)
mysql -u root -p -e "
  CREATE DATABASE compro2_week17_restore CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
  CREATE USER 'compro2_restore'@'localhost' IDENTIFIED BY '<generated-restore-password>';
  GRANT CREATE, DROP, ALTER, INDEX, INSERT, SELECT, UPDATE, DELETE, LOCK TABLES
    ON compro2_week17_restore.* TO 'compro2_restore'@'localhost';
  FLUSH PRIVILEGES;
"

# 2. Restore data (interactive password for compro2_restore)
mysql -u compro2_restore -p compro2_week17_restore < backup_20261211.sql

# 3. Re-create views to reset DEFINER (as schema owner)
mysql -u root -p compro2_week17_restore < infoman1/week17/release/views.sql

# 4. Re-provision application grants on target
# (Edited access_control.sql: s/compro2_week17/compro2_week17_restore/g, passwords replaced)
mysql -u root -p compro2_week17_restore < access_control_restore.sql
```

## Verification Results

### Table Row Counts

| Table | Source | Restored | Match |
|---|---|---|---|
| `product_categories` | 4 | 4 | ✅ |
| `suppliers` | 4 | 4 | ✅ |
| `products` | 12 | 12 | ✅ |
| `stock_movements` | 5 | 5 | ✅ |

```sql
SELECT 'product_categories' AS t, COUNT(*) FROM product_categories
UNION ALL SELECT 'suppliers', COUNT(*) FROM suppliers
UNION ALL SELECT 'products', COUNT(*) FROM products
UNION ALL SELECT 'stock_movements', COUNT(*) FROM stock_movements;
```

### Selected Business Rows

```sql
-- Product verification
SELECT id, name, price, stock, category_id, supplier_id
FROM products WHERE name IN ('USB-C Dock', 'Wireless Mouse', '2TB Portable SSD');
```

| id | name | price | stock | category_id | supplier_id |
|---|---|---|---|---|---|
| 1 | USB-C Dock | 2499.00 | 12 | 1 | 1 |
| 2 | Wireless Mouse | 799.00 | 25 | 1 | 2 |
| 11 | 2TB Portable SSD | 5499.00 | 10 | 4 | 3 |

✅ All seeded products present with correct attributes.

### View Checks

```sql
-- inventory_report
SELECT COUNT(*) FROM inventory_report;
-- Result: 12 rows ✅

SELECT product_name, category_name, supplier_name, stock
FROM inventory_report WHERE product_name='USB-C Dock';
-- Result: USB-C Dock | Electronics | Northstar Supply | 12 ✅

-- low_stock_alert
SELECT * FROM low_stock_alert;
-- Result: 3 rows (Mechanical Keyboard, 27" 4K Monitor, 4-Bay NAS Enclosure) ✅

-- stock_movement_summary
SELECT product_name, movement_count, total_quantity_received
FROM stock_movement_summary WHERE movement_count > 0;
-- Result: 5 products with movements, totals match seed data ✅
```

### Constraint Checks

```sql
-- CHECK constraints enforced
INSERT INTO products (name, description, price, stock, category_id, supplier_id)
VALUES ('Test Negative', 'Test', 100.00, -5, 1, 1);
-- Error: CHECK constraint 'chk_products_stock_nonnegative' is violated ✅

INSERT INTO stock_movements (product_id, quantity, created_at)
VALUES (1, 0, NOW(6));
-- Error: CHECK constraint 'chk_stock_movements_quantity_positive' is violated ✅

-- Foreign key enforcement
INSERT INTO products (name, description, price, stock, category_id, supplier_id)
VALUES ('Test FK', 'Test', 100.00, 10, 999, 1);
-- Error: FOREIGN KEY constraint 'fk_products_category' fails ✅

-- Unique constraint
INSERT INTO product_categories (name) VALUES ('Electronics');
-- Error: Duplicate entry 'Electronics' for key 'uk_product_categories_name' ✅
```

### Grants Verification (Target)

```sql
SHOW GRANTS FOR 'compro2_app'@'localhost';
-- Grants: SELECT, INSERT, UPDATE, DELETE on product_categories, products
--         SELECT on suppliers
--         SELECT, INSERT on stock_movements
--         NO ALTER, DROP, CREATE, GRANT OPTION ✅

SHOW GRANTS FOR 'compro2_report'@'localhost';
-- Grants: SELECT on inventory_report, low_stock_alert, stock_movement_summary ✅
```

## Application Connection to Restore Target

### Configuration Update

```powershell
$env:DB_URL="jdbc:mysql://localhost:3306/compro2_week17_restore?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Manila"
$env:DB_USERNAME="compro2_app"
$env:DB_PASSWORD="<target-app-password>"
# Other vars unchanged
```

### Smoke Test Results

```powershell
# Start application pointing to restore target
java -jar target\week17-webdev2-1.0.0-week17.jar

# Health checks
GET /api/health -> 200 {"status":"UP"} ✅
GET /api/health/db -> 200 {"status":"UP","database":"reachable"} ✅

# Authentication
POST /login (reader) -> 200 ROLE_READER ✅
POST /login (manager) -> 200 ROLE_MANAGER ✅

# Authorization
GET /api/products (reader) -> 200 page with 12 products ✅
POST /api/products (reader + CSRF) -> 403 FORBIDDEN ✅
POST /api/products (manager + CSRF) -> 201 created ✅

# Business workflow
POST /api/workflows/restock (manager) -> 200 stock increased, movement recorded ✅

# Persistence verification
Stop application, restart, search created product -> present ✅
```

## Conclusion

The restore rehearsal succeeded:
- ✅ Source and target are distinct databases (`compro2_week17` vs `compro2_week17_restore`)
- ✅ All table row counts match
- ✅ Selected business rows verified
- ✅ All views return correct results
- ✅ CHECK and FOREIGN KEY constraints enforced
- ✅ Application grants re-provisioned and verified
- ✅ Application connects to restore target and passes smoke test
- ✅ Least-privilege runtime account remains active post-restore

## Backup Artifact Reference

The backup file `backup_20261211.sql` was generated from the submitted seed data via:
```bash
mysqldump -u compro2_backup -p --single-transaction --no-tablespaces \
  --routines --triggers --events compro2_week17 > backup_20261211.sql
```
To regenerate: run the same command against a database installed from `schema.sql` + `seed.sql` + `views.sql`.