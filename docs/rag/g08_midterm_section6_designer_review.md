---
id: g08-midterm-section6-designer-review
title: G08 midterm section 6 - designer review of Group 3's owner results
project: OJT Record Management Application (owner G03)
designer_group: G08
owner_group: G03
doc_type: midterm_designer_review
status: final
date: 2026-12-11
source_files:
  - midterm/owner/section6_designer_review.md
  - midterm/designer/flaw_register_rows.tsv
  - docs/collected (class tracker, Midterm tab rows G03-INC1 to G03-INC5)
tags: [midterm, designer-review, g03, ojt, incidents, section-6]
---

# G08 midterm section 6: designer review of Group 3's results

In the midterm, G08 was the designer group for Group 3's OJT Record Management Application and wrote five incidents, G03-INC1 to G03-INC5, based on flaws G03-F1 to G03-F5. Group 3, as owner, entered its responses and findings in the class tracker (Midterm tab). This section compares those entries with G08's answer key. Group 3 attached no evidence files, so only the written root cause and fix are judged.

## Overall result

One incident was matched (INC3), one partly matched (INC5) and three were not matched (INC1, INC2, INC4). None of the "Flaw Fixed" claims came with evidence.

## G03-INC1 (student role can approve and verify its own records): not matched

Answer key: `ojt_student` has table-wide UPDATE on `attendance`, `ojt_applications` and `student_requirements`. In a rolled-back test the student role set `is_verified = true` on two attendance rows and approved its own application. Group 3 replied that only the academic supervisor has `UPDATE (is_verified)`, so students cannot verify hours, and marked it "Flaw Fixed". That is incorrect: a table-wide UPDATE covers every column, so the supervisor's column grant does not limit the student. The grant they quoted is the flaw itself. Expected fix: revoke the table-wide UPDATE and grant column-level UPDATE only on the columns a student may edit.

## G03-INC2 (cannot tell who changed an application): not matched

Answer key: `audit_log` has 0 rows because no trigger writes to it, and the tables have no `updated_at` or `updated_by` columns. Group 3 replied that limiting the log to no other role is intentional. Keeping the log tamper-proof is fine, but the log is never written, so it still cannot say who changed a row or when. Expected fix: an audit trigger owned by the table owner that writes each change to `audit_log`, or at least `updated_at` and `updated_by` columns.

## G03-INC3 (Verify selected fails, approval blocked): matched

Answer key: the CHECK on `student_requirements.status` does not allow `Verified`, which the app writes. Group 3 changed the app constant to `VERIFIED = "Approved"`. That is a valid fix, provided the coordinator's Approve gate uses the same constant. A test that verifies and then approves a student would confirm it.

## G03-INC4 (slow pages after bulk import, VACUUM denied): not matched

Answer key: 11 foreign key columns have no index, so there was a 114 MB sequential scan on evaluations at about 800,000 rows. There is no maintenance role, so the admin's VACUUM is denied, and `log_min_duration_statement` is off. Group 3's response promises a future fix, and its finding repeats the superuser-connection cause from INC5. Expected path: EXPLAIN the slow query, add the foreign key indexes, give a maintenance role ownership or MAINTAIN rights, and turn on slow-query logging.

## G03-INC5 (tables emptied or missing after maintenance): partly matched

Answer key: the app connects as the `postgres` superuser, so one bad statement can drop or truncate tables. The incident required recovering the lost data from the pre-session backup with a selective `pg_restore` and an explicit restore list (needed on PostgreSQL 18 to bring back NOT NULL and other constraints). Group 3 correctly identified the superuser connection and proposed the right prevention (connect as the matching `ojt_*` role, keep passwords outside the code), but did not describe the recovery.

## Improvements G08 would make to its incident designs

1. Make each symptom lead to one cause. INC4 combined slowness with a VACUUM permission error and was answered as a privilege problem.
2. Put a check the owner must run into each brief, for example confirming as `ojt_student` whether an attendance row can be changed.
3. State the question the owner must answer. INC2 should require identifying who changed the row and when.
4. Ask for both recovery and prevention in INC5, including the restored row counts.
5. Ask owners to link command output in the tracker as proof of a fix, instead of a statement of intent.
