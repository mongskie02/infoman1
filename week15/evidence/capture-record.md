# Week 15 evidence capture record

No live MySQL test has been represented as observed evidence. Replace each pending entry only after running the commands in `verification.sql` against an authorized local development server.

Do not include real passwords, password hashes, or credential-bearing connection strings.

## Environment

- MySQL server version:
- Server endpoint:
- Database:
- Application repository path:
- Branch/commit:
- Maintainer identity used:

## Observed results

| Test | Identity and input | Expected | Actual/redacted error | Evidence file |
|---|---|---|---|---|
| Runtime identity and grants | `compro2_app`; `USER()`, `CURRENT_USER()`, `DATABASE()`, `SHOW GRANTS` | Matches `compro2_app`@`localhost`; no DDL/admin grants | Pending | `runtime-account.txt` |
| Runtime application CRUD | Manager REST operations for create/read/update/delete/restock | Allowed and persisted | Pending | `runtime-crud.txt` |
| Runtime DDL denial | `compro2_app`; `CREATE TABLE` probe | Denied (normally ERROR 1142) | Pending | `runtime-ddl-denial.txt` |
| Report identity and grants | `compro2_report`; identity and grant queries | Matches `compro2_report`@`localhost`; view SELECT only | Pending | `report-account.txt` |
| Approved report read | `compro2_report`; `SELECT` inventory report | Rows returned | Pending | `report-view-read.txt` |
| Report base-table read | `compro2_report`; `SELECT` from `products` | Denied (normally ERROR 1142) | Pending | `report-denials.txt` |
| Report base-table write | `compro2_report`; `UPDATE` `products` | Denied (normally ERROR 1142) | Pending | `report-denials.txt` |
| Revoke | Maintainer revokes view SELECT; fresh report session reads view | Read denied | Pending | `report-revoke.txt` |
| Restore | Maintainer restores view SELECT; fresh report session reads view | Read allowed | Pending | `report-restored.txt` |
