/*
-- --------------------------------------------------------------
-- OBJECTIVE
-- --------------------------------------------------------------
 The goal of this analysis is to understand how layoffs are distributed 
 across companies and how those layoffs change over time. 
 These queries help identify:
 • Which companies laid off the most employees overall.
 • How layoffs evolved year by year for each company.
 This information is useful for spotting patterns, comparing companies,
 and understanding the timing of major layoff events.
-------------------------------------------------------------- */

-- 1. Total layoffs by company
SELECT 
    company,
    SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
GROUP BY company
ORDER BY total_laid_off DESC;

-- 2. Total layoffs by company and year
SELECT  
    company,
    YEAR(`date`)             AS years,
    SUM(total_laid_off)      AS total_laid_off
FROM layoffs_staging2
GROUP BY company, YEAR(`date`)
ORDER BY total_laid_off DESC;

/*
-- 1️.Total layoffs by company
 • This query shows which companies had the highest number of layoffs.
 • By summing total_laid_off for each company, we can see who was hit
   the hardest or made the biggest cuts overall.
 • Sorting the results from highest to lowest makes the story clear:
     - The companies at the top had the largest impact on employees.
     - It helps identify major players behind the biggest layoff events.
 • This information is useful for understanding which organizations
   contributed most to the overall layoff trend in the dataset.

-- 2️.Total layoffs by company and year
 • This query breaks layoffs down by company *and* by year.
 • It helps reveal how layoffs changed over time for each company.
 • By adding YEAR(date), the results tell a deeper story:
     - We can see which companies had layoffs in multiple years.
     - We can spot companies that had one big layoff vs. repeated layoffs.
     - It also shows patterns, such as increases during certain years
       (e.g., 2022–2023 tech layoffs).
 • This insight is valuable for understanding long-term trends and
   how different companies responded to different market conditions.
*/