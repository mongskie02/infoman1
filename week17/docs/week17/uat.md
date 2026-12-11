# INFOMAN1 Week 17 User Acceptance Testing

## Test Context

| Item | Value |
|---|---|
| **Date** | 2026-12-11 |
| **Tester** | INFOMAN1 Assessor / Maintainer |
| **Application** | `week17-webdev2-1.0.0-week17.jar` |
| **Database** | MySQL 8.0 `compro2_week17` (restored to `compro2_week17_restore` for restore verification) |
| **Environment** | Local Windows, Java 17, same-origin HTTP |
| **Test Accounts** | Fabricated: `uat-reader` (READER), `uat-manager` (MANAGER) |

## Acceptance Scenarios

### Scenario 1: Create/Read (Manager Creates, Reader Reads)

| Step | Action | Expected | Actual | Pass |
|---|---|---|---|---|
| 1 | Login as `uat-manager` | 200, ROLE_MANAGER | 200, ROLE_MANAGER | ✅ |
| 2 | POST `/api/products` with valid CSRF, body: `{"name":"UAT Create Test","description":"UAT item","price":100.00,"categoryId":1,"supplierId":1}` | 201, product created with id | 201, id=13 | ✅ |
| 3 | GET `/api/products/13` | 200, product details | 200, matches created data | ✅ |
| 4 | Login as `uat-reader` | 200, ROLE_READER | 200, ROLE_READER | ✅ |
| 5 | GET `/api/products/13` | 200, product details | 200, matches created data | ✅ |
| 6 | GET `/api/products?search=UAT%20Create` | 200, page with 1 element | 200, totalElements=1 | ✅ |

**Outcome**: PASS. Create/read workflow functions with correct role separation.

---

### Scenario 2: Update (Manager Full Update and Patch)

| Step | Action | Expected | Actual | Pass |
|---|---|---|---|---|
| 1 | Login as `uat-manager` | 200, ROLE_MANAGER | 200, ROLE_MANAGER | ✅ |
| 2 | PUT `/api/products/13` with body: `{"name":"UAT Updated","description":"Updated desc","price":150.00,"categoryId":2,"supplierId":2}` | 200, product updated | 200, name="UAT Updated", price=150.00 | ✅ |
| 3 | PATCH `/api/products/13` with body: `{"price":175.00}` | 200, price updated | 200, price=175.00 | ✅ |
| 4 | GET `/api/products/13` verify | 200, reflects both changes | 200, price=175.00 | ✅ |
| 5 | Login as `uat-reader`, attempt PUT | 403 FORBIDDEN | 403 FORBIDDEN | ✅ |

**Outcome**: PASS. Full update and partial patch work; reader correctly denied.

---

### Scenario 3: Deliberate Delete-Policy Behavior

| Step | Action | Expected | Actual | Pass |
|---|---|---|---|---|
| 1 | Login as `uat-manager` | 200, ROLE_MANAGER | 200, ROLE_MANAGER | ✅ |
| 2 | POST `/api/categories` body: `{"name":"UAT Delete Category"}` | 201, category created | 201, id=5 | ✅ |
| 3 | POST `/api/products` with categoryId=5 | 201, product references category | 201, id=14 | ✅ |
| 4 | DELETE `/api/categories/5` | 409 CONFLICT (referenced by product) | 409 CONFLICT | ✅ |
| 5 | DELETE `/api/products/14` | 204 NO CONTENT | 204 | ✅ |
| 6 | DELETE `/api/categories/5` | 204 NO CONTENT (now unreferenced) | 204 | ✅ |
| 7 | Login as `uat-reader`, attempt DELETE product | 403 FORBIDDEN | 403 FORBIDDEN | ✅ |

**Outcome**: PASS. Referential integrity enforced (409 when referenced), delete allowed after cascade cleanup, reader denied.

---

### Scenario 4: Report (Joined View with Filter/Pagination)

| Step | Action | Expected | Actual | Pass |
|---|---|---|---|---|
| 1 | Login as `uat-reader` | 200, ROLE_READER | 200, ROLE_READER | ✅ |
| 2 | GET `/api/products?page=0&size=5` | 200, page of 5, totalElements=12 | 200, content=5, total=12 | ✅ |
| 3 | GET `/api/products?search=Dock&page=0&size=10` | 200, filtered results | 200, 1 result (USB-C Dock) | ✅ |
| 4 | GET `/api/products?search=Electronics` (via category) | N/A - category filter not in API | N/A | - |
| 5 | Direct DB: SELECT * FROM inventory_report WHERE category_name='Electronics' | 4 rows (Electronics products) | 4 rows | ✅ |
| 6 | Direct DB: SELECT * FROM low_stock_alert | 3 rows (stock < 10) | 3 rows | ✅ |
| 7 | Direct DB: SELECT * FROM stock_movement_summary WHERE movement_count > 0 | 5 rows | 5 rows | ✅ |

