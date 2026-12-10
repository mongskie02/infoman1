-- SANITIZED TEMPLATE ONLY. Do not execute unchanged.
-- Copy this file outside the repository, replace both password tokens locally,
-- then execute as an authorized administrator on a disposable MySQL server.

USE compro2_finals;

-- IF NOT EXISTS preserves an existing account and password. It does not rotate
-- credentials. Existing credentials must be managed separately and deliberately.
CREATE USER IF NOT EXISTS 'compro2_app'@'localhost'
  IDENTIFIED BY '<LOCAL_APP_PASSWORD>';
CREATE USER IF NOT EXISTS 'compro2_report'@'localhost'
  IDENTIFIED BY '<LOCAL_REPORT_PASSWORD>';

-- Runtime privileges match the Spring application's current data operations.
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

-- Reporting is restricted to the approved view.
GRANT SELECT
  ON compro2_finals.inventory_report
  TO 'compro2_report'@'localhost';

SHOW GRANTS FOR 'compro2_app'@'localhost';
SHOW GRANTS FOR 'compro2_report'@'localhost';
SHOW CREATE VIEW compro2_finals.inventory_report;

-- Revoke/restore demonstration. Run these only as an authorized maintainer.
-- REVOKE SELECT ON compro2_finals.inventory_report
--   FROM 'compro2_report'@'localhost';
-- GRANT SELECT ON compro2_finals.inventory_report
--   TO 'compro2_report'@'localhost';

-- Restricted-session probes (run only after opening the named fresh session):
-- As compro2_app:
-- CREATE TABLE compro2_finals.week15_runtime_probe (id BIGINT);
-- Expected: ERROR 1142 (CREATE denied).
--
-- As compro2_report:
-- SELECT * FROM compro2_finals.inventory_report;
-- Expected: allowed.
-- SELECT * FROM compro2_finals.products;
-- Expected: ERROR 1142 (base-table SELECT denied).
-- UPDATE compro2_finals.products SET stock = stock WHERE id = 1;
-- Expected: ERROR 1142 (base-table UPDATE denied).
