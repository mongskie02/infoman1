# INFOMAN1 Week 17 Release Lecture

## Release Architecture and Data Flow

This release aligns the INFOMAN1 database deliverable with the WEBDEV2 week17 application release (`week17-webdev2-1.0.0-week17.jar`). The application is a Spring Boot 3.5.6 inventory system with a same-origin deployment serving both the vanilla JavaScript frontend and REST API on port 8080.

### Data Flow Summary

1. **Schema Owner** (DBA/maintainer) provisions the MySQL 8 database `compro2_week17` using `schema.sql` and installs `seed.sql`, `views.sql`, and `access_control.sql` in the documented execution order.
2. **Application Runtime** connects via a restricted DML-only account (`compro2_app@localhost`) with only `SELECT, INSERT, UPDATE, DELETE` on domain tables and `SELECT` on the reporting view. No DDL privileges are granted.
3. **Frontend Users** authenticate via Spring Security session cookies (HttpOnly, SameSite=Lax). Two roles exist: `READER` (read-only) and `MANAGER` (full CRUD + restock workflow).
4. **Reporting Access** uses a separate least-privilege account (`compro2_report@localhost`) with `SELECT` only on `inventory_report` view.

### Ownership Boundary

| Layer | Owner | Artifacts |
|-------|-------|-----------|
| Database Schema | Schema Owner (DBA) | `schema.sql`, `migration.sql` |
| Seed Data | Schema Owner | `seed.sql` |
| Views | Schema Owner | `views.sql` |
| Grants/Accounts | Schema Owner | `access_control.sql` |
| Application Code | Development Team | Spring Boot JAR, `application.properties` |
| Runtime Config | Deployer | Environment variables (`.env.example` template) |

The application enforces `spring.jpa.hibernate.ddl-auto=validate` so schema mismatches cause startup failure rather than silent mutation.

## Backup Consistency and Restore Strategy

### Backup Approach

- **Tool**: `mysqldump` with `--single-transaction` for InnoDB consistent snapshot
- **Scope**: Project database only (`compro2_week17`), excluding MySQL system databases
- **Identity**: Dedicated backup account (`compro2_backup@localhost`) with `SELECT`, `LOCK TABLES`, `SHOW VIEW`, `TRIGGER`, `EVENT` on `compro2_week17.*`
- **No Password in Command**: Interactive prompt (`-p`) prevents credential leakage

```bash
mysqldump -u compro2_backup -p --single-transaction --no-tablespaces \
  --routines --triggers --events compro2_week17 > backup.sql
```

### Restore Rehearsal Protocol

1. **Source**: `compro2_week17` (production-like dataset with synthetic data)
2. **Target**: Fresh empty database `compro2_week17_restore` on same or different MySQL instance
3. **Restore Identity**: Dedicated restore account (`compro2_restore@localhost`) with `CREATE`, `DROP`, `ALTER`, `INDEX`, `INSERT`, `SELECT`, `UPDATE`, `DELETE`, `LOCK TABLES` on `compro2_week17_restore.*`
4. **Steps**:
   - Create target database and restore account
   - Inspect dump for `CREATE DATABASE`/`USE` statements and DEFINER clauses
   - Import into target: `mysql -u compro2_restore -p compro2_week17_restore < backup.sql`
   - Re-provision application grants from `access_control.sql` (grants not in dump)
   - Point separate application instance at restore target and run smoke test

### Consistency Guarantees and Limits

- `--single-transaction` provides repeatable-read consistency for InnoDB tables during dump
- Concurrent DDL during dump can violate assumptions; schema changes are frozen during rehearsal
- View DEFINER clauses may reference source-specific accounts; resolved by re-creating views via `views.sql` post-restore using authorized maintainer account
- Grants are not restored by ordinary dump; must be reapplied from sanitized template

## Schema/Account Portability Decisions

### Identifiers and Naming

- Database name: `compro2_week17` (matches WEBDEV2 release)
- Table names: `product_categories`, `suppliers`, `products`, `stock_movements`
- View name: `inventory_report`
- Application account: `compro2_app@localhost`
- Reporting account: `compro2_report@localhost`

No auto-generated or ORM-derived names diverge from submitted SQL. The JPA entities map explicitly to these names via `@Table` and `@JoinColumn` annotations.

### DEFINER and SQL SECURITY

- View uses `SQL SECURITY DEFINER` in submitted SQL for definer-context execution
- During restore, the view is re-created by the schema owner (authorized maintainer) so DEFINER becomes the restore-session account
- Application runtime never uses `DEFINER` or `root`; all queries execute under `compro2_app` credentials

### Secrets Management

- Zero secrets in repository. `.env.example` contains only placeholders
- Passwords supplied via process environment variables at runtime
- Backup/restore accounts created locally by maintainer with generated credentials
- No `root` or admin credentials embedded in any artifact

## UAT Finding Analysis

### Finding: Restore Target Application Connectivity

During the restore rehearsal, the application initially failed to connect to the restored database `compro2_week17_restore` because the `DB_URL` environment variable still pointed to `compro2_week17`. The connection succeeded only after updating `DB_URL` to reference the restore target and verifying the `compro2_app` grants were re-applied on the target database.

**Root Cause**: The restore process recreates tables and data but not MySQL user grants. The `access_control.sql` template must be executed against the restore target after import.

**Fix Applied**: Updated setup documentation to include explicit grant re-provisioning step in restore workflow. Added verification query `SHOW GRANTS FOR 'compro2_app'@'localhost';` against the restore target.

**Remaining Risk**: If the restore target is on a different host, the `'@'localhost'` host specifier in grants must be adjusted. Documented in `setup.md` as a portability consideration.