# INFOMAN1 Week 17 Setup Guide

## Overview

This guide enables a clean installation of the WEBDEV2 week17 application (`week17-webdev2-1.0.0-week17.jar`) with the matching INFOMAN1 database release. No real credentials are included; all secrets are generated locally.

## Prerequisites

- Java 17 JDK
- Maven 3.9+ (wrapper included)
- MySQL 8.0+ server
- Git
- Browser for UAT

## 1. Clean Checkout

```powershell
git clone https://github.com/mongskie02/compro2.git
cd compro2
git switch week17
cd week17
git status --short
```

Expected artifact after build: `target/week17-webdev2-1.0.0-week17.jar`

## 2. Database Installation (Schema Owner)

Run the release scripts in order using a MySQL account with schema ownership privileges (not the application runtime account).

```powershell
# Connect as schema owner (e.g., root or dedicated DBA account)
mysql -u root -p

# In MySQL shell, execute in order:
SOURCE infoman1/week17/release/schema.sql;
SOURCE infoman1/week17/release/seed.sql;
SOURCE infoman1/week17/release/views.sql;
SOURCE infoman1/week17/release/access_control.sql;
```

**Critical**: Before running `access_control.sql`, edit it to replace all `<LOCAL_*_PASSWORD>` placeholders with generated credentials. Do not commit real passwords.

Verify installation:
```sql
USE compro2_week17;
SHOW TABLES;
SELECT COUNT(*) FROM products;
SELECT * FROM inventory_report LIMIT 3;
SHOW GRANTS FOR 'compro2_app'@'localhost';
```

## 3. Application Configuration

Copy `.env.example` as reference. Set the following as **process environment variables** (not in source control):

| Variable | Required | Description |
|---|---|---|
| `DB_URL` | Yes | `jdbc:mysql://localhost:3306/compro2_week17?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Manila` |
| `DB_USERNAME` | Yes | `compro2_app` |
| `DB_PASSWORD` | Yes | Generated password from `access_control.sql` |
| `APP_CORS_ALLOWED_ORIGIN` | Yes | `http://localhost:8080` (same-origin) |
| `READER_USERNAME` | Yes | Fabricated reader account (e.g., `uat-reader`) |
| `READER_PASSWORD` | Yes | Generated secret for reader |
| `MANAGER_USERNAME` | Yes | Fabricated manager account (e.g., `uat-manager`) |
| `MANAGER_PASSWORD` | Yes | Generated secret for manager |
| `COOKIE_SECURE` | Yes | `false` for local HTTP; `true` for HTTPS |

PowerShell example:
```powershell
$env:DB_URL="jdbc:mysql://localhost:3306/compro2_week17?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Manila"
$env:DB_USERNAME="compro2_app"
$env:DB_PASSWORD="<generated-app-password>"
$env:APP_CORS_ALLOWED_ORIGIN="http://localhost:8080"
$env:READER_USERNAME="uat-reader"
$env:READER_PASSWORD="<generated-reader-secret>"
$env:MANAGER_USERNAME="uat-manager"
$env:MANAGER_PASSWORD="<generated-manager-secret>"
$env:COOKIE_SECURE="false"
```

## 4. Build and Run

```powershell
# Build
.\mvnw.cmd clean verify

# Run packaged JAR
java -jar target\week17-webdev2-1.0.0-week17.jar
```

On POSIX:
```sh
./mvnw clean verify
java -jar target/week17-webdev2-1.0.0-week17.jar
```

Open `http://localhost:8080/index.html`

## 5. Smoke Test

```powershell
# Liveness
Invoke-RestMethod http://localhost:8080/api/health
# Expected: {"status":"UP"}

# Database reachability
Invoke-RestMethod http://localhost:8080/api/health/db
# Expected: {"status":"UP","database":"reachable"}

# Anonymous access denied
Invoke-RestMethod http://localhost:8080/api/me
# Expected: 401

# Login (requires CSRF token from /api/csrf)
$csrf = (Invoke-RestMethod http://localhost:8080/api/csrf).token
$headers = @{ "X-XSRF-TOKEN" = $csrf; "Content-Type" = "application/x-www-form-urlencoded" }
$body = "username=$env:READER_USERNAME&password=$env:READER_PASSWORD"
Invoke-RestMethod -Method Post -Uri http://localhost:8080/login -Headers $headers -Body $body
# Expected: 200 with {authenticated:true, roles:["ROLE_READER"]}
```

