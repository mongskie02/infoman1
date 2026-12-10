# INFOMAN1 Week 16 Feature-Complete Checkpoint

## Repository and environment

- Application repository: `mongskie02/compro2`
- Stable application: `C:\Users\Maureen Angelo\finals`
- Branch/worktree used: `finals`
- INFOMAN folder: `C:\Users\Maureen Angelo\week16`
- Database target: `compro2_finals`
- Target engine: MySQL 8; MySQL client/server unavailable in this session
- Executed test engine: H2 2.3.232 with Spring profile `h2`
- MySQL account names: `compro2_app`, `compro2_report`
- Account passwords: never stored in this folder

## Feature-complete checklist

| Area | Requirement | Status |
|---|---|---|
| Product CRUD | Create, list/detail, update/PATCH, delete | Implemented and H2-tested |
| Category CRUD | Create, update, delete with reference guard | Implemented and H2-tested |
| Required/range validation | DTO and controller validation | Implemented and H2-tested |
| Duplicate uniqueness | Category and database unique key | Implemented; H2 conflict tested |
| Foreign keys | Product category/supplier and movement product | Implemented in MySQL schema |
| Joined report | Product/category/supplier report | Implemented and H2-tested |
| Transaction | Restock and post-write rollback | Implemented and H2-tested |
| Runtime privileges | DML-only application account | Template prepared; live capture pending |
| Report privileges | View-only report account | Template prepared; live capture pending |

## Executed evidence

Command: `C:\Users\Maureen Angelo\finals\mvnw.cmd test`

Actual outcome: 19 tests run, 0 failures, 0 errors, 0 skipped. Full summary:
[evidence/test-run.txt](evidence/test-run.txt).

The application tests cover CRUD, validation, missing records, category uniqueness,
reader/manager authorization, report filtering, restock success and post-write rollback.
They are H2 application tests, not MySQL constraint or account evidence.

## Remaining limitations

- The workstation did not expose `mysql` in `PATH`, and no authorized MySQL credentials
  were available. H2 cannot replace required MySQL constraint and privilege verification.
- T10, T13-T16, and T19 require an authorized disposable MySQL database and fresh sessions.
- Live SQL output must be captured and linked into `evidence/` before submission.
- No screenshots or browser recording are claimed as evidence.
