# Data Quality Framework

A small, reusable framework for checking a service dataset before anyone
reports from it — with the cleaning steps, the SQL checks, and the
before/after numbers, so improvement is evidenced rather than claimed.

> **Synthetic demo data — not real NHS figures.** The dataset is invented
> for demonstration: fictional record IDs and patient references, no real
> people, no real service data.

## The real work behind this demo

In my NHS roles I have redesigned data frameworks and data returns —
including work at Arden & GEM CSU on adult and paediatric data — where
the same field was recorded in different ways by different teams and
reports could not be trusted until the data was checked first. This demo
recreates that problem at small scale, with synthetic data, and shows
the fix.

## What is in this repo

| File | What it is |
|---|---|
| `data/messy_dataset_synthetic.csv` | 126 rows with known quality problems: duplicates, missing values, inconsistent spellings and codes |
| `data/clean_dataset_synthetic.csv` | The same data after cleaning (120 rows) — produced by `scripts/clean_data.py` |
| `scripts/clean_data.py` | Python cleaning script (de-duplicate, standardise, flag) with a before/after report |
| `sql/data_quality_checks.sql` | The five framework checks as SQL |
| `power_query_steps.md` | The same cleaning steps for Power Query Editor (Power BI / Excel) |
| `framework.md` | Short write-up: the five checks, and the three rules the framework follows |
| `results.md` | Before vs after numbers, computed from the synthetic data |

## The five checks

1. Row count & duplicates
2. Completeness by field
3. Valid values (only allowed codes/spellings)
4. Consistency (same thing written different ways)
5. Fully valid rows (usable for reporting without caveats)

## Demo results (synthetic data)

| Measure | Before | After |
|---|---|---|
| Total rows | 126 | 120 (6 duplicates removed) |
| Service in canonical form | 26.2% | 83.3% |
| Referral code valid | 91.3% | 96.7% |
| Fully valid rows | 18.3% | 68.3% |

The remaining gap after cleaning is genuinely missing data — 20 blank
service values, 8 blank dates, 12 blank scores in the clean file. Those
rows are flagged for the data owner (24 rows flagged in total), not
"fixed" by guessing values. See `results.md` for the full breakdown.

## Three rules

1. **Standardise, don't guess.** Fix formats; never invent a missing value.
2. **Flag, don't hide.** Rows that cannot be fixed are reported, not deleted.
3. **Measure before and after.** Every clean ships with its numbers.

Run it yourself:

```bash
python scripts/clean_data.py
```

## Skills demonstrated

- SQL (data quality checks and reporting)
- Power Query / Power BI (data transformation)
- Python (reproducible cleaning)
- Data quality governance: definitions, checks, and reporting

## Licence

MIT — see `LICENSE`.
