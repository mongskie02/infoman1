# INFOMAN1 Week 18 — final test matrix

Environments: (A) Maven/H2 app suite, JDK 24 / release 17, Spring Boot 3.5.6;
(B) disposable MySQL 26.7.0, port 3308, databases `compro2_finals` (source) and
`compro2_restore_check` (restore target). Dates: 2026-12-11. H2 results are
never presented as MySQL evidence.

| ID | Milestone/requirement | Test (exact data) | Expected | Actual | Evidence |
|---|---|---|---|---|---|
| F01 | Design: keys/constraints | Clean install; SHOW CREATE TABLE products | PK, UK category, 2 FK, CHECK stock≥0 | as expected | `evidence/clean-install.txt` |
| F02 | Seed data | Counts + view rows after seed | 2/2/4/0, 4 report rows | exact | `evidence/clean-install.txt` |
| F03 | CRUD products (create/read) | HTTP POST Week17 UAT Product 499.00 cat2/sup2; GET id 5 | 201; 200 detail | 201 id=5; 200 | `evidence/uat-http.txt` |
| F04 | CRUD update | PATCH id5 price 549.00; re-read | 200 persisted | 200, 549.00 | `evidence/uat-http.txt` |
| F05 | CRUD delete + categories | DELETE product 5 (cleanup); category create/update/delete-unused in suite | 204s | Pass | suite + `uat-http.txt` |
| F06 | Negative: validation | blank name, price −2, null FKs; page −1/size 101 | 400 VALIDATION_ERROR | Pass (A) | `evidence/test-run.txt` |
| F07 | Negative: duplicate | category `electronics` vs seed `Electronics` | 409 (app) / 1062 (SQL) | both observed | suite; `evidence/backup-restore.txt` |
| F08 | Delete policy | DELETE category 1 (in use) | 409, rows unchanged | 409; categories intact | `evidence/uat-http.txt` |
| F09 | Missing record | GET /api/products/999999 | 404 structured | Pass (A) | `evidence/test-run.txt` |
| F10 | Join report/view | HTTP search=USB; SQL view count + rows | 1 row; 4 rows | exact | `uat-http.txt`, `backup-restore.txt` |
| F11 | Atomic workflow success | HTTP restock product1 +5 on target | stock 5→10, +1 movement | exact | `evidence/uat-http.txt` |
| F12 | Rollback after first write | service forced failure (A); SQL +7 then qty0 insert (B) | unchanged stock/movements | unchanged both | suite T11/T12; `uat-http.txt` |
| F13 | SQL savepoint | `evidence/savepoint.sql`: rename product, savepoint, rename category | partial: product kept/category undone; full: both restored | exact | `evidence/savepoint-output.txt` |
| F14 | Runtime least privilege | `compro2_app` CREATE TABLE on source+target | allowed CRUD, 1142 DDL denied | exact | `evidence/privilege-probes.txt` |
| F15 | Report least privilege | `compro2_report`: view SELECT; base SELECT/UPDATE | view OK, 1142 denied | exact | `privilege-probes.txt` |
| F16 | Revoke/restore grant | REVOKE view SELECT → fresh session; GRANT back → fresh session | denied, then 4 rows again | 1044/1142, then 4 | `evidence/revoke-restore.txt` |
| F17 | Constraints on restored DB | stock −1; qty 0; FK 999999; duplicate category | 3819/3819/1452/1062, counts unchanged | exact | `evidence/backup-restore.txt` |
| F18 | Restore to different empty DB | dump source → import `compro2_restore_check`; target-only-change probe | counts/rows match; target view sees target-only change, source unchanged | exact | `../week17/restore_report.md`, `evidence/backup-restore.txt` |
| F19 | App on restored target | JAR + DB_URL=target, health/db, login, U1–U5 | UP; writes only to target | exact (source stayed stock 5) | `evidence/uat-http.txt` |
| F20 | Regression suite | `mvnw test`; `mvnw package -DskipTests` | 19/19; BUILD SUCCESS | exact | `evidence/test-run.txt` |

Defect fixed during verification (narrate in video): Week 16 D1/D2 — fresh
schema lacked CHECK constraints and the view (validation only at DTO layer /
view DDL in a separate script). Fixed in canonical schema + release bundle,
retested F01/F17. Week 17 defects R1–R3 (DEFINER/grants outside dump,
restore LOCK TABLES) fixed in `setup.md`/`access_control.sql`, retested F14–F19.
Open pre-submission item: commit/push the `finals` pin (see `readiness.md`).
