# INFOMAN1 Week 15 - Database Accounts and Least Privilege

## Database identities and application users

The application has an application sign-in layer (reader and manager), but that is separate from MySQL authentication. An HTTP user is not a MySQL account. Spring Boot uses one dedicated runtime database identity for every SQL operation; the application roles decide whether a person may call a controller endpoint.

- **Schema maintainer:** installs `compro2_finals` tables and views and performs migrations. The maintainer may use a local administrator session, but is never included in the application configuration.
- **Runtime identity:** `compro2_app`@`localhost` performs the SQL required by the Spring application.
- **Reporting identity:** `compro2_report`@`localhost` reads only the approved inventory report view.
- **Application users:** reader and manager roles authorize application actions. They do not have direct MySQL accounts or privileges.

## Permission matrix

| Identity | `product_categories` | `suppliers` | `products` | `stock_movements` | `inventory_report` | Schema/account administration |
|---|---|---|---|---|---|---|
| Maintainer | Required maintenance | Required maintenance | Required maintenance | Required maintenance | Create/replace | Authorized setup/migrations |
| `compro2_app`@`localhost` | SELECT, INSERT, UPDATE, DELETE | SELECT | SELECT, INSERT, UPDATE, DELETE | SELECT, INSERT | None | None |
| `compro2_report`@`localhost` | None | None | None | None | SELECT only | None |
| Reader application user | Read through API as authorized | Read through API as authorized | Read through API as authorized | No direct SQL | Read report through API as authorized | No direct SQL |
| Manager application user | CRUD through API as authorized | Read only in current API | CRUD through API as authorized | Restock insert through API | No direct SQL | No direct SQL |

Suppliers are read-only by the current application endpoints, so the runtime account needs only `SELECT` on `suppliers`. Categories support create/update/delete. Restocking updates `products.stock` and inserts `stock_movements`, so `UPDATE` and `INSERT` are required for those objects. No runtime privilege grants schema DDL or account administration.

## Host scope and credential handling

The SQL template uses the explicit MySQL account pair `'compro2_app'@'localhost'` and `'compro2_report'@'localhost'`. A `localhost` account is distinct from an account matched through `%` or a remote host. `USER()` identifies the client session and `CURRENT_USER()` identifies the privilege account MySQL matched. Verify both from fresh client sessions.

The provisioning file contains placeholders only. Copy it outside Git, replace both password tokens with independently generated strong values, and run it against an authorized disposable development server. Never put real passwords in SQL, screenshots, shell arguments, environment-variable examples, or source files.

The Spring configuration uses `DB_USERNAME` and `DB_PASSWORD` and has no root fallback. It uses `spring.jpa.hibernate.ddl-auto=validate`, so schema mismatches stop startup instead of allowing Hibernate to alter or create tables.

## View security

`inventory_report` is created with `SQL SECURITY DEFINER` by the maintainer. The maintainer definer has the base-table privileges needed to join categories, suppliers, and products, while `compro2_report` receives `SELECT` only on the view.

The view exposes product id/name, category, supplier, price, and stock only. It does not grant `SELECT` on `products`, `product_categories`, or `suppliers`. If the view were `SQL SECURITY INVOKER`, the report account would also need the underlying table privileges, reducing isolation. The definer's access should remain trusted and narrowly owned by the maintainer.

## Least-privilege diagnosis

A specific runtime configuration issue is the combined use of a broad database account and `spring.jpa.hibernate.ddl-auto=update`. The former grants unrestricted schema-administration risk; the latter can request schema changes during startup. The corrected setup separates configuration and ownership:

1. The maintainer creates/migrates the schema and view.
2. `compro2_app` starts with only CRUD privileges and `validate`.
3. `compro2_report` has only the view grant.
4. Restricted sessions are tested by `USER()`, `CURRENT_USER()`, `DATABASE()`, `SHOW GRANTS`, and actual SQL probes.

If startup reports a missing table or column, the fix is to correct or migrate the schema as maintainer. It is not to grant `ALTER` to the runtime account.
