/*
-- --------------------------------------------------------------
-- OBJECTIVE
-- --------------------------------------------------------------
 To understand where layoffs had the biggest impact by comparing:
 • total layoffs by industry
 • total layoffs by country
 • total layoffs by company funding stage

 This helps reveal which sectors, regions, and types of companies
 were affected the most during major layoff periods.
-- --------------------------------------------------------------*/


-- 1. Total layoffs by industry
SELECT 
    industry,
    SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
GROUP BY industry
ORDER BY total_laid_off DESC;

-- 2. Total layoffs by country
SELECT 
    country,
    SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
GROUP BY country
ORDER BY total_laid_off DESC;

-- 3. Total layoffs by funding stage
SELECT 
    stage,
    SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging2
GROUP BY stage
ORDER BY total_laid_off DESC;


/*
-- 1️.Total layoffs by industry
 • This query helps identify which industries experienced the highest 
   overall layoffs.
 • By summing layoffs for each industry, we can see which sectors were 
   impacted the most.
 • Sorting from highest to lowest makes major industries stand out clearly.
 • This is useful for understanding which parts of the economy faced 
   the strongest downturns.

-- 2️.Total layoffs by country
 • This query shows which countries were affected the most by layoffs.
 • Summing layoffs by country allows us to compare national impact.
 • Sorting by highest totals reveals where layoffs were concentrated.
 • This helps explain regional job market conditions and identifies 
   which countries faced the most workforce reductions.

-- 3️.Total layoffs by funding stage
 • This query analyzes layoffs based on a company’s funding stage 
   (e.g., Series A, Series B, Post-IPO, etc.).
 • Summing layoffs across each stage shows which types of companies 
   were most affected—startups, scale-ups, or public companies.
 • Sorting the results helps highlight where the largest workforce cuts 
   occurred.
 • This gives insight into how layoffs differ between early-stage and 
   mature companies.
*/