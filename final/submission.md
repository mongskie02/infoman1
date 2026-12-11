# INFOMAN1 Week 18 — final submission

## Release identity

- Student: Maureen Angelo (`mongskie02`) — *confirm assessed-name spelling before submitting.*
- Project: inventory management (products, categories, suppliers, stock movements).
- INFOMAN1 submission folder: `week18/` in `https://github.com/mongskie02/infoman1/tree/main/week18`
- Final application: `https://github.com/mongskie02/webdev2`, branch `finals`, app at repo root; local stable path `C:\Users\Maureen Angelo\finals`. Tested pin = `ece0661` + working-tree changes listed in `week17/checkpoint.md` — **commit/push `finals` before recording** so the video shows the submitted code.
- Database release: `week18/release/` (= Week 17 bundle, schema v1: `schema.sql`, `seed.sql`, `views.sql`, `access_control.sql`, `migrations/001_week16_checks_and_view.sql`, execution order) + sanitized `backup.sql`.
- Contributors: single student (confirm in video identity segment).

## Recorded defense (unlisted YouTube)

- URL: **[PENDING — student records, uploads unlisted, tests signed-out playback, then pastes URL here]**
- No fabricated link/timestamps are submitted. Fill the index below from the
  actual recording and re-check playback in a signed-out/private window.

| Timestamp | Chapter (required coverage) |
|---|---|
| [fill mm:ss] | 1. Identity & release: student, problem, requirements, repos/branches |
| [fill mm:ss] | 2. Data design: ERD, PK/FK cardinality, FD + normalization, delete policy |
| [fill mm:ss] | 3. Running app: product + category CRUD, reload, MySQL row inspection |
| [fill mm:ss] | 4. Rejected input: validation 400, duplicate category 409, referenced-category delete 409 |
| [fill mm:ss] | 5. Report & view: `inventory_report` definition + execution, reflects target-only change |
| [fill mm:ss] | 6. Transactions: restock success (two records), forced post-write failure rollback, savepoint (`evidence/savepoint.sql`) |
| [fill mm:ss] | 7. Access control: `compro2_app` works, CREATE denied 1142; `compro2_report` view-only, write denied, revoke→denied→re-grant→allowed |
| [fill mm:ss] | 8. Verification & recovery: tests summary, one fixed defect, restore-target verification, app-on-target |
| [fill mm:ss] | 9. Individual explanation: own design/code path/access choices, bug diagnosis, limitations |

### Recording shot list (exact data — follow literally)

1. Identity: show repos/branch + `week18/checkpoint`-equivalent pins; state scope freeze.
2. ERD (mermaid in `lecture.md`): 1 category → many products; 1 supplier → many products; 1 product → many movements. FD example: `product.id → name, price, stock, category_id, supplier_id`.
3. Browser as manager: create product (e.g. price 499.00), list/detail, PATCH price, delete a spare product; category create/update/delete-unused. Reload page; run `SELECT` in MySQL showing persisted rows. Reader: create attempt → 403.
4. Negative: blank name/negative price → 400; category `electronics` → 409; delete Electronics (in use) → 409, rows unchanged.
5. Report: HTTP `search=USB` (1 row) + SQL view (4 rows); change a stock value in a transaction on the *target* DB, show view reflects it, rollback.
6. Restock product 1 +5 (stock/movement both change, verified in MySQL); then the controlled failure (service test / SQL CHECK probe): stock and movements unchanged. Run `evidence/savepoint.sql`: partial rollback keeps product rename only, full rollback restores both.
7. Fresh MySQL sessions: `compro2_app` CRUD allowed, `CREATE TABLE` → 1142; `compro2_report` view SELECT allowed, base SELECT/UPDATE → 1142; REVOKE view SELECT → 1044/1142, GRANT back → allowed (`evidence/revoke-restore.txt`).
8. Tests: `mvnw test` 19/19 summary; fixed defect = missing CHECK constraints/view in fresh schema (Week 16 D1/D2). Restore: source `compro2_finals` → target `compro2_restore_check`, counts + USB-C Dock stock 5, app health/db UP on target.
9. Own words: design tradeoff, transaction code path (`ProductService.restock`, pessimistic lock), privilege choices, one bug diagnosis, limitations below.

## Known limitations

Suppliers read-only via API by design; report defined twice (JPQL + SQL view,
manual consistency); restore rehearsal was a disposable same-version instance
(cross-server DEFINER/account behaviour documented in Week 17, not exercised);
self-UAT only; no payments/hosting in scope. No known core defect.

## Document index

`lecture.md` (design/defense) · `setup.md` (install/run/restore) ·
`test_matrix.md` + `evidence/` (executed tests, savepoint, revoke/restore,
Week 17 restore/UAT) · `release/` + `backup.sql` · `readiness.md` (separate
administrative audit — not exam points).