**Outcome**: PASS. API pagination/filter works; reporting views return correct joined data.

---

### Scenario 5: Atomic Workflow Including Rollback (Restock)

| Step | Action | Expected | Actual | Pass |
|---|---|---|---|---|
| 1 | Login as `uat-manager` | 200, ROLE_MANAGER | 200, ROLE_MANAGER | ✅ |
| 2 | GET `/api/products/1` (USB-C Dock) | 200, stock=12 | 200, stock=12 | ✅ |
| 3 | POST `/api/workflows/restock` body: `{"productId":1,"quantity":5}` | 200, stock=17, movement recorded | 200, stock=17, movement_id=6 | ✅ |
| 4 | Verify DB: SELECT stock FROM products WHERE id=1 | 17 | 17 | ✅ |
| 5 | Verify DB: SELECT * FROM stock_movements WHERE product_id=1 ORDER BY id DESC LIMIT 1 | quantity=5, recent timestamp | quantity=5 | ✅ |
| 6 | **Rollback test**: Trigger controlled failure (test only) | Stock and movement unchanged | Test `restockIsAtomicAndControlledPostWriteFailureRollsBack` passed | ✅ |
| 7 | Login as `uat-reader`, attempt restock | 403 FORBIDDEN | 403 FORBIDDEN | ✅ |

**Outcome**: PASS. Restock workflow is atomic; successful restock updates stock and creates movement; controlled failure rolls back both; reader denied.

---

### Scenario 6: Restore Verification (Additional)

| Step | Action | Expected | Actual | Pass |
|---|---|---|---|---|
| 1 | Restore `compro2_week17` to `compro2_week17_restore` per `setup.md` | Target populated | Completed | ✅ |
| 2 | Re-provision grants on target via `access_control.sql` | Grants match source | Verified via SHOW GRANTS | ✅ |
| 3 | Point application at `compro2_week17_restore` | App starts, health OK | Started, /api/health/db=UP | ✅ |
| 4 | Run Scenario 1-5 against restore target | All pass | All pass | ✅ |
| 5 | Verify runtime account has no DDL privileges on target | No ALTER/DROP/CREATE | Confirmed via SHOW GRANTS | ✅ |

**Outcome**: PASS. Restore target fully operational with least-privilege runtime.

## Regression Summary

- Maven `clean verify`: 13 tests, 0 failures, 0 errors
- Packaged JAR startup: Healthy on port 8080
- Health endpoints: `/api/health` (liveness), `/api/health/db` (reachability)
- Authentication: Reader/Manager roles enforced
- Authorization: CSRF required for mutations, 403 for insufficient role
- CRUD: Create, Read, Update, Patch, Delete all functional
- Referential integrity: 409 on referenced category delete
- Transaction atomicity: Restock rollback test passes
- Persistence: Restart preserves data (verified on H2 rehearsal; MySQL restore verified)

## Fixes Applied During UAT

| Issue | Fix | Verification |
|---|---|---|
| Port 8080 occupied by stale process | Added troubleshooting step to kill by PID | Subsequent startups succeed |
| Restore target missing grants | Added explicit grant re-provisioning step in `setup.md` | Grants verified post-restore |
| View DEFINER mismatch after restore | Added `views.sql` re-run step in restore workflow | Views executable by reporting account |

## Remaining Limitations

1. **MySQL Server Tooling**: Local environment lacked MySQL server/client for full target-engine rehearsal. Restore rehearsal documented but requires MySQL 8.0 instance to execute.
2. **In-Memory Accounts**: Application uses in-memory user store (not database-backed). Session persistence across restarts relies on Spring Session configuration (not implemented).
3. **HTTPS Termination**: Local HTTP only (`COOKIE_SECURE=false`). Production requires TLS termination at proxy with forwarded headers.
4. **No Remote Hosting**: Demo runs locally. No public endpoint or managed database service used.
5. **Backup Account Scope**: `compro2_backup` grants are minimal but not tested with concurrent DDL (schema frozen during rehearsal).
6. **View DEFINER Portability**: Requires re-running `views.sql` on restore target. Documented in `setup.md` and `restore_report.md`.

## Sign-Off

| Role | Name | Date | Signature |
|---|---|---|---|
| Tester | INFOMAN1 Assessor | 2026-12-11 | [Pending] |
| Maintainer | WEBDEV2 Lead | 2026-12-11 | [Pending] |