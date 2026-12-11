---
id: g05-tests-of-g08
title: Group 5 test results for G08 Campus Canteen (Activities 3 to 6)
project: Campus Canteen Pre-Order and Queue Management System
owner_group: G08
tester_group: G05
tester_project: PUP-SPOT (System for Property Ownership Tracker)
activities: [3, 4, 5, 6]
doc_type: peer_test_report
date: 2026-11-06
source: https://github.com/grp05-dba/grp05_lostandfound/tree/main/group-test-results
tracker_results: {activity_3: Some issues, activity_4: Success, activity_5: Some issues, activity_6: Some issues}
tags: [peer-test, g05, activity-3, activity-4, activity-5, activity-6, feedback]
---

# Group 5's tests of G08 Campus Canteen

Group 5 (project PUP-SPOT) tested G08's Campus Canteen repository and saved its reports under `group-test-results/activity-N/grp08-campus-canteen` in its own repository. All tests ran in isolated PostgreSQL clusters on G05's machine, never on G08's database. G05 states that OpenAI Codex ran the procedures and wrote the reports, with validation based on real exit codes and output.

## G05 Activity 3 on G08: Some issues ("Successfully reproduced with documentation issues")

Tested `main` at commit `0c4aaf3` (2026-11-04) on an isolated PostgreSQL 18.6 cluster on port 55434, in database `canteen_activity3_test_20261106`, using Java 21.0.13 and Maven 3.9.16.

What worked: setup, migrations and seed produced the seven tables. `database/setup.ps1` finished with "Done. Database ... is ready." once PostgreSQL's bin folder was on PATH, and re-running it gave no errors. The API started and returned HTTP 200 for `/api/vendors`. All five active sample accounts logged in, and the inactive Waffles vendor was correctly refused with HTTP 401. Role checks rejected wrong-role calls. Menu create, update, availability and delete, order placement, queue numbers, status transitions (a backward move was refused with 409), cancellation, notifications, admin stall on/off and vendor and admin sales reports all worked. `test-flow.ps1` ended with "All steps ran." `mvn test` reported "No tests to run."

Issues G05 reported:
- No PDF progress document in the repository (it was added to the repository later), and the tracker text file said the group number was TBD.
- `setup.ps1 -Psql "<full path>"` rejected a valid full path to `psql.exe` in its own `Get-Command` check. Putting the bin folder on PATH worked. G08 could not reproduce the rejection on PowerShell 5.1, but on 2026-12-11 made the check also accept a direct file path or the bin folder.
- `scripts/run-backend.ps1` needs Maven on PATH and failed with an inaccessible `C:\.m2\repository`. Running `mvn spring-boot:run` directly worked.
- No Maven wrapper is included, and there are no automated test classes. The PowerShell smoke test is the only automated check.
- No payment or transaction table or endpoint exists, and the README does not say payment is out of scope. (The A2 Blueprint does state pay-on-collection, with no payment gateway.)
- At commit `0c4aaf3` the Activity 3 runtime used the owner login `canteen_admin`. The least-privilege roles came later, in Activity 4.
- The root `add_auth_columns.sql` duplicates migration 002.
- The optional React client was not tested.

## G05 Activity 4 on G08: Success

G05 built its own least-privilege design for the Canteen schema in database `canteen_g05_activity4` (PostgreSQL 18.3). 82 database checks passed, covering allowed operations, permission denials (SQLSTATE 42501), database isolation and future-object behaviour. All 26 HTTP checks also passed with the API running as the restricted runtime login: logins, role denials, menu CRUD, order placement, a 404 for another student's or vendor's order, forward status changes, a 409 for a reversal, notifications and sales reports.

Findings about G08's own access-control scripts:
- Script 06 (default privileges) automatically grants the runtime role SELECT, INSERT and UPDATE on every future table. G05 recommends explicit grants in each migration instead.
- `canteen_admin` has CREATEROLE. G05's design used an owner group without cluster-wide role creation.
- Script 07 revoked PUBLIC CONNECT on every database in the cluster, which can affect unrelated applications. This matches G2-INC5, and G08 has since limited script 07 to the target database.
- The runtime login can insert a student row with role `ADMIN` directly, because student INSERT is needed for registration and no column or row policy blocks that value. The API registration does not accept a role field, so this is a service-credential trust boundary. G05 suggests RLS or a guarded routine if database-level protection is required.
- A wrong-role HTTP request returned 401 instead of the expected 403. Access was still denied, but G05 asks for 401 (not logged in) and 403 (forbidden) to be distinguished. Fixed by G08 on 2026-12-11: SecurityConfig now returns 403 for a valid token with the wrong role and 401 only when there is no valid token.

## G05 Activity 5 on G08: Some issues

Run on G05's Activity 4 lab database: PostgreSQL 18.3, 8,542 kB, 7 tables, 7 sequences, 11 indexes, 26 rows.

- Health and roles: the Activity 4 role and ACL policy was intact, with no blockers, deadlocks or wraparound risk.
- Logs: 66 ERROR and 9 FATAL entries, 0 WARNING and 0 PANIC. All came from G05's own deliberate Activity 4 denial tests and isolation checks, not real incidents. Duration logging was off, so slow queries could not be assessed. The abandoned-session counter was 20, with the cause not established.
- Maintenance: ANALYZE and an ordinary VACUUM (ANALYZE) on `customer_order` ran as `canteen_admin` through the owner role, without warnings. Row counts, sequences and ACLs were unchanged afterwards.
- Query plan: the source report query ran as `canteen_app` and used a sequential scan of `customer_order`. After ANALYZE the row estimate improved from 4 to 2, against 2 actual rows. Execution was about 0.4 ms, so no index was justified at that size.

G05's recommendations: watch autovacuum and dead tuples as data grows, enable approved duration and connection logging before diagnosing slowness, correlate the abandoned-session count with app shutdowns, and benchmark date and vendor report access before adding indexes. No FULL VACUUM or forced indexes.

## G05 Activity 6 on G08: Some issues

Backup and recovery were successful, with documented limits. G05 made custom-format backups as `canteen_admin` and checked them with `pg_restore --list`, file size and SHA-256. It restored into `g05_a6_g08_restore` and verified data, schema and access policy against the source. In the recovery simulation, it deleted one test marker row and recovered it into `g05_a6_g08_recovered` from a snapshot that had already been restored and verified. The application reconnected to both restored databases (component, JDBC and HTTP checks), and the source fingerprints and archive checksums were preserved.

Proposed policy: a nightly logical backup with a 24-hour RPO and 60-minute RTO, keeping 7 daily, 4 weekly and 3 monthly backups. G05 notes this suits a demo, but a real food-ordering service would need more frequent backups or WAL archiving with point-in-time recovery, encrypted off-site copies, and regular restore drills.

Limitations G05 recorded:
- The dump and reload moved some enum and array casts without changing their meaning.
- Each restore phase is atomic, but the restore as a whole is not.
- Fresh-cluster role recreation was scripted but not tested.
- The dataset was a small sample.
- The Activity 4 application-authorization limits, such as the runtime ADMIN-insert boundary, are unchanged after a restore.
