# INFOMAN1 Week 18 — lecture: final design, transactions, privileges, defense

Student-confirmation note: sections marked **[say in video]** must be spoken
in the student's own words at the chapter timestamp (see `submission.md`).
This file is the prepared substance, not a script to read verbatim.

## Data design and normalization

```mermaid
erDiagram
    product_categories ||--o{ products : "category_id FK"
    suppliers ||--o{ products : "supplier_id FK"
    products ||--o{ stock_movements : "product_id FK"
    product_categories { bigint id PK  varchar name UK }
    suppliers { bigint id PK  varchar name }
    products { bigint id PK  varchar name  varchar description
               decimal price  int stock  bigint category_id FK  bigint supplier_id FK }
    stock_movements { bigint id PK  bigint product_id FK  int quantity  datetime created_at }
```

Functional dependency (the one to narrate): in `products`,
`id → name, description, price, stock, category_id, supplier_id`. Category and
supplier *names* are not stored on the product row because they depend on
`category_id`/`supplier_id`, not on `id` — storing them would repeat the same
category name on every product (update anomaly: rename a category in 50 places;
insertion anomaly: a category with no products could not exist; deletion
anomaly: deleting the last product of a category would delete the category).
Normalization decision: 3NF lookup tables `product_categories` (unique name)
and `suppliers`, referenced by FKs with default `NO ACTION` behaviour enforced
at the service layer for categories (referenced category delete → 409) and by
FK constraint in MySQL. `stock_movements` is an append-only fact table:
`(product_id, quantity>0 CHECK, created_at)`; stock on `products` is the
current balance the restock workflow maintains atomically with its movement.

Constraints, each with a prevented anomaly: PKs (identity), `UNIQUE` category
name under `utf8mb4_unicode_ci` (case-insensitive duplicate `'electronics'`
rejected, ERROR 1062 — proven on the restored target), FKs (no orphan products,
1452), `CHECK stock>=0` / `quantity>0` (3819 — added Week 16 after defect D1
showed DTO-only validation could be bypassed by direct SQL).

## Report interpretation

`inventory_report` (SQL view) and `GET /api/reports/inventory` (JPQL join) are
the same equipment: product ⋈ category ⋈ supplier, one row per product
(no fan-out: both joins are many-to-one). Seed truth: 4 rows; `search=USB` →
exactly 1 (USB-C Dock); absent search → valid empty page, `totalElements=0`.
Hand-check used in Week 17: `COUNT(*)=COUNT(id)=COUNT(DISTINCT id)=4` on seed;
any future category-count report must `LEFT JOIN` + `COUNT(p.id)`.
**[say]** The HTTP report and the SQL view duplicate this definition; they were
kept equal manually and both verified — acknowledged duplication limit.

## ACID, transaction boundary, concurrency **[say]**

Restock (`ProductService.restock`, `@Transactional`): `findByIdForUpdate`
takes a `PESSIMISTIC_WRITE` row lock on the product, then
`stock += quantity`, then inserts the movement. The transaction boundary is
the service method: commit only if both writes succeed. Concurrency: competing
restocks of the same product serialize on that row lock; different products
run in parallel. Proof, not adjectives: HTTP restock on the restored target
moved stock 5→10 and movements 1→2 together; the controlled failure
(`simulateFailureAfterWrite`, and the SQL CHECK probe `quantity=0` after the
stock update) left stock/movements exactly unchanged (`evidence/uat-http.txt`,
Week 16 T11/T12). Savepoint contrast (`evidence/savepoint.sql`, executed):
`ROLLBACK TO SAVEPOINT` undid only the category rename while keeping the
product rename — partial rollback — then full `ROLLBACK` restored both.
Restock deliberately uses no savepoint: it is all-or-nothing.

## Privileges **[say]**

Maintainer owns DDL and becomes the view DEFINER. Runtime `compro2_app` has
only per-table DML the app executes (suppliers SELECT-only; movements
SELECT+INSERT; no CREATE/ALTER/DROP/GRANT) and Hibernate `validate` cannot
change schema. `compro2_report` has SELECT on `inventory_report` only
(`SQL SECURITY DEFINER` view; no base-table grants). Proven in fresh sessions:
app `CREATE TABLE` → 1142 while CRUD works; report base SELECT/UPDATE → 1142,
view read 4 rows; REVOKE view SELECT → grants collapse to USAGE, reads fail
1044/1142; re-GRANT → 4 rows again (`evidence/revoke-restore.txt`).
In-app READER/MANAGER roles are a separate layer (Spring Security + CSRF),
never MySQL accounts.

## Individual contribution and one bug diagnosis **[say — own words]**

Prepared account (student edits to what they personally did): data design and
schema evolution across Weeks 13–16 (FK/UNIQUE/CHECK hardening), transaction
lab and savepoint evidence (Week 14), least-privilege design (Week 15),
verification matrix and defect fixes (Week 16), reproducible release +
restore rehearsal (Week 17), final assembly (Week 18). Bug diagnosis to narrate:
Week 16 D2 — a fresh install had tables but no `inventory_report` because view
DDL lived in a separate Week 15 script, not the setup path. Root cause:
ownership split between app schema file and course evidence file. Fix: view
moved into the canonical schema path/release bundle (`views.sql`), retested by
clean install + `SHOW CREATE VIEW` + report probes. Week 17 R1/R2 (definer +
grants outside dump scope) is the second diagnosis available if asked.

## Verification summary

19/19 Maven tests (H2 app suite); real-MySQL clean install, constraint,
privilege, savepoint, revoke/restore probes; backup→new-target restore with
app-on-target UAT (Week 17 evidence carried into `evidence/`). H2 is never
claimed as MySQL evidence. Known limitations: see `submission.md`.
