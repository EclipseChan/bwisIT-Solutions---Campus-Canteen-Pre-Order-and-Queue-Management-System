---
id: midterm-g02-incidents-on-g08
title: Midterm - Group 2's incidents against G08 Campus Canteen and G08's owner results
project: Campus Canteen Pre-Order and Queue Management System
owner_group: G08
designer_group: G02
doc_type: midterm_flaw_register
date: 2026-11-07
source: 'Copy of [BSIT 3-1] - PROJECT TRACKER, Midterm tab rows 33-38 (docs/collected/FB_G08_midterm_flaw_rows_about_canteen.csv); midterm/owner/G08_Midterm_Report_with_owner_results.docx section 5'
tags: [midterm, flaw-register, incidents, g02, owner-results]
---

# Midterm: Group 2's incidents against G08 Campus Canteen

In the midterm, Group 2 (Park It) was the designer group for G08's Campus Canteen project and wrote five incidents, G2-INC1 to G2-INC5. G08, as owner, investigated each one, fixed the confirmed problems and entered its response in the class tracker. Fixes are in `database/migrations/003_*` and `004_*`, `db-access-control/05` and `07`, `MenuService`, and `db-backup-recovery/canteen/`.

## G2-INC1: backup script fails, no dump written (partly resolved)

Flaw reported by G02: the backup script's default database name is `canteendb`, while the app uses `canteen_db`, so the backup connects to the wrong database. Symptom: the nightly backup exits with code 1 and writes no `.dump` file.

G08's finding: the repository's backup scripts have no default name. With PGDATABASE unset they exit with code 2, so the `canteendb` default was not reproduced. The real gap was that `canteen_db` had no backup script or scheduled job of its own. Fix: `db-backup-recovery/canteen/backup.ps1` reads the database name from `.env`, refuses a target folder inside the repository, deletes partial files, checks the dump with `pg_restore --list` and keeps 14 days of dumps. It runs as a nightly scheduled task at 02:00. Two manual runs printed "Backup OK" (33,500 bytes each), and the scheduled run returned 0.

## G2-INC2: registration fails on the student sequence (not reproduced, hardened)

Flaw reported by G02: the app role can INSERT into `student` but has no sequence rights, so registration fails with "permission denied for sequence student_student_id_seq" (HTTP 500).

G08's finding: after setup, `canteen_app` has USAGE and SELECT on all seven sequences, and registration and orders succeed. The error appears only if script 05 is skipped. Fix: script 05 now ends with a check that stops setup if any public sequence lacks USAGE for `canteen_app_grp`.

## G2-INC3: same menu item listed several times (resolved)

Flaw reported by G02: `menu_item` has no UNIQUE (vendor_id, item_name), so a vendor can create duplicates, which split the sales report rows.

G08's finding: confirmed. Fix: migration 003 moves order lines to the oldest duplicate, deletes the copies and adds `uq_menu_item_vendor_name`. `MenuService` returns HTTP 409 ("This vendor already has a menu item named ...") on create and rename.

## G2-INC4: sales dashboard slow (partly resolved)

Flaw reported by G02: foreign key and query columns on `customer_order` and `order_item` have no indexes. Symptom: reports take over 3,000 ms at 100% CPU between 3 and 5 PM.

G08's finding: confirmed missing indexes, but the 3,000 ms was not reproduced. With 600,002 orders and 2,400,002 order items, the 30-day report ran in about 0.5 s. Fix: migration 004 adds seven indexes and runs ANALYZE. Measured: 1-day vendor report 273 ms to 45 ms, student history 31 ms to 0.05 ms, 30-day top items 583 ms to 511 ms, daily report 503 ms to 461 ms, vendor queue 48 ms to 45 ms.

## G2-INC5: other databases refuse connections after the security script (resolved)

Flaw reported by G02: the security script revokes CONNECT from PUBLIC on every connectable database in the cluster, so other projects and the `postgres` maintenance database refuse ordinary users.

G08's finding: confirmed. Script 07 looped over all databases. Fix: revoke and grant CONNECT only on the target database, and the README now says so. On a scratch cluster, `postgres` and the other databases stayed reachable after the change.
