# INFOMAN1 Week 17 — lecture: reproducible release, backup/restore, handoff

## 1. Release and architecture rationale (25)

Frozen scope: the F4 feature-complete system (Spring Boot inventory API in
`finals`, branch `finals`) receives no new features in Week 17. The deliverable
is not the app alone but a *reconstructable state*: app revision + reviewed
schema + fictional seed + view + sanitized grants + verified backup. A folder
of screenshots or a lone dump cannot rebuild that (no connection, privileges,
or install order), so `week17/release/` is the installable contract and
`backup.sql` is evidence, not the installer.

Data flow: static client (`app.js`) → Spring Security session + CSRF →
`ProductController` → `@Transactional ProductService` → JPA repositories →
MySQL via the single runtime identity `compro2_app`. Hibernate runs with
`ddl-auto=validate`, so the running app *validates* the schema but never owns
it; the maintainer owns DDL (`release/schema.sql`, `views.sql`, migrations).
That split is why submitted SQL and the running app must agree object-for-object:
bundle tables/columns/constraints were taken from the app's `schema-v1.sql`
and then proven by actually starting the packaged JAR against databases built
only from the bundle.

Four identities stay separate: schema maintainer (DDL, never in app config),
`compro2_app` (per-table DML, no DDL), `compro2_report` (SELECT on the view
only), and the in-app reader/manager users (HTTP roles, not MySQL accounts).
One inconsistency was resolved during handoff: the app's older setup doc
granted `compro2_finals.*` broadly, while Week 15 designed per-table grants;
the release ships the narrower per-table grants.

Known duplication, kept honest: `GET /api/reports/inventory` executes a JPQL
join in `ProductRepository`, while `inventory_report` is a parallel SQL view
for the report account. They have identical columns/join today and both were
verified, but nothing enforces their equality automatically — a future change
must edit both.

## 2. Backup consistency and restore strategy (30)

Source safety comes first: the rehearsal ran on a disposable MySQL 26.7
instance (temp datadir, port 3308, synthetic data only). The pre-existing
local server and its real databases were never touched, nothing was dropped,
and the source `compro2_finals` was only read after its one documented
restock transaction.

Consistency: `mysqldump --single-transaction --no-tablespaces` takes a
consistent InnoDB snapshot without locking tables for the whole dump. That
does not survive concurrent DDL, so the procedure freezes schema changes
during the rehearsal — reasonable for a course release, and stated as a limit
rather than hidden. The dump was *inspected before import*: no
`CREATE DATABASE`/`USE` (safe to import into a differently named target),
`DROP TABLE IF EXISTS` per object (hence: import only into the new empty
target), no user/grant statements, no passwords.

Verification went beyond equal row counts, which are necessary but not
sufficient: selected business rows (USB-C Dock, price 2499.00, stock 5; the
quantity-5 movement), the view's 4 rows, constraint probes on the restored
target (CHECK 3819 ×2, FK 1452, case-insensitive UNIQUE 1062), re-provisioned
least-privilege probes, and a discriminating probe — a target-only stock
change to 99 was visible in the *target* view while the source stayed 0,
proving the restored view reads restored tables. Finally the packaged app was
pointed only at the target: its restock moved target stock 5→10 while the
source stayed at 5, proving correct targeting from the write side.

Limits: restoring on the same instance cannot prove cross-server portability
of the view's `DEFINER` (here the disposable `root@localhost`) or of account
host matching; the procedure therefore always re-runs `views.sql` and
re-provisions grants on the target (below).

## 3. Portability and security decisions (25)

- **View/seed names are unqualified** in `views.sql`/`seed.sql` (the app's
  shipped view qualifies with `compro2_finals`). Columns and join are
  identical; qualification is the only difference, and it is what lets the
  same files install into a renamed restore target.
- **DEFINER rebinding:** a dump carries the source view's definer account.
  After import the maintainer re-runs `views.sql`, making the target-server
  maintainer the definer. No administrator credential is embedded anywhere.
- **Grants do not travel with a dump.** `access_control.sql` is a sanitized
  template (placeholders only); for a renamed target the maintainer replaces
  the database name in a local copy and re-grants. The optional backup/restore
  identities are scoped to single databases and are never granted to
  `compro2_app`. Restoring also exposed that the restore identity needs
  `LOCK TABLES` (the dump text issues it) — the template was fixed.
- **No secrets in artifacts:** real rehearsal passwords were generated per run,
  lived only in a temp file outside the repo, fed the app via environment
  variables, and were deleted with the disposable instance. `backup.sql`
  contains objects and fictional rows only.
- **Host scope:** template accounts are `'@localhost'`; on this Windows/MySQL
  setup TCP connections to `localhost` matched them (`CURRENT_USER()` verified
  in fresh sessions for both accounts, on source and target).

## 4. UAT analysis and final preparation (20)

The substantive UAT finding (analysed fully in `uat.md`, F1–F2): a restored
database is *not* runnable by itself — view definer and all grants are outside
dump scope. The rehearsal initially confirmed this the hard way (target had
data but no usable least-privilege access until grants were re-provisioned for
the new name). Fix: restore procedure now has explicit rebind + re-grant steps,
and the discriminating probe plus privilege probes prove them. Second finding:
the app working tree those results came from has uncommitted changes, so the
pin must be committed/pushed before an external assessor clones it (F3).

Week 18 defense outline (prepared now, recorded only after the pin): (1) requirements → scope freeze; (2) ERD/normalization (4 tables, FKs, UNIQUE, CHECKs); (3) CRUD live on USB-C Dock / Week17 UAT Product; (4) joined report + `inventory_report` view (USB filter → 1 row); (5) successful restock (5→10) and failed transaction rollback (stock/movements unchanged); (6) least-privilege probes (1142 denials); (7) restore verification (counts, selected row, discriminating probe, app-on-target). Exact timestamps are added in Week 18.

## Limitations (honest list)

Nonessential/scope limits: payments are simulated out-of-scope (no payment
feature exists); suppliers are read-only in the API by design; the report is
defined twice (JPQL + SQL view) with manual consistency; restore rehearsal
was same-instance. Core defects: none known in the tested scope — CRUD,
validation, delete policy, report, rollback, privileges, restore and
app-on-restored-target all passed on MySQL 26.7. Weekend risk remaining:
commit/push the pinned `finals` working tree (F3) before submission.
