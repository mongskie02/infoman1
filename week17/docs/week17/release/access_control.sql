-- Sanitized Access Control Template for INFOMAN1/WEBDEV2 Week 17 Release
-- Version: 1.0.0-week17
-- Target Database: compro2_week17
-- Run Order: 4 of 4 (after views.sql)
-- SANITIZED TEMPLATE ONLY. Replace credential placeholders outside the repository
-- or execute after supplying local secrets through an approved secret mechanism.
-- Do not commit real passwords. Provision accounts locally with generated credentials.

USE compro2_week17;

-- Application Runtime Account (DML only, no DDL)
-- Password must be generated locally and supplied via environment variable DB_PASSWORD
CREATE USER IF NOT EXISTS 'compro2_app'@'localhost'
    IDENTIFIED BY '<LOCAL_APP_PASSWORD>';

-- Read-Only Reporting Account (view access only)
-- Password must be generated locally and supplied via separate mechanism
CREATE USER IF NOT EXISTS 'compro2_report'@'localhost'
    IDENTIFIED BY '<LOCAL_REPORT_PASSWORD>';

-- Backup Account (for mysqldump --single-transaction)
-- Password must be generated locally
CREATE USER IF NOT EXISTS 'compro2_backup'@'localhost'
    IDENTIFIED BY '<LOCAL_BACKUP_PASSWORD>';

-- Restore Account (for restore rehearsal target)
-- Password must be generated locally
CREATE USER IF NOT EXISTS 'compro2_restore'@'localhost'
    IDENTIFIED BY '<LOCAL_RESTORE_PASSWORD>';

-- Application Grants: least privilege for runtime operations
GRANT SELECT, INSERT, UPDATE, DELETE
    ON compro2_week17.product_categories TO 'compro2_app'@'localhost';
GRANT SELECT
    ON compro2_week17.suppliers TO 'compro2_app'@'localhost';
GRANT SELECT, INSERT, UPDATE, DELETE
    ON compro2_week17.products TO 'compro2_app'@'localhost';
GRANT SELECT, INSERT
    ON compro2_week17.stock_movements TO 'compro2_app'@'localhost';

-- Reporting Grants: read-only access to reporting views
GRANT SELECT
    ON compro2_week17.inventory_report TO 'compro2_report'@'localhost';
GRANT SELECT
    ON compro2_week17.low_stock_alert TO 'compro2_report'@'localhost';
GRANT SELECT
    ON compro2_week17.stock_movement_summary TO 'compro2_report'@'localhost';

-- Backup Grants: minimal privileges for consistent dump
GRANT SELECT, LOCK TABLES, SHOW VIEW, TRIGGER, EVENT
    ON compro2_week17.* TO 'compro2_backup'@'localhost';

-- Restore Grants: privileges needed to recreate schema and load data
-- Applied on the TARGET database (e.g., compro2_week17_restore)
GRANT CREATE, DROP, ALTER, INDEX, INSERT, SELECT, UPDATE, DELETE, LOCK TABLES
    ON compro2_week17_restore.* TO 'compro2_restore'@'localhost';

-- Explicitly revoke administrative privileges from runtime accounts
REVOKE ALL PRIVILEGES, GRANT OPTION FROM 'compro2_app'@'localhost';
REVOKE ALL PRIVILEGES, GRANT OPTION FROM 'compro2_report'@'localhost';
REVOKE ALL PRIVILEGES, GRANT OPTION FROM 'compro2_backup'@'localhost';
REVOKE ALL PRIVILEGES, GRANT OPTION FROM 'compro2_restore'@'localhost';

FLUSH PRIVILEGES;

-- Verification queries (run after provisioning)
-- SHOW GRANTS FOR 'compro2_app'@'localhost';
-- SHOW GRANTS FOR 'compro2_report'@'localhost';
-- SHOW GRANTS FOR 'compro2_backup'@'localhost';
-- SHOW GRANTS FOR 'compro2_restore'@'localhost';