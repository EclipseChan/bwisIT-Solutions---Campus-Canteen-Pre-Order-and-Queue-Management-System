# 6. Designer review

Section 6 of `G08_Midterm_Report_with_owner_results.docx` (agreed by the group and added to the report on 2026-12-11). It compares group 3's owner entries in the class tracker (Midterm tab, rows G03-INC1 to G03-INC5, columns "Owner's response" and "Owner's finding") with the answer key G08 prepared as designer (flaws G03-F1 to G03-F5 in section 2, tested in section 4). Group 3 attached no evidence files to the tracker, so this review judges their written root cause and fix only.

## Summary

| Incident | Intended root cause (answer key) | Group 3's result | Match |
|---|---|---|---|
| G03-INC1 | `ojt_student` has table-wide UPDATE on `attendance`, `ojt_applications` and `student_requirements` (G03-F1) | Says the student cannot verify hours because only the academic supervisor has `UPDATE (is_verified)`. Marked "Flaw Fixed". | Not matched |
| G03-INC2 | `audit_log` is never written: no triggers, 0 rows, no `updated_at`/`updated_by` columns (G03-F2) | Says restricting the log to no other role is intentional. Marked "Flaw Fixed". | Not matched |
| G03-INC3 | CHECK on `student_requirements.status` does not allow `Verified`, which the app writes (G03-F3) | Changed the app constant to `VERIFIED = "Approved"`. | Matched |
| G03-INC4 | 11 foreign key columns without an index, no maintenance role (VACUUM denied), slow-query logging off (G03-F4) | Response promises a future fix. Finding describes the superuser connection (the G03-F5 cause). | Not matched |
| G03-INC5 | Tables dropped during maintenance; recover from the pre-session backup. Underlying flaw: app connects as `postgres` (G03-F5) | Identified the superuser connection and gave the right prevention. No recovery from the backup described. | Partly matched |

One of five incidents was fully resolved, one partly, and three were not. None of the "Flaw Fixed" entries came with evidence.

## Per incident

**G03-INC1 (privilege problem, Activity 4): not matched.** Group 3's response quotes `GRANT INSERT, UPDATE ON ojt_applications, student_requirements, attendance TO ojt_student`. That statement is the flaw. A table-wide UPDATE covers every column, including `is_verified` and the application status, so the supervisor's column-level grant does not take the right away from the student. In our rolled-back test, `ojt_student` set `is_verified = true` on two attendance rows (UPDATE 2) and set its own application to Approved (UPDATE 1) (evidence: `designer/evidence/flaws.txt`, `a4_access_tests.txt`). The expected fix was to revoke the table-wide UPDATE and grant column-level UPDATE only on the columns a student may change. "Flaw Fixed" is not supported: the grant they quote is unchanged.

**G03-INC2 (logging and auditing): not matched.** Restricting the audit log is reasonable, and we agree a log should not be editable by the people it records. But the incident asks who changed the application and when, and the log cannot answer that because nothing writes to it. It had 0 rows after every workflow in our run, and the database has no triggers. The expected fix was an AFTER INSERT/UPDATE/DELETE trigger that writes to `audit_log` (owned by the table owner, so app roles still cannot edit the log), or at least `updated_at` and `updated_by` columns. The response addresses access to the log, not its contents.

**G03-INC3 (incorrect object or configuration): matched.** Group 3 found the mismatch between the CHECK constraint and the value the app writes. Changing the constant to `Approved` is a valid alternative to adding `Verified` to the CHECK, provided the coordinator's Approve gate uses the same constant. If it still counts rows with status `Verified`, the gate stays blocked. A test that verifies a requirement and then approves the student would confirm both halves.

**G03-INC4 (performance and maintenance): not matched.** The response gives no root cause, and the finding repeats the G03-INC5 explanation (superuser connection). The intended path was: run EXPLAIN on the slow list query, see a sequential scan of about 114 MB on `evaluations`, add indexes on the 11 unindexed foreign key columns, create a maintenance role with ownership or MAINTAIN rights so VACUUM is not denied, and set `log_min_duration_statement` to catch slow queries. The VACUUM "permission denied" symptom pointed to the missing maintenance role, not to the superuser.

**G03-INC5 (backup and recovery): partly matched.** Group 3 named the right underlying flaw and a sound prevention: stop connecting as `postgres`, use the `ojt_*` roles, keep passwords out of the code, and add grants found through "permission denied" errors. The incident itself was a recovery task: restore the emptied attendance and evaluations data and the missing requirements table from the backup taken before the session, without overwriting the tables that were fine. On PostgreSQL 18 this needs a selective `pg_restore` with an explicit restore list so the NOT NULL and other constraints come back (section 4). That part is missing.

## What we would improve in our scenarios

1. **Make each symptom lead to one cause.** Group 3 gave the same root cause for INC4 and INC5. The INC4 brief mixed a slow page with a VACUUM permission error, so it read as a privilege incident. We would split it into a slowness incident with a measurable query time, and a separate maintenance-role check.
2. **Ask for a reproducible check in each brief.** INC1 could ask the owner to confirm, as the student role, whether the attendance row can be changed. A test the owner must run makes a "Flaw Fixed" answer without one easy to spot.
3. **State the question the owner must answer.** INC2 was answered as "who may read the log" instead of "who changed this row". The brief should say that the office needs to identify the person and time from the database.
4. **Separate the recovery from the prevention in INC5.** The brief should ask for the restored row counts as well as the fix, so the restore step cannot be skipped.
5. **Ask for evidence in the tracker.** Most entries were statements of intent ("will release the fix in a future update"). We would ask owners to link the command output that shows the fix working.
