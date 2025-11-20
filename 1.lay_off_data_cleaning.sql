/* ================================================================
   LAYOFFS DATA CLEANING PIPELINE (MySQL)
   Source table  : layoffs
   Staging table : layoffs_staging
   Final table   : layoffs_staging2 (cleaned)
   Steps:
     0) Preview raw data
     1) Create & fill first staging table
     2) Check duplicates
     3) Create second staging table with row_num
     4) Remove duplicates
     5) Clean text fields (company, industry, country)
     6) Fix date format
     7) Handle missing industry values
     8) Remove rows with no layoff info
     9) Drop helper column
================================================================ */

/* ---------------------------------------------------------------
   0. PREVIEW RAW DATA
---------------------------------------------------------------- */

SELECT *
FROM layoffs


/* ---------------------------------------------------------------
   1. CREATE & FILL FIRST STAGING TABLE
   - Keep original table untouched
   - Use layoffs_staging for initial duplicate checks
---------------------------------------------------------------- */

-- (Re)create staging table with same structure as layoffs
DROP TABLE IF EXISTS layoffs_staging;

CREATE TABLE layoffs_staging
LIKE layoffs;

-- Copy all data from original table into staging
INSERT INTO layoffs_staging
SELECT *
FROM layoffs;

-- Quick sanity check
-- SELECT * FROM layoffs_staging LIMIT 20;


/* ---------------------------------------------------------------
   2. CHECK DUPLICATES IN layoffs_staging
   - Use ROW_NUMBER() to mark potential duplicate rows
---------------------------------------------------------------- */

-- Show row_num for each row (for inspection only)
SELECT *,
       ROW_NUMBER() OVER (
           PARTITION BY company,
                        location,
                        industry,
                        total_laid_off,
                        percentage_laid_off,
                        `date`,
                        stage,
                        country,
                        funds_raised_millions
       ) AS row_num
FROM layoffs_staging;

-- Use CTE to see only duplicate rows (row_num > 1)
WITH duplicate_cte AS (
    SELECT *,
           ROW_NUMBER() OVER (
               PARTITION BY company,
                            location,
                            industry,
                            total_laid_off,
                            percentage_laid_off,
                            `date`,
                            stage,
                            country,
                            funds_raised_millions
           ) AS row_num
    FROM layoffs_staging
)
SELECT *
FROM duplicate_cte
WHERE row_num > 1;

-- Example: check specific company
SELECT *
FROM layoffs_staging
WHERE company = 'Casper';

-- NOTE: MySQL does NOT allow DELETE directly from a CTE.
-- So we do not use:
-- WITH duplicate_cte AS (...) DELETE FROM duplicate_cte WHERE row_num > 1;
-- Instead we move to a second staging table with row_num column.


/* ---------------------------------------------------------------
   3. CREATE SECOND STAGING TABLE WITH row_num
   - This table will store data + row_num for actual deletion
---------------------------------------------------------------- */

DROP TABLE IF EXISTS layoffs_staging2;

