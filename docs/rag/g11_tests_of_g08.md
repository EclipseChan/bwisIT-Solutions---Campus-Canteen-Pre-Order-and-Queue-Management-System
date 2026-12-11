---
id: g11-tests-of-g08
title: Group 11 test results for G08 Campus Canteen (Activities 3 and 4)
project: Campus Canteen Pre-Order and Queue Management System
owner_group: G08
tester_group: G11
tester_project: BoardTrack Boarding House and Rental Management System
activities: [3, 4]
doc_type: peer_test_report
date: 2026-11-07
source: 'https://github.com/karlrobertc-art/BoardTrack (folder "Group Test", ACT3_bwisIT and ACT4_bwisIT)'
tracker_results: {activity_3: Some issues, activity_4: Success}
tags: [peer-test, g11, activity-3, activity-4, http-status, public-connect]
---

# Group 11's tests of G08 Campus Canteen

Group 11 (project BoardTrack) tested G08's Campus Canteen on 2026-11-07. They used Windows PowerShell 5.1, Java 21.0.13, Maven and PostgreSQL 18.6, in a separate test database named `canteen_g8_test`.

## G11 Activity 3 on G08: "Some issues" in the tracker, "Passed" in the report

Database setup, sample data, backend startup on port 8080, API responses and role-based access all worked for the student, vendor and administrator accounts. Restricted routes and unauthenticated requests were denied, and an inactive vendor could not log in. A vendor activation test changed the public vendor count from 4 to 3 and back to 4 when Stall 5 was switched off and on again.

The only issue: an authenticated user calling a route for another role gets `401 Unauthorized`. Access is correctly denied, but `403 Forbidden` would say more precisely that the user is logged in and lacks permission. Group 5 reported the same thing in its Activity 4 test. Fixed by G08 on 2026-12-11: SecurityConfig now returns 403 for a valid token with the wrong role and 401 only when there is no valid token.

## G11 Activity 4 on G08: Success, with one environment limitation

`08-privilege-verification.sql` finished with exit code 0, confirming:
- Neither the runtime nor the read-only role is a superuser or can create databases or roles.
- The runtime role can read and insert in all seven tables.
- The runtime role can update only customer_order, menu_item, notification, queue_entry and vendor, and can delete only from menu_item.
- The runtime role has sequence USAGE and SELECT.
- The read-only role has column-level SELECT on reporting columns only, with no access to `student`.
- Neither role can create objects in the public schema.

All twelve access tests passed:
- Allowed as expected: runtime menu read, order insert and order update (rolled back), and read-only reporting queries.
- Denied as expected: read-only INSERT, UPDATE, DELETE and TRUNCATE, read-only access to `student`, runtime DELETE on `student`, runtime access to `pg_authid`, and runtime CREATE DATABASE.

Environment limitation: `canteen_app` could connect to the unrelated `postgres` maintenance database, through PostgreSQL's default PUBLIC CONNECT. Group 11 chose not to run script 07 (security restrictions) because, at that time, it revoked CONNECT across every database in the cluster and would have affected other projects. This is the same problem as midterm incident G2-INC5. G08 has since limited script 07 to the target database only.
