# Data Quality Framework — Short Write-up (Demo)

> **Synthetic demo data — not real NHS figures.** This write-up describes
> the approach; every number in it comes from the invented dataset in
> `data/messy_dataset_synthetic.csv`.

## The problem

A service dataset that people rely on for reporting is only as good as
its weakest field. In this demo dataset of 126 rows:

- The same service is written 8 different ways (`Adult`, `adult`,
  `ADULT`, `Adult `, `Paediatric`, `PAEDIATRIC`, …), so a simple count
  by service gives the wrong answer.
- 6 rows are exact duplicates, so totals are overstated.
- Referral codes include values outside the valid list (`XX`, `a1`,
  `A-1`, blank).
- Dates and scores are missing on some rows.

None of this is visible until you check for it — which is the point of
the framework.

## The framework (five checks, run every time data lands)

| # | Check | What it catches | Demo result |
|---|---|---|---|
| 1 | Row count & duplicates | Double-counted records | 126 rows, 120 distinct IDs — 6 duplicates removed |
| 2 | Completeness by field | Missing values | Service 84.1% complete before cleaning |
| 3 | Valid values | Codes/spellings outside the allowed list | Service in 8 spellings; codes outside A1/A2/B1/B2 |
| 4 | Consistency | Same thing written different ways | Canonical service values 26.2% before → 83.3% after |
| 5 | Fully valid rows | Rows usable for reporting without caveats | 18.3% before → 68.3% after |

The SQL for checks 1–5 is in `sql/data_quality_checks.sql`. The
step-by-step cleaning route is in `power_query_steps.md`, and the same
logic in Python is in `scripts/clean_data.py`.

## Three rules the framework follows

1. **Standardise, don't guess.** Fix capitalisation, spacing and code
   formats. Never invent a missing value.
2. **Flag, don't hide.** Rows that cannot be fixed are flagged
   (`needs review`) and reported — 24 of 120 rows in the demo — so the
   data owner can fix them at source.
3. **Measure before and after.** Every clean is reported with the
   before/after numbers in `results.md`, so improvement is evidenced
   rather than claimed.

## What "good" looks like

A good outcome is not 100% on every measure — genuinely missing data
cannot be cleaned into existence. A good outcome is: duplicates removed,
formats standardised, invalid values flagged, and a short report that
tells the data owner exactly which rows need attention and why. In the
demo, the remaining gap after cleaning (about a third of rows not fully
valid) is almost entirely missing service, date or score values — a
collection problem to raise with the service, not a cleaning failure.
