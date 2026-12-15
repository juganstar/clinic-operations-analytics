# Data quality audit — Analyses 07–08

## Scope and evidence

Synthetic clinic operations dataset. Results are taken from the exported PostgreSQL query outputs in `data/processed/`. The SQL is read-only. No source records were deleted or corrected. The two queries cover selected structural and temporal checks, not independent verification of real-world accuracy.

## Results

| Check | Issues found | Assessment |
|---|---:|---|
| 01 - Missing appointment data | 0 | PASS |
| 02 - Duplicate appointment IDs | 0 | PASS |
| 03 - Missing patient reference | 0 | PASS |
| 04 - Missing professional reference | 0 | PASS |
| 05 - Negative appointment fees | 0 | PASS |
| 06 - Invalid appointment duration | 0 | PASS |
| 07 - Invalid appointment dates | 0 | PASS |
| 08 - Invalid appointment status | 0 | PASS |
| 09 - Duplicate reminders per appointment | 0 | PASS |
| 10 - Orphan reminders | 0 | PASS |
| 11 - Invalid reminder status | 0 | PASS |
| 12 - Invalid reminder timing | 0 | PASS |
| 13 - Overlapping completed appointment pairs | 621 | WARNING |

Summary: 12 checks passed, one warning, and no confirmed rule violations among the tested checks. A pass applies only to the specific check executed.

## Overlapping completed appointments

- Completed appointments: 11,202.
- Overlapping pairs for the same professional: 621.
- Distinct completed appointments participating in at least one overlap: 1,139.
- Affected share: 10.17% (1,139 / 11,202).
- Completed appointments not flagged by this test: 10,063.

The overlap test uses scheduled start and planned duration, excludes cancelled, rescheduled and no-show appointments, and does not count touching endpoints as overlaps. A pair is counted once; the distinct appointment count avoids counting the same appointment multiple times. Overlap is a warning rather than proof of invalid duration, actual simultaneous care, or double booking; group sessions, planned versus actual time, and source scheduling rules cannot be verified from these data.

## Reporting decisions

- Retain appointment counts, no-show rates, potential lost revenue and reminder performance as descriptive metrics, subject to their existing limitations.
- Retain original timestamps and planned durations. Label duration-based measures as planned, not observed.
- Do not use planned durations to claim actual lost staff time, utilization or available capacity. Earlier potential lost minutes/hours represent summed scheduled durations, not verified idle time; overlapping slots can affect interpretation.
- Do not delete affected rows from general appointment analyses without evidence of invalidity.
- Investigate source scheduling rules and actual start/end times before introducing utilization or capacity metrics.

## Remaining limitations

No independent billing or provider delivery evidence, actual appointment start/end timestamps, or verification of real-world data accuracy is available. The tested timing checks do not prove that reminders were delivered before appointments. Synthetic patterns cannot establish causal effects. This audit does not constitute a complete data quality certification.
