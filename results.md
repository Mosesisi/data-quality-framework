# Results — Before vs After Cleaning (Demo)

> **Synthetic demo data — not real NHS figures.** Computed from
> `data/messy_dataset_synthetic.csv` (126 rows) and
> `data/clean_dataset_synthetic.csv` (120 rows after de-duplication),
> using `scripts/clean_data.py`. Reproduce with:
> `python scripts/clean_data.py`.

## Row counts

| | Before | After |
|---|---|---|
| Total rows | 126 | 120 |
| Distinct record IDs | 120 | 120 |
| Duplicate rows removed | — | 6 |
| Rows flagged for review | — | 24 |

## Completeness (field present, % of rows)

| Field | Before | After |
|---|---|---|
| Service | 106/126 (84.1%) | 100/120 (83.3%) |
| Referral code | 123/126 (97.6%) | 116/120 (96.7%) |
| Date of birth | 118/126 (93.7%) | 112/120 (93.3%) |
| Completion score | 114/126 (90.5%) | 108/120 (90.0%) |

Completeness barely moves — and that is honest. Cleaning standardises
formats; it does not invent missing values. The small drops are a
denominator effect: de-duplication removed 6 rows, some of which were
complete. Missing values stay missing and are flagged instead.

## Validity (the real improvement)

| Measure | Before | After |
|---|---|---|
| Service in canonical form (`Adult` / `Paediatric`) | 33/126 (26.2%) | 100/120 (83.3%) |
| Referral code valid (A1, A2, B1, B2) | 115/126 (91.3%) | 116/120 (96.7%) |
| Fully valid rows (canonical service + valid code + date + score) | 23/126 (18.3%) | 82/120 (68.3%) |

## What is still wrong after cleaning, and why

- 20 of 120 rows have a blank service; 8 have a blank date of birth;
  12 have a blank completion score. These are collection gaps, not
  cleaning gaps — the framework flags them for the data owner.
- 4 rows have a referral code of `UNKNOWN - needs review` (the code
  was `XX` or blank and could not be corrected without guessing).

## Service split (after cleaning)

| Service | Rows |
|---|---|
| Adult | 63 |
| Paediatric | 37 |
| (blank — flagged) | 20 |
