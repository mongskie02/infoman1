-- INFOMAN1 Week 17 release — access_control.sql (SANITIZED TEMPLATE)
-- DO NOT EXECUTE UNCHANGED AND DO NOT COMMIT REAL PASSWORDS.
-- Procedure: copy this file outside the repository, replace both password
-- placeholders with independently generated local passwords through your
-- usual secure channel, then run the copy as an authorized administrator on
-- a disposable/development MySQL 8 server.
-- CREATE USER IF NOT EXISTS preserves an existing account and password; it
-- does not rotate credentials. Rotate deliberately with ALTER USER if needed.
-- If the project database has a different name (fresh install under another
-- name, or a restore target), replace compro2_finals in your local copy with
-- that name in BOTH the USE line and every GRANT target. Grants are never
-- recreated by importing backup.sql.

USE compro2_finals;

CREATE USER IF NOT EXISTS 'compro2_app'@'localhost'
  IDENTIFIED BY '<LOCAL_APP_PASSWORD>';
CREATE USER IF NOT EXISTS 'compro2_report'@'localhost'
  IDENTIFIED BY '<LOCAL_REPORT_PASSWORD>';

-- Runtime identity used by Spring Boot (DB_USERNAME / DB_PASSWORD).
-- Per-table grants matching the application's actual operations:
--   categories CRUD, suppliers read-only (no supplier write endpoints exist),
--   products CRUD, stock_movements read + insert (restock workflow).
-- No CREATE/ALTER/DROP/GRANT OPTION anywhere: the app runs with
-- spring.jpa.hibernate.ddl-auto=validate and schema changes stay with the
-- maintainer.
GRANT SELECT, INSERT, UPDATE, DELETE
  ON compro2_finals.product_categories
  TO 'compro2_app'@'localhost';
GRANT SELECT
  ON compro2_finals.suppliers
  TO 'compro2_app'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE
  ON compro2_finals.products
  TO 'compro2_app'@'localhost';
GRANT SELECT, INSERT
  ON compro2_finals.stock_movements
  TO 'compro2_app'@'localhost';

-- Reporting identity: approved view only, no base-table access.
GRANT SELECT
  ON compro2_finals.inventory_report
  TO 'compro2_report'@'localhost';

SHOW GRANTS FOR 'compro2_app'@'localhost';
SHOW GRANTS FOR 'compro2_report'@'localhost';

-- OPTIONAL maintainer-provisioned backup/restore identities (commented out).
-- Provision only on servers where rehearsals are authorized; never grant any
-- of this to compro2_app. The backup identity dumps ONE project database.
--   CREATE USER 'compro2_backup'@'localhost' IDENTIFIED BY '<LOCAL_BACKUP_PASSWORD>';
--   GRANT SELECT, SHOW VIEW, LOCK TABLES ON compro2_finals.* TO 'compro2_backup'@'localhost';
-- The restore identity imports into one named EMPTY target database only:
--   CREATE USER 'compro2_restore'@'localhost' IDENTIFIED BY '<LOCAL_RESTORE_PASSWORD>';
--   GRANT CREATE, DROP, INSERT, ALTER, REFERENCES, INDEX, TRIGGER,
--         SHOW VIEW, EVENT, LOCK TABLES, CREATE ROUTINE, ALTER ROUTINE
--     ON compro2_restore_check.* TO 'compro2_restore'@'localhost';
-- (LOCK TABLES is required: the dump text itself issues LOCK TABLES ...
--  UNLOCK TABLES around each table's INSERT block.)
-- (Adjust the target grant list to the objects your dump actually contains;
--  keep it scoped to the single target database, never *.*.)

-- Verification probes (run each in a FRESH session of the named account):
-- As compro2_app:
--   SELECT USER(), CURRENT_USER(), DATABASE();
--   CREATE TABLE compro2_finals.week17_runtime_probe (id BIGINT);
--   -- Expected: ERROR 1142 (CREATE denied).
-- As compro2_report:
--   SELECT * FROM compro2_finals.inventory_report;  -- Expected: seed rows.
--   SELECT * FROM compro2_finals.products;          -- Expected: ERROR 1142.
--   UPDATE compro2_finals.products SET stock = stock WHERE id = 1;
--   -- Expected: ERROR 1142.
