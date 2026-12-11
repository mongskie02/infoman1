# INFOMAN1 Week 17 — restore report

## Identifiers (read this first — source ≠ target)

| Role | Database | How it was produced |
|---|---|---|
| Source | `compro2_finals` | Clean install from `release/schema.sql` + `seed.sql` + `views.sql` + local `access_control.sql`, then one atomic restock (product 1, +5) |
| Backup | `week17/backup.sql` (7,026 bytes) | `mysqldump` of the source only |
| Target | `compro2_restore_check` | New empty database created for this rehearsal; the dump was imported here and nowhere else |

The pre-existing local MySQL server (service `MySQL267`, port 3307) was not
used: its root password is unknown and its databases are real working data.
The rehearsal ran on a separate disposable instance (temp datadir,
`--initialize-insecure`, port 3308), which was deleted afterwards. This makes
the rehearsal safe by construction; the same steps apply unchanged to any
authorized server (see limits).

## Tools and versions

- Server/client: MySQL Community Server 26.7.0 (`mysql`/`mysqldump` Ver 26.7.0, Win64), disposable instance, port 3308.
- App: `webdev2-finals-1.0.0-finals.jar` (Spring Boot 3.5.6, JDK 24 runtime / release 17), `ddl-auto=validate`, user `compro2_app`.

## Commands (secrets omitted; `-p` = interactive prompt)

```powershell
# source restock (one transaction, before dump)
mysql -h 127.0.0.1 -P 3308 -u root compro2_finals
#   START TRANSACTION; UPDATE products SET stock=stock+5 WHERE id=1;
#   INSERT INTO stock_movements VALUES (1,5,NOW(6)) ...; COMMIT;

mysqldump -h 127.0.0.1 -P 3308 -u root -p --single-transaction --no-tablespaces \
  --set-gtid-purged=OFF --result-file=backup.sql compro2_finals

mysql -h 127.0.0.1 -P 3308 -u root -p -e "CREATE DATABASE compro2_restore_check ..."
mysql -h 127.0.0.1 -P 3308 -u root -p compro2_restore_check < backup.sql
mysql -h 127.0.0.1 -P 3308 -u root compro2_restore_check < release/views.sql   # rebind view
# local-copy access_control.sql with compro2_finals -> compro2_restore_check  # re-grant
```

In the rehearsal the disposable root had an empty password by construction;
on a real server the dump/import identities are maintainer-provisioned,
single-database backup/restore accounts (template in `access_control.sql`),
never `compro2_app`. Schema changes were frozen during dump+import.

## Dump inspection (before import)

`backup.sql` header: `Host: 127.0.0.1 Database: compro2_finals`, server 26.7.0.
Contains per-object `DROP TABLE IF EXISTS` (hence the empty-target rule), all
4 tables with FK/CHECK definitions, seed rows, the quantity-5 movement, and
the final view with `DEFINER=root@localhost` (the disposable maintainer).
Contains no `CREATE DATABASE`, no `USE`, no accounts/grants, no passwords.
Regeneration from submitted material: clean install + the restock above +
the dump command (movement timestamp will differ).

## Verification results (all on the target unless stated)

| Check | Expected | Actual |
|---|---|---|
| Table counts | 2 / 2 / 4 / 1 (cat/sup/prod/mov) | 2 / 2 / 4 / 1 ✓ |
| Selected product row | id 1 USB-C Dock, Electronics, Northstar Supply, 2499.00, stock 5 | exact ✓ |
| Selected movement | id 1, product 1, quantity 5 | exact ✓ |
| `inventory_report` | 4 rows, product 1 stock 5 | exact ✓ |
| View reads target tables | target-only change stock=99 visible in target view, source stays 0 | ✓ before and after re-running `views.sql` (rolled back both times) |
| CHECK stock ≥ 0 | `stock=-1` rejected | ERROR 3819 `chk_products_stock_nonnegative` ✓ |
| CHECK quantity > 0 | qty 0 rejected | ERROR 3819 ✓ |
| FK category | category 999999 rejected | ERROR 1452 ✓ |
| UNIQUE category | `'electronics'` rejected | ERROR 1062 (case-insensitive collation) ✓ |
| Counts after probes | unchanged | 4 products / 1 movement / stock 5 ✓ |
| Source untouched | 4 / 1 / stock 5 | ✓ |

## Application connection to the restore target

The packaged JAR was started with `DB_URL=…:3308/compro2_restore_check`,
`DB_USERNAME=compro2_app` (generated local password via environment only).
`GET /api/health/db` → `UP/reachable` (Hibernate `validate` passed against the
restored schema). Manager workflow on the target: login 200, create product
201 (id 5), PATCH price 200, referenced-category delete 409, report
`search=USB` → 1 row, restock +5 → stock 10 (target), cleanup delete 204.
The source stayed at stock 5 / 1 movement throughout, proving the instance
wrote only to the target. Full log: `evidence/uat-http.txt`.

## Findings from the rehearsal

- **R1 — DEFINER does not port.** The dump carries `DEFINER=root@localhost`
  from the source instance. It worked here only because the same disposable
  maintainer exists; on another server the import/view can fail (1449) or use
  the wrong definer. Fixed procedure: re-run `release/views.sql` on the
  target (step 3 above). Unqualified table names in `views.sql` are what make
  the rebound view resolve to target tables.
- **R2 — Grants do not port.** The restored target initially had no
  least-privilege access at all (dump scope = objects + data). Fixed
  procedure: re-provision from a local, renamed copy of `access_control.sql`,
  then re-run the 1142 probes — they passed on the target
  (`evidence/privilege-probes.txt`).
- **R3 — Restore identity needs `LOCK TABLES`.** The dump text issues
  `LOCK TABLES … UNLOCK TABLES`; added to the optional restore grants.

## Limits of this rehearsal

Same-instance restore: cross-server account/host matching (`'user'@'localhost'`
over TCP), definer existence on the target server, and client/server version
skew were reasoned about and documented, not exercised. Concurrent DDL during
a `--single-transaction` dump remains excluded by the freeze rule. Evidence:
`evidence/backup-restore.txt`, `evidence/privilege-probes.txt`,
`evidence/clean-install.txt`.
