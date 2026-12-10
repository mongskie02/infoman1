# INFOMAN1 Week 15 checkpoint

## Continuity

- Application repository: `mongskie02/compro2`
- Application root: `C:\Users\Maureen Angelo\finals`
- Database: `compro2_finals`
- Schema: `src/main/resources/schema-v1.sql`
- Runtime configuration: `src/main/resources/application.properties`
- Prior application branch: the finals/MySQL Spring Boot implementation
- Schema/view dependencies: run `schema-v1.sql`, then `report-view.sql`, then a locally substituted copy of `access_control.sql`

## Runtime configuration and ownership

The application expects these environment variables:

- `DB_URL`
- `DB_USERNAME`
- `DB_PASSWORD`
- `APP_CORS_ALLOWED_ORIGIN`
- `READER_USERNAME` and `READER_PASSWORD`
- `MANAGER_USERNAME` and `MANAGER_PASSWORD`

`DB_USERNAME` and `DB_PASSWORD` are mandatory in `application.properties`; they have no root default. `spring.jpa.hibernate.ddl-auto=validate` prevents auto-DDL at runtime. The maintainer owns `CREATE`, `ALTER`, `DROP`, view creation, migrations, account creation, grants, and revokes.

## Verification procedure

Open a separate fresh MySQL client session for every identity and run:

```sql
SELECT USER(), CURRENT_USER(), DATABASE();
SHOW GRANTS;
```

Record the server version, database, account session, command, expected outcome, actual outcome, and redacted error. Do not include real passwords or connection strings containing credentials.

## Evidence table

| Operation | Identity/input | Expected | Actual | Evidence |
|---|---|---|---|---|
| Runtime identity and grants | `compro2_app` fresh session | `CURRENT_USER()` matches `compro2_app`@`localhost`; no DDL or account grants | Pending live capture | `evidence/runtime-account.txt` |
| Runtime application CRUD | `compro2_app`; create/read/update/delete product/category/restock | Allowed and persisted | Pending live capture | `evidence/runtime-crud.txt` |
| Runtime DDL denial | `compro2_app`; `CREATE TABLE` probe | Denied, normally ERROR 1142 | Pending live capture | `evidence/runtime-ddl-denial.txt` |
| Report identity and grants | `compro2_report` fresh session | `CURRENT_USER()` matches `compro2_report`@`localhost`; view SELECT only | Pending live capture | `evidence/report-account.txt` |
| Approved report read | `compro2_report`; `SELECT * FROM inventory_report` | Allowed | Pending live capture | `evidence/report-view-read.txt` |
| Report base-table read/write | `compro2_report`; SELECT or UPDATE `products` | Denied, normally ERROR 1142 | Pending live capture | `evidence/report-denials.txt` |
| Revoke | Maintainer revokes view SELECT; fresh report session reads view | Previously allowed read denied | Pending live capture | `evidence/report-revoke.txt` |
| Restore | Maintainer restores view SELECT; fresh report session reads view | Read allowed again | Pending live capture | `evidence/report-restored.txt` |

The “Pending live capture” entries are intentionally not represented as observed evidence. Run the commands on an authorized local MySQL 8 server and replace each placeholder with redacted actual output.
