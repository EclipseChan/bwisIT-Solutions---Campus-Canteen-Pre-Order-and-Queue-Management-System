---
id: tracker-activity-log-g08
title: Class tracker Activity Log - tests of G08 Campus Canteen by other groups
project: Campus Canteen Pre-Order and Queue Management System
owner_group: G08
doc_type: tracker_export
date_range: 2026-11-04 to 2026-11-06
source: 'Copy of [BSIT 3-1] - PROJECT TRACKER, Activity Log tab (docs/collected/FB_G08_activity_log_rows_about_canteen.csv)'
tags: [tracker, activity-log, testing-log, activity-3, activity-4, activity-5, activity-6]
---

# Class tracker: tests of G08 Campus Canteen

The COMP 018 class tracker (BSIT 3-1) has an Activity Log tab where a group adds one row each time it finishes Activity 3, 4, 5 or 6 on a project. These are the 18 rows where the project tested is G08, Campus Canteen Pre-Order and Queue Management System.

## Results by tester group and activity

| Tester | Activity 3 | Activity 4 | Activity 5 | Activity 6 |
|---|---|---|---|---|
| G08 (own run, 2026-11-04) | Success (no evidence link) | - | - | - |
| G02 (Park It) | - | Success | Success | Success |
| G03 (OJT RMA) | - | Failed | - | - |
| G04 (BrewPOS) | - | Success | Success | Success |
| G05 (PUP-SPOT) | Some issues | Success | Some issues | Some issues |
| G10 (MESA) | Some issues | Some issues | Success | Some issues |
| G11 (BoardTrack) | Some issues | Success | - | - |

Totals: 10 Success, 7 Some issues, 1 Failed.

## Where each tester's evidence is

- G02: https://github.com/millerdevera6-glitch/park-it-database (Activities 4 to 6)
- G03: https://github.com/swvenz/Project-OJT-RMA-System/tree/ACT-4/db-access-control (Activity 4, Failed). Details in g03_tests_of_g08.md.
- G04: https://github.com/Nycri/brewpos, folders `access-control`, `activity-5` and `activity-6`
- G05: https://github.com/grp05-dba/grp05_lostandfound, folders `group-test-results/activity-N/grp08-campus-canteen` (the Activity 3 row says only "G08 Activity 3 test report", with no link). Details in g05_tests_of_g08.md.
- G10: https://github.com/kathlenmaecallos11-arch/Restaurant-Online-Ordering-Table-Reservation-System, folders `group testing report/group Testing/Activity-N/g8`. Details in g10_tests_of_g08.md.
- G11: https://github.com/karlrobertc-art/BoardTrack, folders `Group Test/ACT3_bwisIT` and `ACT4_bwisIT`. Details in g11_tests_of_g08.md.

## Notes

The tracker records only a result and a link, not what went wrong. G08's own Activity 3 row has no evidence link. The run was redone on 2026-12-11, with the output in `evidence/activity-3/` (see g08_activity3_execution_evidence.md). G03's Activity 4 "Failed" came from running access-control script 04 before the migrations had created the tables (see g03_tests_of_g08.md). G11's Activity 3 "Some issues" was the 401 instead of 403 response for a wrong-role request (see g11_tests_of_g08.md).
