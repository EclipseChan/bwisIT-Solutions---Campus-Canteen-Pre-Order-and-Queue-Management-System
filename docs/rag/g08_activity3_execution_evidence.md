---
id: g08-a3-execution-evidence-2026-12-11
title: G08 Campus Canteen - Activity 3 execution evidence (re-run on 2026-12-11)
project: Campus Canteen Pre-Order and Queue Management System
owner_group: G08
activity: 3
doc_type: execution_evidence
date: 2026-12-11
source_files:
  - evidence/activity-3/EX_A3_01_environment.txt
  - evidence/activity-3/EX_A3_02_setup_migrations_seed.txt
  - evidence/activity-3/EX_A3_03_privilege_verification.txt
  - evidence/activity-3/EX_A3_04_backend_startup.txt
  - evidence/activity-3/EX_A3_05_test_flow.txt
tags: [activity-3, setup, test-flow, privilege-verification, canteen_db, evidence]
---

# G08 Campus Canteen: Activity 3 execution evidence

## Why this evidence was re-run

G08's own Activity 3 run of the Campus Canteen project was logged in the class tracker on 2026-11-04 as "Success", but no evidence link was attached, and the repository folders `evidence/activity-4`, `activity-5` and `activity-6` held no output. The scripts were re-run on 2026-12-11 on Karl Marcos's computer and the terminal output was saved as five text files under `evidence/activity-3/`.

## Environment (EX_A3_01)

Windows 11 Pro, PostgreSQL 18.6 (service `postgresql-x64-18` running), psql 18.6, Java 21.0.13 (Eclipse Adoptium), Maven 3.9.16. Database `canteen_db` on localhost port 5432, logged in as `canteen_admin`.

## Database setup: migrations and seed (EX_A3_02)

The migrations `001_create_tables.sql` to `004_performance_indexes.sql` and the seed `001_sample_data.sql` were run as `canteen_admin`, in the same order as `database/setup.ps1`. Every file finished with psql exit code 0. Because `canteen_db` already existed, the scripts reported "already exists, skipping" notices, which shows they are safe to run again.

Two setup.ps1 steps were not part of this capture because they need the `postgres` superuser password, which was not available to the session: `database/init/001_create_role_and_database.sql` and access-control scripts 03 to 06. Their result is checked in EX_A3_03.

Row counts after setup: student 3, vendor 4, menu_item 11, customer_order 7, order_item 7, queue_entry 7, notification 11.

## Privilege verification (EX_A3_03)

`db-access-control/08-privilege-verification.sql` was run as `canteen_admin`, with psql exit code 0. Results:

- Roles: `canteen_admin`, `canteen_app`, `canteen_app_grp`, `canteen_readonly` and `canteen_readonly_grp` exist. None is a superuser, none can create databases, and none bypasses RLS. Only `canteen_admin` has CREATEROLE.
- Memberships: `canteen_app` is a member of `canteen_app_grp`, and `canteen_readonly` is a member of `canteen_readonly_grp`.
- Database: all three logins can CONNECT to `canteen_db`, and `canteen_app` cannot create schemas.
- Tables: all seven tables are owned by `canteen_admin`. The runtime role has only what the API needs. Every table allows SELECT and INSERT. UPDATE is allowed on customer_order, menu_item, notification, queue_entry and vendor. DELETE is allowed only on menu_item. TRUNCATE is never allowed.
- Read-only role: no full-table SELECT and no writes. It has column-level SELECT on reporting columns only. It cannot read `student.email` or `vendor.email`.
- Sequences: `canteen_app` has USAGE and SELECT on all seven sequences but not UPDATE, so it cannot reset ID counters.

## Backend startup (EX_A3_04)

`scripts/run-backend.ps1` started the Spring Boot API with Java 21.0.13. HikariPool connected to PostgreSQL 18.6, Tomcat started on port 8080, and the application was ready in 4.3 seconds. `GET /api/vendors` returned HTTP 200. While the API was running, `pg_stat_activity` showed 10 connections, all from the `canteen_app` login. The application runs as the least-privilege runtime role, not as the owner or a superuser.

## End-to-end smoke test (EX_A3_05)

`test-flow.ps1` ran against the live API and ended with "All steps ran." (exit code 0). Steps and results:

1. Registered a new vendor (id 5) and a new student (id 10).
2. The vendor added two menu items, Tapsilog at 85.00 and Siomai at 45.50, which appeared in the public menu.
3. The student placed order 1 (2 Tapsilog and 1 Siomai, total 215.50, queue number 3, 0 people ahead) and order 2 (queue number 4, 1 person ahead).
4. The vendor saw both incoming orders and moved order 1 through preparing, ready and completed.
5. The student cancelled order 2, which then had status `cancelled`.
6. Moving order 1 back to pending was rejected with HTTP 409.
7. The student's notifications listed each status change.
8. The vendor sales report showed 2 orders, 1 completed, 1 cancelled, revenue 215.50 and top items Tapsilog (2) and Siomai (1).

Bearer tokens and generated passwords were redacted from the saved output. The test left one new vendor, one new student, two menu items and two orders in `canteen_db`, which is how the script is designed to work.
