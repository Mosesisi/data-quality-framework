"""Clean the synthetic messy dataset.

Reads data/messy_dataset_synthetic.csv and writes data/clean_dataset_synthetic.csv.

Cleaning rules (documented in power_query_steps.md):
  1. Remove exact duplicate rows (same record_id), keeping the first.
  2. Standardise `service`: strip whitespace, title-case, so
     "ADULT", "adult", "Adult " all become "Adult"; same for Paediatric.
     Blank values are NOT invented — they stay blank and are flagged.
  3. Standardise `referral_code`: strip, upper-case, so "a1" -> "A1"
     and "A-1" -> "A1". Codes that are still not in the valid list
     (A1, A2, B1, B2) — e.g. "XX" or blank — are set to
     "UNKNOWN - needs review" and flagged, not guessed.
  4. Trim whitespace on text fields. Blank dates and blank scores are
     left blank and flagged; no values are invented.

Prints a before/after completeness report. All data is synthetic demo
data — not real NHS figures.
Run from the repo root:  python scripts/clean_data.py
"""
import csv
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SRC = ROOT / "data" / "messy_dataset_synthetic.csv"
DST = ROOT / "data" / "clean_dataset_synthetic.csv"

VALID_CODES = {"A1", "A2", "B1", "B2"}
FIELDS = ["service", "referral_code", "date_of_birth", "completion_score"]


def completeness(rows, field):
    done = sum(1 for r in rows if str(r[field]).strip() not in ("", "UNKNOWN - needs review"))
    return done, len(rows), round(100 * done / len(rows), 1) if rows else 0.0


def main():
    with open(SRC, newline="") as f:
        messy = list(csv.DictReader(f))

    before = {fld: completeness(messy, fld) for fld in FIELDS}

    seen, clean, flagged = set(), [], []
    for row in messy:
        rid = row["record_id"]
        if rid in seen:
            continue
        seen.add(rid)
        row = {k: (v.strip() if isinstance(v, str) else v) for k, v in row.items()}
        # service: standardise case, leave blanks blank
        if row["service"]:
            row["service"] = row["service"].strip().title()
        # referral code: standardise, flag invalid ones
        code = row["referral_code"].upper().replace("-", "")
        row["referral_code"] = code if code in VALID_CODES else "UNKNOWN - needs review"
        if row["service"] == "" or row["referral_code"].startswith("UNKNOWN"):
            flagged.append(rid)
        clean.append(row)

    with open(DST, "w", newline="") as f:
        w = csv.DictWriter(f, fieldnames=list(clean[0].keys()))
        w.writeheader()
        w.writerows(clean)

    after = {fld: completeness(clean, fld) for fld in FIELDS}
    print(f"Rows before: {len(messy)}  |  Rows after de-duplication: {len(clean)}")
    print(f"Duplicate rows removed: {len(messy) - len(clean)}")
    print(f"Rows flagged for review (blank service or unknown code): {len(flagged)}")
    print()
    print(f"{'Field':<18}{'Before':<22}{'After':<22}")
    for fld in FIELDS:
        b = before[fld]
        a = after[fld]
        print(f"{fld:<18}{b[0]}/{b[1]} ({b[2]}%){'':<8}{a[0]}/{a[1]} ({a[2]}%)")
    print()
    print(f"Clean file written to: {DST}")


if __name__ == "__main__":
    main()
