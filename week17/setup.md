# INFOMAN1 Week 17 — setup, operation, backup and restore guide

Maintainer guide first, then user guide. No real passwords appear here:
create every password locally and keep it out of Git, screenshots and shell
arguments (use an interactive prompt or a secret manager).

## Release identity

- App: `https://github.com/mongskie02/webdev2`, branch `finals`, app root =
  repo root; build artifact `target/webdev2-finals-1.0.0-finals.jar`.
- Database release: `week17/release/` in `mongskie02/infoman1` (this folder).
  Schema v1 equals the app's `src/main/resources/schema-v1.sql` objects.
- Prereqs: JDK 17+, MySQL 8, Git, a browser. Windows note: MySQL client/server
  binaries may exist without being on `PATH`
  (e.g. `C:\Program Files\MySQL\MySQL Server 26.7\bin`); use full paths or add
  that folder to `PATH`. Server port here is whatever your `my.ini` says
  (3306 default; this workstation's pre-existing instance uses 3307).

## Maintainer: clean install (new empty database)

Run as an authorized schema maintainer, in this exact order
(`release/00-EXECUTION-ORDER.md`):

1. `schema.sql` — creates `compro2_finals` + 4 tables (keys, FKs, CHECKs).
2. `seed.sql` — fictional rows: 2 categories, 2 suppliers, 4 products, stock 0.
3. `views.sql` — `inventory_report` (you become its DEFINER).
4. `access_control.sql` — **copy it outside the repo first**, replace
   `<LOCAL_APP_PASSWORD>` / `<LOCAL_REPORT_PASSWORD>` locally, then run the
   copy. It creates `compro2_app`/`compro2_report` (`@'localhost'`) with
   per-table grants only. If your database has another name, replace
   `compro2_finals` in your local copy everywhere.
5. Verify in fresh sessions: `SELECT USER(), CURRENT_USER(), DATABASE();`
   `SHOW GRANTS;` then the probes commented at the bottom of
   `access_control.sql` (app CREATE → 1142; report view OK, base tables → 1142).

Existing pre-Week-16 database instead? Back up, then run
`release/migrations/001_week16_checks_and_view.sql` once. `schema.sql` will
not retrofit constraints onto existing tables.

## Maintainer: configure and run

Environment variables (names only; Spring Boot does not read `.env.example`):

| Variable | Required | Purpose |
|---|---|---|
| `DB_URL` | MySQL mode | JDBC URL incl. your MySQL port, e.g. `jdbc:mysql://localhost:3306/compro2_finals?useSSL=false&allowPublicKeyRetrieval=true&serverTimezone=Asia/Manila` |
| `DB_USERNAME` / `DB_PASSWORD` | MySQL mode | `compro2_app` credentials (no root fallback) |
| `READER_USERNAME`/`READER_PASSWORD`, `MANAGER_USERNAME`/`MANAGER_PASSWORD` | Yes | In-app accounts; create locally with strong values |
| `APP_CORS_ALLOWED_ORIGIN` | Yes | Exact origin, e.g. `http://localhost:8080` |
| `COOKIE_SECURE` | Deployment | `false` local HTTP, `true` behind HTTPS |

```powershell
git clone --branch finals https://github.com/mongskie02/webdev2.git
Set-Location webdev2
.\mvnw.cmd clean verify          # 19 tests, H2 profile; BUILD SUCCESS expected
# set the variables above in your shell/secret manager, then:
java -jar target\webdev2-finals-1.0.0-finals.jar
```

Smoke test: open `http://localhost:8080`, sign in as manager, confirm the
4 seed products load; `GET /api/health/db` returns `UP/reachable`.
The `h2` profile (`--spring.profiles.active=h2`) is a local rehearsal only —
it uses published demo accounts and `ddl-auto=update`; never deploy it.
MySQL mode uses `ddl-auto=validate`: a schema error at startup means fix the
schema as maintainer, never grant ALTER to `compro2_app`.

## Maintainer: backup (freeze schema changes first)

Provision a backup identity scoped to this one database (optional commented
section in `access_control.sql`); never use `compro2_app` for dumps.

```powershell
mysqldump -h localhost -P <port> -u <backup-user> -p --single-transaction `
  --no-tablespaces --set-gtid-purged=OFF --result-file=backup.sql compro2_finals
```

`-p` prompts interactively — do not put the password in the command. Then
inspect `backup.sql`: it must have no `CREATE DATABASE`/`USE` of another
database and no user/grant statements. `week17/backup.sql` is a sanitized
example generated exactly this way from the submitted seed (+1 restock).

Regenerate-from-seed equivalent: install `schema.sql`+`seed.sql`+`views.sql`,
then `UPDATE products SET stock=stock+5 WHERE id=1; INSERT INTO
stock_movements(product_id,quantity,created_at) VALUES(1,5,NOW(6));` in one
transaction (timestamp will differ), then dump as above.

## Maintainer: restore into a NEW EMPTY target (safe rehearsal)

Never import into `compro2_finals` or any working database. `restore_report.md`
is the worked example (`compro2_restore_check`).

1. Maintainer creates the empty target, e.g.
   `CREATE DATABASE compro2_restore_check CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;`
2. Import with the target selected:
   `mysql -h localhost -P <port> -u <restore-user> -p compro2_restore_check < backup.sql`
3. Re-run `release/views.sql` against the target (rebinds DEFINER + tables).
4. Re-provision grants for the target name from a local copy of
   `access_control.sql` (`compro2_finals` → target name). Grants are *not*
   in the dump.
5. Verify: counts per table, product 1 row, `inventory_report` rows,
   constraint probes, and a target-only change visible in the target view
   but not the source (see `restore_report.md`).
6. Point a separately configured app instance at the target (`DB_URL` with
   the target name, same `compro2_app` env vars) and run the smoke test.

## Troubleshooting

- `1142` at startup/queries → wrong account or missing target grants (step 4).
- `1449`/view errors after restore → step 3 not run, or definer account absent.
- Schema validation errors → compare DB with `release/schema.sql`; migrate as
  maintainer. Port mismatch → check `my.ini` (`port=`) and use that port.
- App "running" but 8080 still occupied after stopping → `Stop-Process` on the
  `java` shim can orphan the real JVM; find the listener PID
  (`Get-NetTCPConnection -LocalPort 8080`) and stop that PID.
- 401/403 in UI → sign in again; mutations need manager role + fresh CSRF.

## User guide

Sign in with the reader or manager account your maintainer provisioned.
Readers browse/search products and the inventory report. Managers additionally
create/update/delete products and categories and restock. Validation rejects
blank names, prices below 0.01 and non-positive restock quantities (400);
duplicate category names conflict (409); deleting a category that still has
products is blocked (409) — create the replacement category and move products
first. Restock takes a product and a positive quantity and is atomic: either
stock and its movement record both appear, or neither does (the Week 18 walkthrough demonstrates the forced-failure rollback). Limitations: suppliers are
maintainer-managed reference data (read-only in the app); there is no payment,
export, or multi-branch feature; prices are Philippine pesos as entered.
