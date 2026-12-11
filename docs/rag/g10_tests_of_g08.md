---
id: g10-tests-of-g08
title: Group 10 test results for G08 Campus Canteen (Activities 3 to 6)
project: Campus Canteen Pre-Order and Queue Management System
owner_group: G08
tester_group: G10
tester_project: MESA - Order and Reserve
activities: [3, 4, 5, 6]
doc_type: peer_test_report
date: 2026-11-06
source: https://github.com/kathlenmaecallos11-arch/Restaurant-Online-Ordering-Table-Reservation-System/tree/main/group%20testing%20report/group%20Testing
tracker_results: {activity_3: Some issues, activity_4: Some issues, activity_5: Success, activity_6: Some issues}
tags: [peer-test, g10, activity-3, activity-4, activity-5, activity-6, feedback]
---

# Group 10's tests of G08 Campus Canteen

Group 10 (project MESA - Order and Reserve) tested G08's Campus Canteen repository, `main` branch, and logged its results in the class tracker on 2026-11-06. This summary is based on G10's `testing-output.md` files for each activity.

## G10 Activity 3 on G08: Some issues

Issues G10 reported:
1. Missing `.env`: `database/setup.ps1` stopped with "Missing .env. Run: Copy-Item .env.example .env", because the repository ships only `.env.example`.
2. Database not created automatically: connecting as `canteen_admin` failed with `database "canteen_db" does not exist` before the database was created manually.

Results: repository clone Success; role scripts `01-create-roles.sql` and `02-role-memberships.sql` Success; environment setup Some issues; database connection and initialization Failed or Some issues.

G10's feedback: include a `.env` template or clear instructions to copy `.env.example` first, and create the database automatically or document `CREATE DATABASE canteen_db` before the role and schema scripts.

G10's report lists the stack as "PHP / PostgreSQL". The project is actually Spring Boot (Java) with PostgreSQL. Note also that `setup.ps1` does create the database through `database/init/001_create_role_and_database.sql`. The failure G10 saw came from connecting as `canteen_admin` before running `setup.ps1`.

## G10 Activity 4 on G08: Some issues

Issues G10 reported: the sample data script `001_sample_data.sql` requires the migrations to run first, and there are possible risks of duplicate queue numbers and of read-only roles seeing password hashes.

Results: database and schema setup "Success with Issues" (migrations 001 and 002 plus the seed load cleanly in the correct order). Privilege review done statically: the runtime role needs SELECT/INSERT/UPDATE on the seven tables, and the read-only role needs SELECT with password hashes protected.

G10's feedback: prevent duplicate queue numbers, and hide `password_hash` from read-only and reporting roles.

Facts from the G08 repository that answer this feedback: `queue_entry` has a UNIQUE constraint on (queue_number, queue_date) per the A2 design, and the read-only role has column-level SELECT only, with no access to email or password columns (see the G08 Activity 3 privilege verification).

## G10 Activity 5 on G08: Success

Run 2026-11-06 as the `postgres` account. Database `canteen_db` on PostgreSQL 18.6, 8,846 kB, 7 public tables, 3 sessions (1 active, 2 idle).

| Test | Result |
|---|---|
| Identify database, version and accounts | Success |
| Health and activity inspection | Success |
| Log review | Success with scope limitation: logging collector on, log contents not verified |
| ANALYZE | Success, about 253 ms |
| VACUUM (VERBOSE, ANALYZE) public.student | Success, about 79 ms |
| EXPLAIN on `SELECT * FROM student WHERE full_name = 'Maria Santos'` | Success: sequential scan |

G10's recommendations: no immediate action. As follow-up, inspect the other six tables and the actual PostgreSQL logs, because maintenance covered only `public.student`. Keep real terminal output as evidence without exposing credentials.

## G10 Activity 6 on G08: Some issues

Backup: `pg_dump -Fc` produced `canteen_db_activity6.backup` (27,405 bytes, SHA-256 `1F94752EAEFA683AFF69E12554130D8D872C0245EB6A4F46D4CB27B07D36988F`, created 2026-11-04 9:34:58 PM). `pg_restore --list` showed schemas, tables, constraints, indexes and data.

Restore to `canteen_db_restore_test`: checksum verified, object lists, row counts and constraints (primary key, foreign key, unique, check) matched the original. Activity 4 roles were recreated before the restore, and role-based access survived it.

Recovery simulation: after a test record was deleted, the backup was restored into `canteen_db_recovery` and the data matched the expected state.

Issue: `ERROR: permission denied for schema public`. The restored database was owned by `postgres`, and `canteen_admin` lacked schema rights after public access had been revoked. Fixed with `GRANT USAGE, CREATE ON SCHEMA public TO canteen_admin;`.

G10's feedback: check schema ownership and permissions before a restore, automate backups, and run monthly restore drills.
