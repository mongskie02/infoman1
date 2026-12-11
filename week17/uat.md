# INFOMAN1 Week 17 — UAT report

Tester: author self-test (clean disposable MySQL + fresh app run, following
`setup.md` literally), 2026-12-11. No independent tester was available; this
is recorded honestly rather than claimed otherwise. Environment: disposable
MySQL 26.7.0 (port 3308); restored target `compro2_restore_check` for HTTP
tests; packaged JAR on `finals` working tree (see checkpoint pin).

| # | Scenario | Steps / exact data | Expected | Actual | Result |
|---|---|---|---|---|---|
| U1 | Create/read | Manager login; `POST /api/products` {Week17 UAT Product, 499.00, category 2 Office, supplier 2 Cebu Tech}; `GET /api/products/5` | 201; detail 200 with related names | 201 id=5; 200 with Office/Cebu Tech, price 499.00 | Pass |
| U2 | Update | `PATCH /api/products/5` {price 549.00}; re-read | 200; persisted 549.00 | 200; re-read 549.00 | Pass |
| U3 | Delete policy | `DELETE /api/categories/1` (Electronics, referenced); list categories | 409 CONFLICT; category + products unchanged | 409 `CONFLICT`; categories still [Electronics, Office] | Pass |
| U4 | Report | `GET /api/reports/inventory?search=USB`; SQL `inventory_report` as `compro2_report` | 1 HTTP row (USB-C Dock); 4 view rows | HTTP totalElements=1 stock 5; view 4 rows, product 1 stock 5 | Pass |
| U5 | Atomic workflow + rollback | HTTP restock product 1 +5; then SQL `UPDATE +7` + `INSERT quantity 0` in one transaction on target | success: stock 5→10, +1 movement; failure: CHECK rejection, stock/movements unchanged | HTTP 200 stock 10; SQL ERROR 3819, afterwards stock 10 / movements 2 (unchanged); source stayed 5/1 | Pass |

Cleanup: UAT product 5 deleted (204) after U2/U4; target afterwards:
4 products, 2 movements (restored 1 + U5 restock), product 1 stock 10.
Regression evidence: `mvnw test` on the same working tree — 19 run, 0 failures
(`evidence/test-run.txt`); constraint/privilege probes in
`evidence/backup-restore.txt` / `privilege-probes.txt`.

## Findings encountered while following the guide literally

- **F1 (fixed in guide/template): restored DB is not runnable by itself.**
  Grants and view DEFINER are outside dump scope (restore_report R1–R2), and
  the restore identity lacked `LOCK TABLES` (R3). `setup.md` restore steps
  3–4 and the `access_control.sql` template were corrected; probes now pass
  on the target.
- **F2 (fixed in guide): stopping the app.** Stopping the `java` launcher shim
  left the real JVM on port 8080. `setup.md` troubleshooting now says to stop
  the listening PID.
- **F3 (open, pre-submission): app pin is a dirty working tree.** The tested
  `finals` tree has uncommitted changes vs `ece0661` (schema CHECK/view
  alignment, H2 demo accounts, one plugin config, setup note, untracked test
  file). The release bundle matches the working tree. Action before Moodle
  submission: commit + push `finals` so a fresh clone reproduces UAT exactly
  (listed in `checkpoint.md`). Not a product defect, but a reproducibility gap.
- **F4 (was already known, now evidenced):** Week 15/16 privilege and MySQL
  constraint items marked "pending" are now executed on MySQL 26.7 — on a
  disposable instance with synthetic data, not the pre-existing local server
  (its root password is unknown). No test was deleted to hide this; the
  Week 16 matrix remains as the historical record.

## Remaining limitations (actual submitted release)

Suppliers read-only via API (by design); report defined twice (JPQL + SQL
view, manual consistency); same-instance restore rehearsal (cross-server
DEFINER/account behaviour documented, not exercised); author-vector self-UAT
only (no independent tester); payments/out-of-scope features absent by scope.
No known core defect: persistence, CRUD, validation, delete policy, report,
rollback, privileges and restore all passed against MySQL.
