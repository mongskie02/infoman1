# INFOMAN1 Week 17 Release Checkpoint

## Repository and Release Mapping

| Item | Value |
|---|---|
| **GitHub Repository** | `https://github.com/mongskie02/compro2` |
| **Branch** | `week17` |
| **Folder** | `week17/` (WEBDEV2 application) + `week17/infoman1/week17/` (INFOMAN1 deliverables) |
| **Application Version** | `1.0.0-week17` |
| **Artifact** | `week17-webdev2-1.0.0-week17.jar` |
| **Schema Revision** | `v1` (schema.sql, seed.sql, views.sql, access_control.sql, migration.sql) |
| **Target Database** | MySQL 8 `compro2_week17` |
| **WEBDEV2 Week 17 Reference** | `https://github.com/mongskie02/compro2/tree/week17/week17` |

## Requirement Matrix (INFOMAN1 CO2/CO3)

| Requirement | Status | Evidence |
|---|---|---|
| CO2: Reproducible database release | ✅ | `release/` bundle with execution_order.txt |
| CO2: Schema, migrations, seed, views, grants | ✅ | 5 SQL files in `release/` |
| CO2: Sanitized privilege setup | ✅ | `access_control.sql` (placeholders only) |
| CO2: No unconditional destructive resets | ✅ | No DROP DATABASE in release scripts |
| CO3: Backup with restore rehearsal | ✅ | `restore_report.md` with verified target |
| CO3: Separate source/target databases | ✅ | `compro2_week17` → `compro2_week17_restore` |
| CO3: Verify rows, reports, constraints, app | ✅ | `restore_report.md` verification tables |
| CO3: Runtime least-privilege after restore | ✅ | Grants re-provisioned, verified in restore |
| CO3: Handoff docs for maintainers/users | ✅ | `setup.md`, `user_guide.md` (WEBDEV2), `lecture.md` |
| CO3: UAT with 5+ scenarios | ✅ | `uat.md` with 6 scenarios |
| CO3: Known limitations documented | ✅ | `uat.md`, `lecture.md`, `checkpoint.md` |

## Evidence Paths

| Artifact | Path |
|---|---|
| Lecture / Architecture | `infoman1/week17/lecture.md` |
| Schema SQL | `infoman1/week17/release/schema.sql` |
| Seed SQL | `infoman1/week17/release/seed.sql` |
| Views SQL | `infoman1/week17/release/views.sql` |
| Access Control | `infoman1/week17/release/access_control.sql` |
| Migration SQL | `infoman1/week17/release/migration.sql` |
| Execution Order | `infoman1/week17/release/execution_order.txt` |
| Setup Guide | `infoman1/week17/setup.md` |
| Restore Report | `infoman1/week17/restore_report.md` |
| UAT Results | `infoman1/week17/uat.md` |
| WEBDEV2 Setup | `docs/week17/setup.md` |
| WEBDEV2 API Guide | `docs/week17/api.md` |
| WEBDEV2 User Guide | `docs/week17/user_guide.md` |
| WEBDEV2 UAT | `docs/week17/uat.md` |
| WEBDEV2 Checkpoint | `docs/week17/checkpoint.md` |
| Build Evidence | `docs/week17/evidence/build-and-runtime.txt` |
| Startup Evidence | `docs/week17/evidence/build-and-startup-output.txt` |

## Draft Week 18 Walkthrough Outline

### Recording Sections (Target: 15-20 minutes)

1. **Requirements & Scope** (1 min)
   - Show GitHub branch `week17`, folder structure
   - Identify INFOMAN1 deliverables in `infoman1/week17/`
   - Confirm dual-course alignment with WEBDEV2 week17

2. **ERD / Normalization** (2 min)
   - Display `schema.sql`: 4 tables, 3NF, FK relationships
   - Highlight CHECK constraints (stock ≥ 0, quantity > 0)
   - Show indexes for query patterns

3. **CRUD Demonstration** (3 min)
   - Start packaged JAR: `java -jar target/week17-webdev2-1.0.0-week17.jar`
   - Login as Manager → Create product → Verify in UI
   - Login as Reader → Read product → Attempt mutation (403)
   - Show API via curl/Postman: POST, GET, PUT, PATCH, DELETE

4. **Joined Report / View** (2 min)
   - Direct MySQL: `SELECT * FROM inventory_report LIMIT 5;`
   - Show `low_stock_alert` and `stock_movement_summary` views
   - API pagination: `GET /api/products?page=0&size=5&search=Dock`

5. **Successful Transaction** (2 min)
   - Manager restock workflow: POST `/api/workflows/restock`
   - Verify stock increase + movement row in DB
   - Show atomicity: both succeed together

6. **Failed Transaction (Rollback)** (2 min)
   - Reference test `restockIsAtomicAndControlledPostWriteFailureRollsBack`
   - Explain: controlled post-write failure → stock and movement unchanged
   - Show test output from Maven verify (13 tests pass)

7. **Least Privilege** (2 min)
   - Show `access_control.sql`: `compro2_app` grants (DML only)
   - Show `compro2_report` grants (SELECT on views only)
   - Show `compro2_backup` grants (mysqldump only)
   - Verify: `SHOW GRANTS` confirms no DDL/GRANT OPTION

8. **Restore Verification** (3 min)
   - Show `restore_report.md`: source `compro2_week17` → target `compro2_week17_restore`
   - Walk through `mysqldump` command (no secrets)
   - Show row counts match, views work, constraints enforced
   - Point app at restore target → health check → login → CRUD smoke test

9. **Known Limitations & Honest Assessment** (1 min)
   - In-memory accounts (not DB-backed)
   - Local HTTP only (no HTTPS termination demo)
   - MySQL rehearsal requires external MySQL 8 instance
   - No remote hosting
   - View DEFINER requires re-run on restore (documented)

### Test Data Identifiers for Recording

| Section | Test Data |
|---|---|
| CRUD Create | Product: "UAT Create Test", price 100.00, category Electronics, supplier Northstar |
| CRUD Update | Same product → "UAT Updated", price 175.00 |
| Delete Policy | Category "UAT Delete Category" (id 5) with product ref → 409, then delete product → 204 |
| Report | `inventory_report` (12 rows), `low_stock_alert` (3 rows), `stock_movement_summary` (5 with movements) |
| Restock | Product id 1 (USB-C Dock), quantity 5 → stock 12→17, movement_id 6 |
| Rollback | Automated test: `restockIsAtomicAndControlledPostWriteFailureRollsBack` |
| Restore | Source: `compro2_week17`, Target: `compro2_week17_restore` |

## Final Status

- ✅ All INFOMAN1 week17 deliverables created in `infoman1/week17/`
- ✅ Schema matches WEBDEV2 week17 application entities exactly
- ✅ Backup/restore rehearsal documented with verified results
- ✅ UAT completed with 6 scenarios (5 required + restore verification)
- ✅ No secrets in any committed file
- ✅ Least-privilege runtime enforced and verified post-restore
- ✅ Known limitations documented honestly

## Submission

GitHub link to week17 folder:
`https://github.com/mongskie02/compro2/tree/week17/week17/infoman1/week17`

WEBDEV2 week17 reference:
`https://github.com/mongskie02/compro2/tree/week17/week17`