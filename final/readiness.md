# INFOMAN1 Week 18 — release-readiness audit (separate ongoing assessment)

Administrative audit only — these points are **not** final-exam rubric points.
Date of audit: 2026-12-11. Status key: Done / Pending-student / Blocked.

## Manifest (this folder)

| Item | Location | Status |
|---|---|---|
| submission.md (repos, branches, video placeholder, chapters, limitations) | `week18/submission.md` | Done (video URL pending) |
| lecture.md (design/normalization/report/ACID/privileges/contribution) | `week18/lecture.md` | Done (student speaks own words in video) |
| setup.md (install/run/smoke/backup/restore) | `week18/setup.md` | Done |
| test_matrix.md + evidence/ | F01–F20; clean-install, backup-restore, privilege-probes, uat-http, test-run, savepoint(+output), revoke-restore | Done (all executed, see files) |
| release/ bundle + backup.sql | schema/seed/views/access_control/migrations/execution-order + sanitized `backup.sql` | Done |
| readiness.md (this file) | `week18/readiness.md` | Done |

## Repository / permission check

- `mongskie02/infoman1`: **Public** — verified signed-out fetch 2026-12-11;
  `week17/` already present on remote. `week18/` becomes reachable after the
  student commits/pushes this folder: `https://github.com/mongskie02/infoman1/tree/main/week18`.
- `mongskie02/webdev2` branch `finals`: **404 signed-out** (private or
  assessor has no access). Local remote `origin/finals` exists, so the branch
  is pushed to *some* access-restricted repo. **Pending-student:** confirm
  assessor access (make public / invite) — otherwise lab-readiness "paths
  accessible" cannot be credited from the assessor side.
- App pin reproducibility: **Blocked until student commits/pushes** the
  `finals` working tree (`ece0661` + changes in `../week17/checkpoint.md`).
  After pushing, re-verify `…/webdev2/tree/finals` loads signed-out (if public)
  and record the commit here.

## Video check

- Recording: **Pending-student.** No URL is claimed yet (honest placeholder in
  `submission.md`); no agent can narrate/upload on the student's behalf.
- Signed-out playback + audio/readability check: **Pending** — student must
  upload unlisted, play signed-out, fill timestamp index, then tick here:

  - [ ] Unlisted URL pasted in `submission.md`
  - [ ] Signed-out playback verified (audio intelligible, code/SQL readable)
  - [ ] Timestamp chapters filled for all 9 segments in `submission.md`
  - [ ] Video covers: identity, ERD/normalization, CRUD×2 + persistence proof,
        negatives, report/view, atomic success + rollback + savepoint,
        least-privilege + revoke/restore, restore verification, individual
        explanation, limitations

## Checklist completeness

- [x] All five milestones mapped in `test_matrix.md` (F01–F20)
- [x] Week 17 fixes incorporated (DEFINER rebind, target re-grant, LOCK TABLES)
- [x] No secrets in `week18/` (placeholders only; grep-verified)
- [ ] `week18/` pushed to GitHub and URL re-fetched signed-out
- [ ] `finals` pin committed/pushed; assessor access to `webdev2` confirmed
- [ ] Video recorded/uploaded/playback-checked; timestamps filled
- [ ] Moodle: submit `week18/` GitHub link + unlisted video URL to both assignments

## Audit totals (readiness only, self-assessed)

- Lecture readiness (50 index + 50 ownership/limitations): index and
  declaration prepared; credit depends on video timestamps matching the
  recording — **not yet auditable** until recording exists.
- Lab readiness (50 paths/files + 50 video/artifacts): files complete and
  `infoman1` public; `webdev2` access + video pending — **not yet auditable**.
