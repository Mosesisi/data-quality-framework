# Power Query Steps — Data Quality Framework (Demo)

> **Synthetic demo data — not real NHS figures.** Dataset:
> `data/messy_dataset_synthetic.csv` (126 rows, including 6 duplicates).

These are the steps to apply in Power Query Editor (Power BI / Excel)
to turn the messy file into the clean file. The same logic is implemented
in Python in `scripts/clean_data.py`, which produced
`data/clean_dataset_synthetic.csv` — use either route; the results match.

## Step 1 — Load and inspect

1. Get Data → Text/CSV → `messy_dataset_synthetic.csv`.
2. Check the column profile: Power Query will show blanks, errors and
   distinct values per column before you change anything.
3. Record the starting position (see `results.md`): 126 rows, 120 distinct
   record IDs, service values in 8 different spellings.

## Step 2 — Remove duplicates

1. Select `record_id` → Home → Remove Rows → Remove Duplicates.
2. 126 rows → 120 rows. Six duplicate rows removed.

## Step 3 — Trim and clean text

1. Select all text columns → Transform → Format → Trim (removes leading
   and trailing spaces — this alone fixes values like `"Adult "` and
   `"Paediatric "`).
2. Select `referral_code` → Transform → Format → UPPERCASE, then
   Replace Values: `"-"` → `""` (so `"A-1"` becomes `"A1"` and `"a1"`
   becomes `"A1"`).

## Step 4 — Standardise the service field

1. Select `service` → Transform → Format → Capitalize Each Word.
   `"ADULT"` → `"Adult"`, `"PAEDIATRIC"` → `"Paediatric"`.
2. Do **not** fill blank service values. A blank means the service was
   not recorded — guessing it would invent data. Blank rows stay blank
   and are flagged for follow-up (see Step 6).

## Step 5 — Flag invalid referral codes

1. Add Column → Conditional Column, `code_status`:
   - If `referral_code` is one of A1, A2, B1, B2 → `"Valid"`
   - Otherwise → `"Needs review"`
2. Replace invalid codes with `"UNKNOWN - needs review"` rather than
   deleting the rows — the record still exists, and someone can fix it
   at source.

## Step 6 — Flag, don't invent

1. Add a `needs_review` flag: `TRUE` when `service` is blank or
   `referral_code` is `"UNKNOWN - needs review"`.
2. In the demo, 24 of the 120 clean rows are flagged. Those rows are
   reported, not hidden, and not "fixed" by guessing values.

## Step 7 — Measure before and after

Run the checks in `sql/data_quality_checks.sql` against the messy file
and then against the clean file. Record both sets of numbers in
`results.md`. The headline demo result: fully valid rows rise from
18.3% to 68.3% — and the remaining gap is genuinely missing data,
which is a collection problem, not a cleaning problem.
