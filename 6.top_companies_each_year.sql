/*
-- --------------------------------------------------------------
-- OBJECTIVE
-- --------------------------------------------------------------
-- To identify the top 5 companies with the highest layoffs in each year.
-- This helps show which companies were most impacted annually and reveals
-- how the leading contributors to layoffs changed from year to year.
-- --------------------------------------------------------------*/


-- 1. Top 5 companies by layoffs for each year
WITH company_year AS
(
	SELECT  company
	       ,YEAR(`date`)        AS years
	       ,SUM(total_laid_off) AS total_laid_off
	FROM layoffs_staging2
	GROUP BY  company
	         ,years
), company_year_rank AS
(
	SELECT  *
	       ,DENSE_RANK() OVER ( PARTITION BY years ORDER BY  total_laid_off DESC ) AS ranking
	FROM company_year
	WHERE years IS NOT NULL 
)
SELECT  *
FROM company_year_rank
WHERE ranking <= 5
ORDER BY years DESC, ranking ASC; 

/*
-- 1️⃣ Top 5 companies by layoffs for each year
 • This query compares companies within each year to find which ones 
   had the highest number of layoffs.
 • The first CTE creates a table showing each company’s total layoffs 
   per year.
 • The second CTE ranks companies within each year based on how many 
   employees they laid off.
 • Filtering to the top 5 gives a clear view of the biggest contributors 
   to layoffs each year.
 • This helps identify major events such as:
     - companies that repeatedly appear in the top 5,
     - sudden spikes where a company rises to the top,
     - how different years have different dominant companies.
 • The results provide a year-by-year snapshot of which companies had 
   the largest workforce reductions.
*/