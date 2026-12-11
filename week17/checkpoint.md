# INFOMAN1 Week 17 — checkpoint (F5 reproducible release & handoff)

## Pins

- INFOMAN1 folder: `week17/` in `mongskie02/infoman1` (branch `main`).
  Moodle link pattern: `https://github.com/mongskie02/infoman1/tree/main/week17`
- Application (INFOMAN1-only identification = `app/` equivalent):
  `C:\Users\Maureen Angelo\finals` = `mongskie02/webdev2`, branch `finals`.
  Tested pin: HEAD `ece0661` **plus uncommitted working-tree changes**
  (`schema-v1.sql` CHECKs+view, `application-h2.properties` demo accounts,
  `pom.xml` h2 plugin profile, `docs/week18/setup.md` note, untracked
  `H2DemoCredentialsTests.java`). The release bundle matches that working
  tree. **Before submission: commit/push `finals` (uat.md F3).**
- Database release: MySQL 8, `compro2_finals`, schema v1 =
  `release/schema.sql` + `seed.sql` + `views.sql` (+ `migrations/001_…` for
  pre-Week-16 DBs). Same object names as the app's `schema-v1.sql`.

## Requirement matrix (actual, Week 17 evidence)

| Requirement | Evidence | Result |
|---|---|---|
| Fresh setup from submitted material only | clean install on disposable MySQL 26.7 | Pass (`evidence/clean-install.txt`) |
| Backup → different empty DB, source untouched | `backup.sql` → `compro2_restore_check` | Pass (`restore_report.md`) |
| Restored rows/report/constraints verified | counts, selected rows, view, 3819/1452/1062 probes | Pass |
| Least-privilege after restore; no secrets | target re-grant + 1142 probes; placeholders only | Pass |
| App↔schema agreement | JAR + `validate` on restored target; health/db UP | Pass |
| UAT 5 scenarios | create/read, update, delete-policy, report, atomic+rollback | Pass (`uat.md`, `evidence/uat-http.txt`) |
| Regression | `mvnw test` 19/19 (H2); `package` BUILD SUCCESS | Pass |

Acceptance checklist: ☑ fresh setup · ☑/restore to different empty DB ·
☑ rows/report/constraints/app verified · ☑ least-privilege, no secrets ·
☑ UAT + limitations describe the actual release. (Checkbox state is the
author's self-assessment from the evidence files, not an assessor grade.)

## Evidence map

- `evidence/clean-install.txt` — bundle install + seed + grants (source)
- `evidence/backup-restore.txt` — dump, import, counts/rows/view/constraints
- `evidence/privilege-probes.txt` — 1142/allowed probes, source + target
- `evidence/uat-http.txt` — packaged app against restored target (U1–U5)
- `evidence/test-run.txt` — Maven 19/19 + package
- `backup.sql` — sanitized dump (regeneration recipe in `setup.md`)

## Draft Week 18 walkthrough outline (record only after pin is pushed)

1. Requirements & frozen scope → 2. ERD/normalization (4 tables, FK/UNIQUE/CHECK)
→ 3. CRUD: create/read/update Week17 UAT Product; category delete-policy 409
→ 4. Joined report: HTTP `search=USB` + SQL view as `compro2_report`
→ 5. Restock success (USB-C Dock 5→10, +1 movement) and forced-failure rollback
→ 6. Least privilege: fresh-session 1142 denials
→ 7. Restore: source/target names, counts + selected row, discriminating
view probe, app-on-target smoke. Exact timestamps/data added at recording.

## Remaining limitations

APP: commit/push `finals` pin (F3) — the only submission blocker.
Product: suppliers read-only; report defined twice (JPQL+view, manual sync);
same-instance restore rehearsal; self-UAT only. No known core defect
(persistence after restart, CRUD, rollback all verified on MySQL).