CREATE TABLE layoffs_staging2 (
  company                TEXT,
  location               TEXT,
  industry               TEXT,
  total_laid_off         INT DEFAULT NULL,
  percentage_laid_off    TEXT,
  `date`                 TEXT,
  stage                  TEXT,
  country                TEXT,
  funds_raised_millions  INT DEFAULT NULL,
  row_num                INT
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4
  COLLATE=utf8mb4_0900_ai_ci;

-- Insert data from layoffs_staging + calculate row_num
INSERT INTO layoffs_staging2
SELECT
    company,
    location,
    industry,
    total_laid_off,
    percentage_laid_off,
    `date`,
    stage,
    country,
    funds_raised_millions,
    ROW_NUMBER() OVER (
        PARTITION BY company,
                     location,
                     industry,
                     total_laid_off,
                     percentage_laid_off,
                     `date`,
                     stage,
                     country,
                     funds_raised_millions
    ) AS row_num
FROM layoffs_staging;


/* ---------------------------------------------------------------
   4. REMOVE DUPLICATE ROWS IN layoffs_staging2
   - Keep row_num = 1, delete row_num > 1
---------------------------------------------------------------- */

-- Check duplicates
SELECT *
FROM layoffs_staging2
WHERE row_num > 1;

-- Delete duplicates
DELETE
FROM layoffs_staging2
WHERE row_num > 1;

-- Confirm duplicates are gone
SELECT *
FROM layoffs_staging2
LIMIT 20;


/* ---------------------------------------------------------------
   5. CLEAN TEXT FIELDS
   5.1 Trim company names
   5.2 Standardize "Crypto" industry
   5.3 Fix country names ("United States.", etc.)
---------------------------------------------------------------- */

-- 5.1 Trim spaces from company name
-- Before/after check
-- SELECT company, TRIM(company) FROM layoffs_staging2;

UPDATE layoffs_staging2
SET company = TRIM(company);

-- 5.2 Standardize "Crypto" industry values
-- Check current values
-- SELECT * FROM layoffs_staging2 WHERE industry LIKE 'Crypto%';

UPDATE layoffs_staging2
SET industry = 'Crypto'
WHERE industry LIKE 'Crypto%';

-- Verify
-- SELECT DISTINCT industry FROM layoffs_staging2 WHERE industry LIKE 'Crypto%';

-- 5.3 Clean up country names, e.g., "United States." -> "United States"
-- Check how they look
-- SELECT DISTINCT country, TRIM(TRAILING '.' FROM country)
-- FROM layoffs_staging2
-- ORDER BY 1;

UPDATE layoffs_staging2
SET country = TRIM(TRAILING '.' FROM country)
WHERE country LIKE 'United States%';


/* ---------------------------------------------------------------
   6. FIX DATE FORMAT
   - Convert from text 'MM/DD/YYYY' to proper DATE type
---------------------------------------------------------------- */

-- Preview conversion
-- SELECT `date`, STR_TO_DATE(`date`, '%m/%d/%Y')
-- FROM layoffs_staging2
-- LIMIT 20;

-- Convert in-place (still TEXT column here)
UPDATE layoffs_staging2
SET `date` = STR_TO_DATE(`date`, '%m/%d/%Y');

-- Change column type from TEXT to DATE
ALTER TABLE layoffs_staging2
MODIFY COLUMN `date` DATE;

-- Check result
-- SELECT * FROM layoffs_staging2 LIMIT 20;


/* ---------------------------------------------------------------
   7. HANDLE MISSING INDUSTRY VALUES
   7.1 Find NULL / empty industries
   7.2 Use other rows with same company/location to fill missing values
---------------------------------------------------------------- */

-- Check rows with no layoff info (for understanding)
SELECT *
FROM layoffs_staging2
WHERE total_laid_off IS NULL
  AND percentage_laid_off IS NULL;

-- Check missing / empty industries
SELECT *
FROM layoffs_staging2
WHERE industry IS NULL OR industry = '';

-- Example company check (you used Bally%)
-- SELECT * FROM layoffs_staging2 WHERE company LIKE 'Bally%';

-- See how we can fill industries using same company + location
SELECT t1.industry AS missing_industry,
       t2.industry AS filled_from
FROM layoffs_staging2 t1
JOIN layoffs_staging2 t2
  ON t1.company = t2.company
 AND t1.location = t2.location
WHERE (t1.industry IS NULL OR t1.industry = '')
  AND t2.industry IS NOT NULL;

-- 7.1 First, turn empty strings into NULL
UPDATE layoffs_staging2
SET industry = NULL
WHERE industry = '';

-- 7.2 Fill NULL industries using other rows (same company)
UPDATE layoffs_staging2 AS t1
JOIN layoffs_staging2 AS t2
  ON t1.company = t2.company
SET t1.industry = t2.industry
WHERE t1.industry IS NULL
  AND t2.industry IS NOT NULL;

-- Check after filling
-- SELECT * FROM layoffs_staging2 WHERE industry IS NULL;


/* ---------------------------------------------------------------
   8. REMOVE ROWS WITH NO LAYOFF INFORMATION
   - If both total_laid_off and percentage_laid_off are NULL,
     the row does not add useful info.
---------------------------------------------------------------- */

-- Preview rows to be deleted
SELECT *
FROM layoffs_staging2
WHERE (total_laid_off IS NULL OR total_laid_off = '')
  AND percentage_laid_off IS NULL;

-- Delete those rows
DELETE
FROM layoffs_staging2
WHERE (total_laid_off IS NULL OR total_laid_off = '')
  AND percentage_laid_off IS NULL;


/* ---------------------------------------------------------------
   9. DROP HELPER COLUMN (row_num)
   - row_num was only for duplicate removal
---------------------------------------------------------------- */

ALTER TABLE layoffs_staging2
DROP COLUMN row_num;

-- Final check of cleaned table
SELECT *
FROM layoffs_staging2
