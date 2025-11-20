/*
-- --------------------------------------------------------------
-- OBJECTIVE
-- --------------------------------------------------------------
-- To understand how layoffs changed over time by analyzing:
-- • total layoffs by year
-- • total layoffs by month
-- • rolling (cumulative) layoffs month-by-month
--
-- This helps reveal overall trends, identify peak layoff periods,
-- and understand how the impact built up throughout the timeline.
-- --------------------------------------------------------------*/


-- 1. Total layoffs by year
SELECT  YEAR(`date`)        AS years
       ,SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
GROUP BY  years
ORDER BY  years DESC;

-- 2. Total layoffs by month (YYYY-MM)
SELECT  SUBSTRING(`date`,1,7) AS `month`
       ,SUM(total_laid_off)   AS total_laid_off
FROM layoffs_staging2
WHERE SUBSTRING(`date`, 1, 7) IS NOT NULL
GROUP BY  `month`
ORDER BY  `month` ASC;

-- 3. Rolling total layoffs by month
WITH row_total AS
(
	SELECT  SUBSTRING(`date`,1,7) AS `month`
	       ,SUM(total_laid_off)   AS total_off
	FROM layoffs_staging2
	WHERE SUBSTRING(`date`, 1, 7) IS NOT NULL
	GROUP BY  `month`
	ORDER BY  `month` ASC
)
SELECT  `month`
       ,total_off
       ,SUM(total_off) OVER (ORDER BY  `month`)                                  AS rolling_total
       ,ROW_NUMBER() OVER (PARTITION BY SUBSTRING(`month`,1,4) ORDER BY `month`) AS row_in_year
FROM row_total;


/*
-- 1️.Total layoffs by year
 • This query summarizes how many employees were laid off in each year.
 • It helps show the overall layoff volume year by year.
 • By looking at the total layoffs per year, we can spot:
     - which year had the highest layoffs,
     - how layoffs increased or decreased over time.
 • This is useful for understanding the big picture of layoff trends.

-- 2️.Total layoffs by month (YYYY-MM)
 • This query goes one level deeper by looking at layoffs per month.
 • Using the format YYYY-MM gives a clear time-series view.
 • It helps identify:
     - specific months with unusually high layoffs,
     - patterns such as peaks around certain periods.
 • This is helpful when visualizing layoffs on a monthly chart.

-- 3️.Rolling total layoffs by month
 • This query builds on the monthly totals and adds a rolling (cumulative)
   sum over time.
 • For each month, it shows:
     - the layoffs in that month,
     - the total layoffs from the start of the dataset up to that month.
 • This tells the story of how the impact of layoffs grows over time,
   month by month.
 • The additional column `row_in_year` numbers the months within each year,
   which is useful if we want to compare the position of each month in
   its year (e.g., first, second, third month of that year).
 • This type of query is very useful for trend analysis and for creating
   cumulative line charts.
*/