-- --------------------------------------------------------------
-- LAYOFF DATA ANALYSIS 
-- --------------------------------------------------------------
-- This project is part of my SQL learning journey.
-- Each query below includes an explanation of why it is helpful
-- and what useful information we get from the output.
-- --------------------------------------------------------------


-- 1. See all cleaned layoff data
SELECT  *
FROM layoffs_staging2;

-- 2. Max total layoff AND max percentage layoff 
SELECT  MAX(total_laid_off)      AS max_total_laid_off
       ,MAX(percentage_laid_off) AS max_percentage_laid_off
FROM layoffs_staging2;

-- 3. Companies that laid off 100% of staff (sorted by funds raised) 
SELECT  *
FROM layoffs_staging2
WHERE percentage_laid_off = 1
ORDER BY funds_raised_millions DESC;

-- 4. Date range of the dataset 
SELECT  MIN(`date`) AS min_date
       ,MAX(`date`) AS max_date
FROM layoffs_staging2;


-- 1️.Viewing the cleaned dataset
/*
• This is the first step before any analysis.
• It lets me see the full cleaned table, including company name,
  industry, location, total layoffs, percentage laid off, dates,
  and funding raised.
• By reviewing everything upfront, I understand what data I have,
  what it looks like, and what insights I can explore next.

-- 2️.Finding the maximum layoffs
• This query shows the most extreme cases in the dataset.
• It reveals the largest number of employees laid off in a single event.
• It also shows the highest percentage of staff laid off by a company.
• The results tell the story clearly:
   - The biggest layoff event was 12,000 employees.
   - Some companies laid off 100% of their workforce.
• This helps me understand the upper limits of impact in the dataset.

-- 3️.Companies that laid off 100% of staff
 • This list helps identify companies that completely shut down or 
   removed their entire workforce.
 • Sorting by funding shows how much money these companies raised 
   before shutting down.
 • The story becomes clear:
     - Even companies with billions in funding (e.g., Britishvolt, Quibi, 
       Deliveroo Australia, Katerra, BlockFi) shut down completely.
• This shows that high funding does not guarantee long-term success.
• It also highlights the volatility of fast-growing companies.

-- 4️.Exploring the layoff timeline
 • This query shows the earliest and latest dates in the dataset.
 • It reveals the time range the data covers.
 • The timeline tells a meaningful story:
     - It starts in March 2020, when COVID-19 began affecting businesses.
     - It goes through 2021 during the tech hiring boom.
     - It continues into 2022–2023 during the major tech layoffs.
 • This helps connect the data to real-world events and trends.

*/
