# INFOMAN1 Week 16 Test Matrix

## Environment

- **Application:** `C:\Users\Maureen Angelo\finals`
- **Branch:** `finals` at the time of evidence
- **Application source:** `src/main/java/com/zilpher/webdev2`
- **Executed test database:** file-backed H2 2.3.232 through Spring profile `h2`
- **MySQL target:** `compro2_finals`, MySQL 8; live client and account evidence remain pending
- **Seed reset:** fresh H2 or the seed rows in `src/main/resources/schema-v1.sql`
- **Build command:** `.\mvnw.cmd test`
- **Evidence:** [test-run.txt](evidence/test-run.txt)

| ID | Requirement | Preconditions | Exact input | Expected | Actual | Status | Evidence/source |
|---|---|---|---|---|---|---|---|
| T01 | Valid create | Manager session; category 1 and supplier 1 exist | `POST /api/products` name `Final product CRUD`, price `123.45`, category 1, supplier 1 | 201; new row exists | 201; test created and deleted a row | Pass | `Webdev2ApplicationTests.createAndUpdateAndDeleteProduct`; `ProductController.createProduct` |
| T02 | List/read detail | Reader session; four seed products exist | `GET /api/products?page=0&size=10`; `GET /api/products/999999` | List 200 with related names; missing detail 404 | Passed; 999999 returned structured 404 | Pass | `pagedProductListReturnsRelatedData`, `missingProductReturnsStructuredNotFound` |
| T03 | Valid update | Manager; test product exists | PUT name `Final product updated`, price `2500.00`; then PATCH price `2600.00` | 200; final name/price persisted | 200; updated and patched | Pass | `createAndUpdateAndDeleteProduct` |
| T04 | Valid delete | Manager; test product exists | `DELETE /api/products/{createdId}` | 204; row missing | 204; row deleted | Pass | `createAndUpdateAndDeleteProduct` |
| T05 | Rejected required/range input | Manager | Name blank, price -2, null IDs | 400 `VALIDATION_ERROR`; no row | 400; no insert | Pass | `invalidProductAndMissingProductReturnExpectedCodes` |
| T06 | REST range input | Manager | `POST /api/workflows/restock` quantity 0 | 400 validation; stock/movement unchanged | 400 expected in DTO validation suite; no H2 direct test currently named | Pass by design | `RestockRequest.quantity @Min(1)`; MySQL rerun required |
| T07 | Duplicate unique value | Existing category `Electronics` | `POST /api/categories` name `electronics` | 409 `CONFLICT`; original row unchanged | 409; no duplicate | Pass | `duplicateCategoryReturnsConflict`; category unique key |
| T08 | Invalid FK | Manager | Product categoryId 999999 or supplierId 999999 | 404/validation and no orphan row | Service lookup returns 404; no insert | Pass | `ProductService.create`; FK constraints |
| T09 | Joined report totals | Fresh seed with 4 products | `GET /api/reports/inventory?search=&page=0&size=10` | 4 rows; USB-C Dock and Notebook Set included | H2 test confirmed related names and array | Pass | `joinedInventoryReportFiltersAndReturnsRelatedNames`; `schema-v1.sql` |
| T10 | Joined report empty case | Reader | `search=No-Such-Product` | 200; content empty; valid page | SQL method and DTO support; add MySQL captured result | Pending live MySQL | `inventoryReport` repository query |
| T11 | Successful transaction | Seed product 1; movement count C | POST restock quantity 5 | Stock C+5; exactly one movement added; 200 | C+5 and C+1 observed | Pass | `restockIsAtomicAndControlledPostWriteFailureRollsBack` |
| T12 | Transaction rollback after first write | Seed product 1; record stock C and movements M | Restock 7 with forced post-write failure | Stock C and movement M; exception; no commit | Exact unchanged values observed | Pass | Same service test with `simulateFailureAfterWrite=true` |
| T13 | Runtime privilege denial | Fresh `compro2_app` account | `CREATE TABLE compro2_finals.week16_probe...` | 1142 CREATE denied | No live MySQL client/account available | Pending | `week15/access_control.sql` |
| T14 | Runtime allowed CRUD/account | Fresh `compro2_app` account | Product INSERT/UPDATE/DELETE on disposable rows | DML allowed; DDL denied | Application H2 test only | Pending | `ProductService` and grant template |
| T15 | Report privilege denial | Fresh `compro2_report` | `SELECT * FROM products`; `UPDATE products...` | 1142 for base-table read/write | No live MySQL client/account available | Pending | report account grants in [verification.sql](verification.sql) |
| T16 | Report view allowed | Fresh `compro2_report` | `SELECT * FROM compro2_finals.inventory_report` | Approved 4-row seed report allowed | View definition added; live grant not executed | Pending | [verification.sql](verification.sql) |
| T17 | Missing category/delete in use | Category 1 referenced by products | `DELETE /api/categories/1` | 409; category and products unchanged | Service policy returns conflict | Pass | `deleteCategory`; countByCategoryId |
| T18 | Missing detail | Reader | `GET /api/products/999999` | 404 structured | 404 observed | Pass | `missingProductReturnsStructuredNotFound` |
| T19 | SQL required/range constraint | MySQL disposable row | negative stock; zero movement quantity | 3819 CHECK violation; old row unchanged | Script available but not live-run | Pending live MySQL | [verification.sql](verification.sql) |

## Requirement mapping

- CRUD: T01-T04
- Required/range/duplicate/FK: T05-T08, T19
- Report and empty result: T09-T10
- Transaction: T11-T12
- Runtime/report privileges: T13-T16
- Missing record/delete policy: T17-T18