## 6. Backup Procedure

**Backup Account**: `compro2_backup@localhost` (created by `access_control.sql`)

```powershell
# Generate backup (interactive password prompt)
mysqldump -u compro2_backup -p --single-transaction --no-tablespaces `
  --routines --triggers --events compro2_week17 > backup.sql

# Verify dump
head -30 backup.sql
# Confirm: no CREATE DATABASE, no USE compro2_week17, no real data
```

**Do not** include `--databases` flag. The dump should contain only table/view definitions and data.

## 7. Safe Restore to New Target

**Goal**: Restore into a **different empty database** without overwriting source.

### Prerequisites

- New empty MySQL instance or same instance with new database name
- Restore account: `compro2_restore@localhost` (created by `access_control.sql` on target)

### Steps

```powershell
# 1. Create target database and restore account (as MySQL admin)
mysql -u root -p -e "
  CREATE DATABASE compro2_week17_restore CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
  CREATE USER 'compro2_restore'@'localhost' IDENTIFIED BY '<generated-restore-password>';
  GRANT CREATE, DROP, ALTER, INDEX, INSERT, SELECT, UPDATE, DELETE, LOCK TABLES
    ON compro2_week17_restore.* TO 'compro2_restore'@'localhost';
  FLUSH PRIVILEGES;
"

# 2. Inspect dump for portability issues
# Check for DEFINER clauses referencing source-specific accounts
grep -i "DEFINER" backup.sql

# 3. Restore into target (interactive password)
mysql -u compro2_restore -p compro2_week17_restore < backup.sql

# 4. Re-provision application grants on TARGET (grants not in dump)
# Edit access_control.sql: replace compro2_week17 with compro2_week17_restore
# Replace password placeholders with target credentials
mysql -u root -p compro2_week17_restore < modified_access_control.sql

# 5. Verify restore
mysql -u compro2_restore -p compro2_week17_restore -e "
  SELECT COUNT(*) FROM product_categories;
  SELECT COUNT(*) FROM products;
  SELECT * FROM inventory_report LIMIT 3;
  SHOW GRANTS FOR 'compro2_app'@'localhost';
"

# 6. Point application at restore target
$env:DB_URL="jdbc:mysql://localhost:3306/compro2_week17_restore?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Manila"
java -jar target\week17-webdev2-1.0.0-week17.jar

# 7. Run smoke test against restore target (repeat step 5)
```

### Critical Safety Rules

- **Never** restore into the source database (`compro2_week17`)
- **Never** use `root` or admin account for application runtime
- **Always** verify row counts and view results post-restore
- **Always** re-apply grants from sanitized template after restore
- **Document** source (`compro2_week17`) and target (`compro2_week17_restore`) names clearly

## 8. Troubleshooting

| Symptom | Cause | Resolution |
|---|---|---|
| App exits on startup | DB URL, credentials, or MySQL unreachable | Verify `DB_URL`, `DB_USERNAME`, `DB_PASSWORD`; test `mysql -u compro2_app -p` |
| Schema validation error | Running DB differs from `schema.sql` | Schema owner reconciles via `migration.sql` or re-install |
| 403 on mutation | Missing CSRF or insufficient role | Include `X-XSRF-TOKEN`; ensure `ROLE_MANAGER` |
| 401 | Expired/invalid session | Re-login |
| Port 8080 in use | Stale process | `Get-Process -Id (Get-NetTCPConnection -LocalPort 8080).OwningProcess | Stop-Process` |
| Restore fails | DEFINER mismatch or missing grants | Re-run `views.sql` as maintainer; re-apply `access_control.sql` on target |