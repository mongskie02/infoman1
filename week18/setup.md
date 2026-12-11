# INFOMAN1 Week 18 — final setup, run, smoke test, backup and safe restore

Final release = Week 17 bundle + fixes. Full narratives: `../week17/`
(lecture, restore report, UAT). No real passwords anywhere below.

## Clean install (maintainer, in order)

Prereqs: JDK 17+, MySQL 8, Git. MySQL binaries may not be on `PATH`
(this workstation: `C:\Program Files\MySQL\MySQL Server 26.7\bin`, port from
`my.ini` — 3307 on the pre-existing instance, 3306 default).

1. `release/schema.sql` — `compro2_finals` + 4 tables (PK/UK/FK/CHECK).
2. `release/seed.sql` — fictional: 2 categories, 2 suppliers, 4 products.
3. `release/views.sql` — `inventory_report` (runner becomes DEFINER).
4. `release/access_control.sql` — copy outside repo, replace the two
   `<LOCAL_*_PASSWORD>` placeholders locally, run as administrator.
   (Renamed database? Replace `compro2_finals` in your local copy too.)
5. Pre-Week-16 database instead: backup, then
   `release/migrations/001_week16_checks_and_view.sql` once.

Verify fresh sessions: `SELECT USER(), CURRENT_USER(), DATABASE(); SHOW GRANTS;`
and probes in `access_control.sql` comments (app CREATE → 1142; report view
OK / base tables → 1142; report write → 1142).

## Configure and run

Env vars: `DB_URL`, `DB_USERNAME` (=`compro2_app`), `DB_PASSWORD`,
`READER_USERNAME/PASSWORD`, `MANAGER_USERNAME/PASSWORD`,
`APP_CORS_ALLOWED_ORIGIN` (=`http://localhost:8080` locally),
`COOKIE_SECURE=false` local / `true` HTTPS. No root fallback exists.

```powershell
git clone --branch finals https://github.com/mongskie02/webdev2.git
Set-Location webdev2
.\mvnw.cmd clean verify     # expect 19 tests, BUILD SUCCESS (H2)
java -jar target\webdev2-finals-1.0.0-finals.jar
```

Smoke: `http://localhost:8080` → manager login → 4 seed products;
`GET /api/health/db` → UP. `h2` profile = rehearsal only (demo accounts,
auto-DDL) — never deploy it. MySQL mode is `ddl-auto=validate`.

## Backup

Freeze schema changes. Optional single-database backup identity:
template section in `access_control.sql` (never `compro2_app`).

```powershell
mysqldump -h localhost -P <port> -u <backup-user> -p --single-transaction `
  --no-tablespaces --set-gtid-purged=OFF --result-file=backup.sql compro2_finals
```

Inspect before any import (no `CREATE DATABASE`/`USE`, no grants/passwords;
`DROP TABLE IF EXISTS` present). `backup.sql` here is the sanitized Week 17
example; regeneration recipe (recent seed → +5 restock on product 1 → dump)
is in `../week17/restore_report.md`.

## Safe restore into a new empty target (Week 17 fixes incorporated)

1. Create the empty target (`compro2_restore_check` in the rehearsal).
2. `mysql -p <target> < backup.sql` (restore identity for that one database).
3. Re-run `release/views.sql` on the target — rebinds view DEFINER/tables.
4. Re-provision grants for the target name from a local `access_control.sql`
   copy — grants are not in the dump; restore identity needs `LOCK TABLES`.
5. Verify counts, product 1 (USB-C Dock, stock 5), view rows, constraint
   probes (3819/1452/1062), target-only-change view probe, 1142 probes.
6. Run a separately configured app instance at the target; smoke test.

## Troubleshooting

1142 → wrong account or missing target grants · 1449/view errors → step 3 ·
schema validation → fix as maintainer, never grant ALTER to the app ·
port errors → read `port=` in `my.ini` · orphaned JVM after stopping the app →
stop the PID listening on 8080, not the `java` shim · 401/403 → re-login,
manager role, fresh CSRF.
