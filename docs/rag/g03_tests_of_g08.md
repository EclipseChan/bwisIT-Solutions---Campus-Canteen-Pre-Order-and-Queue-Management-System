---
id: g03-tests-of-g08
title: Group 3 test result for G08 Campus Canteen (Activity 4, Failed)
project: Campus Canteen Pre-Order and Queue Management System
owner_group: G08
tester_group: G03
tester_project: OJT Record Management Application
activities: [4]
doc_type: peer_test_report
date: 2026-11-05
source: 'https://github.com/swvenz/Project-OJT-RMA-System/tree/ACT-4/db-access-control (file "Group 3 - Activity 4 - Master File.md")'
tracker_results: {activity_4: Failed}
tags: [peer-test, g03, activity-4, access-control, blocked]
---

# Group 3's Activity 4 test of G08 Campus Canteen

Group 3 logged Activity 4 on G08's Campus Canteen as "Failed" in the class tracker. Their report is one section of a combined file, "Group 3 - Activity 4 - Master File.md", in the `ACT-4` branch of their repository. It has two sections about Campus Canteen that contradict each other.

## First section: access-control review with passing tests

This section describes G08's access-control plan: `canteen_admin` as database owner for setup and migrations, `canteen_app` (through `canteen_app_grp`) as the Spring Boot runtime, and `canteen_readonly` (through `canteen_readonly_grp`) for reports. It also describes the eight access-control scripts. It lists four tests as PASS:

- `canteen_app` can run `SELECT * FROM customer_order`.
- `canteen_app` gets permission denied (42501) on `DROP TABLE menu_item`.
- `canteen_readonly` can select `vendor_id` and `vendor_name` from `vendor`.
- `canteen_readonly` gets permission denied (42501) on `SELECT * FROM student`.

Its notes say the backend connects only as the non-superuser `canteen_app`, and that column-level SELECT keeps reports away from student data and password hashes.

## Second section: marked BLOCKED, which is the source of "Failed"

The second section says execution was blocked. Running G08's `04-schema-and-table-privileges.sql` failed with `relation "public.student" does not exist`, because the tables had not been created. Group 3 gave this cause: G08's schema is created by "a proprietary PowerShell script (database\setup.ps1) and a Spring Boot / Maven environment", which their PostgreSQL-and-pgAdmin-only test environment could not run. Their recommendation was to provide the schema DDL as raw `.sql` files that do not depend on the application framework.

## G08's assessment of the blocker

The error is real, but the stated cause is not. The Campus Canteen schema is already plain SQL: `database/migrations/001_create_tables.sql` to `004_performance_indexes.sql` create every table and index, and `database/seed/001_sample_data.sql` loads sample data. All of them can be run in psql or pgAdmin without Java, Maven or PowerShell. `setup.ps1` only runs these files in order. The failure came from running access-control script 04 before the migrations. G08's 2026-12-11 Activity 3 re-run shows the same files running cleanly in psql (see g08_activity3_execution_evidence.md).

Follow-up by G08 (2026-12-11): `db-access-control/README.md` now opens with the run order, including plain psql steps for testers who do not use PowerShell, and warns that running script 04 before the migrations gives `relation "public.student" does not exist`.
