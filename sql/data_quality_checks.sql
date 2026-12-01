-- Data quality checks for the synthetic service dataset.
-- Run these against a table loaded from data/messy_dataset_synthetic.csv
-- (or the clean file) before reporting completion rates.
-- All data is synthetic demo data — not real NHS figures.
-- Dialect: standard SQL (tested logic in SQLite / SQL Server style).

-- 1. Row counts and duplicates -------------------------------------------
-- How many rows, and how many distinct record IDs?
SELECT COUNT(*) AS total_rows,
       COUNT(DISTINCT record_id) AS distinct_record_ids,
       COUNT(*) - COUNT(DISTINCT record_id) AS duplicate_rows
FROM service_records;

-- List the duplicated record IDs
SELECT record_id, COUNT(*) AS occurrences
FROM service_records
GROUP BY record_id
HAVING COUNT(*) > 1
ORDER BY occurrences DESC;

-- 2. Completeness by field -------------------------------------------------
-- Share of rows with a value present in each field.
SELECT
  COUNT(*) AS total_rows,
  ROUND(100.0 * SUM(CASE WHEN service IS NOT NULL AND TRIM(service) <> '' THEN 1 ELSE 0 END) / COUNT(*), 1) AS service_complete_pct,
  ROUND(100.0 * SUM(CASE WHEN referral_code IS NOT NULL AND TRIM(referral_code) <> '' THEN 1 ELSE 0 END) / COUNT(*), 1) AS referral_code_complete_pct,
  ROUND(100.0 * SUM(CASE WHEN date_of_birth IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*), 1) AS date_of_birth_complete_pct,
  ROUND(100.0 * SUM(CASE WHEN completion_score IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*), 1) AS completion_score_complete_pct
FROM service_records;

-- 3. Inconsistent values ----------------------------------------------------
-- Service should only ever be 'Adult' or 'Paediatric'. Anything else
-- (different capitalisation, trailing spaces, blanks) is a data quality issue.
SELECT service, COUNT(*) AS rows_affected
FROM service_records
GROUP BY service
ORDER BY rows_affected DESC;

-- Referral codes should only be A1, A2, B1 or B2.
SELECT referral_code, COUNT(*) AS rows_affected
FROM service_records
WHERE referral_code NOT IN ('A1', 'A2', 'B1', 'B2')
   OR referral_code IS NULL
GROUP BY referral_code
ORDER BY rows_affected DESC;

-- 4. Fully valid rows --------------------------------------------------------
-- A row counts as fully valid only when every field is present, the
-- service is canonical and the referral code is valid.
SELECT COUNT(*) AS fully_valid_rows,
       ROUND(100.0 * COUNT(*) / (SELECT COUNT(*) FROM service_records), 1) AS fully_valid_pct
FROM service_records
WHERE service IN ('Adult', 'Paediatric')
  AND referral_code IN ('A1', 'A2', 'B1', 'B2')
  AND date_of_birth IS NOT NULL
  AND completion_score IS NOT NULL;

-- 5. Completion by service (after standardisation) --------------------------
SELECT service,
       COUNT(*) AS rows_in_service,
       ROUND(100.0 * SUM(CASE WHEN completion_score IS NOT NULL THEN 1 ELSE 0 END) / COUNT(*), 1) AS score_complete_pct
FROM service_records
WHERE service IN ('Adult', 'Paediatric')
GROUP BY service;
