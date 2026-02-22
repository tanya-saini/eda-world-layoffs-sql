-- SQL Project - Data Cleaning
-- https://www.kaggle.com/datasets/swaptr/layoffs-2022
USE world_layoffs;
SELECT * FROM layoff;

-- first thing we want to do is create a staging table. 
-- This is the one we will work in and clean the data. We want a table with the raw data in case something happens
CREATE TABLE world_layoffs.layoff_staging 
LIKE world_layoffs.layoff;

INSERT layoff_staging 
SELECT * FROM world_layoffs.layoff;

-- now when we are data cleaning we usually follow a few steps
-- 1. check for duplicates and remove any
-- 2. standardize data and fix errors
-- 3. Look at null values and see what 
-- 4. remove any columns and rows that are not necessary - few ways
-- ---------------------------------------------------------------------------------------------------
-- 1. Remove Duplicates

# First let's check for duplicates
SELECT *
FROM world_layoffs.layoff_staging;

SELECT *FROM (
	SELECT company, industry, total_laid_off,`date`,
		ROW_NUMBER() OVER 
		(PARTITION BY company, industry, total_laid_off,`date`) AS row_num
	FROM world_layoffs.layoff_staging) duplicates
WHERE row_num > 1;
    
-- let's just look at oda to confirm
SELECT *
FROM world_layoffs.layoff_staging
WHERE company = 'Oda';
-- it looks like these are all legitimate entries and shouldn't be deleted. We need to really look at every single row to be accurate

-- these are our real duplicates 
SELECT *
FROM (SELECT company, location, industry, total_laid_off,percentage_laid_off,`date`, stage, country, funds_raised_millions,
		ROW_NUMBER() OVER (
		PARTITION BY company, location, industry, total_laid_off,percentage_laid_off,`date`, stage, country, funds_raised_millions) AS row_num
	FROM world_layoffs.layoff_staging) duplicates
WHERE row_num > 1;

-- these are the ones we want to delete where the row number is > 1 

WITH DELETE_CTE AS (
	SELECT company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions, 
    ROW_NUMBER() OVER (PARTITION BY company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions) AS row_num
	FROM world_layoffs.layoff_staging
)
DELETE FROM world_layoffs.layoff_staging
WHERE (company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions, row_num) IN (
	SELECT company, location, industry, total_laid_off, percentage_laid_off, `date`, stage, country, funds_raised_millions, row_num
	FROM DELETE_CTE
) AND row_num > 1;

-- above query may delete duplicates as well as the authentic data. so be careful.
-- one solution, Is to create a new column and add those row numbers in. Then delete where row numbers are over 2, then delete that column

ALTER TABLE world_layoffs.layoff_staging ADD row_num INT;

SELECT *
FROM world_layoffs.layoff_staging;

CREATE TABLE `world_layoffs`.`layoffs_staging2` (
`company` text,
`location`text,
`industry`text,
`total_laid_off` INT,
`percentage_laid_off` text,
`date` text,
`stage`text,
`country` text,
`funds_raised_millions` int,
row_num INT
);

INSERT INTO `world_layoffs`.`layoffs_staging2`
(`company`,
`location`,
`industry`,
`total_laid_off`,
`percentage_laid_off`,
`date`,
`stage`,
`country`,
`funds_raised_millions`,
`row_num`)
SELECT `company`,
`location`,
`industry`,
`total_laid_off`,
`percentage_laid_off`,
`date`,
`stage`,
`country`,
`funds_raised_millions`,
		ROW_NUMBER() OVER (
		PARTITION BY company, location, industry, total_laid_off,percentage_laid_off,`date`, stage, country, funds_raised_millions) AS row_num
	FROM world_layoffs.layoff_staging;

-- now that we have this we can delete rows were row_num is greater than 2

DELETE FROM layoff_staging2
WHERE row_num >= 2;
-- ---------------------------------------------------------------------------------------------------------------------------------------------------------
-- 2. standardize data and fix errors
UPDATE layoff_staging2 SET company=TRIM(company);

-- if we look at industry it looks like we have some null and empty rows as well as some repeatitive column values(Crypto, Crypto Currency)
SELECT * FROM layoff_staging2 WHERE industry LIKE 'Crypto%';

UPDATE layoff_staging2 SET industry='Crypto'
WHERE industry LIKE 'Crypto%';

-- in the country column United States/United States. are treated as 2 distinct values. we need to fix it.
SELECT DISTINCT COUNTRY FROM layoff_staging2  ORDER BY 1;

UPDATE layoff_staging2 SET country='United States' 
WHERE country='United States.'; 

-- for time-based analysis we need to convert `date` column from text into datetime datatype.
SELECT `date`,STR_TO_DATE(`date`,'%m/%d/%Y')  FROM layoff_staging2;

UPDATE layoff_staging2 SET `date`=STR_TO_DATE(`date`,'%m/%d/%Y'); -- but still dtype=text

ALTER TABLE layoff_staging2 MODIFY COLUMN `date` DATE;
-- -----------------------------------------------------------------------------------------------------------------------
 -- 3. Look at null values and see what 
 SELECT * FROM layoff_staging2 WHERE total_laid_off IS NULL 
 AND percentage_laid_off IS NULL;

SELECT * FROM layoff_staging2 WHERE industry IS NULL OR 
industry = ' ';

SELECT * FROM layoff_staging2 WHERE company = 'Airbnb';

-- it looks like airbnb is a travel, but this one just isn't populated.
-- I'm sure it's the same for the others. What we can do is
-- write a query that if there is another row with the same company name, it will update it to the non-null industry values
-- makes it easy so if there were thousands we wouldn't have to manually check them all(USING JOIN).

UPDATE layoff_staging2 SET industry = NULL 
WHERE industry=' ';

SELECT * FROM layoff_staging2 T1
JOIN layoff_staging2 T2 ON
T1.company=T2.company
AND T1.location=T2.location
WHERE T1.industry IS NULL 
AND T2.industry IS NOT NULL ;

UPDATE layoff_staging2 T1
JOIN layoff_staging2 T2 ON
T1.company=T2.company
AND T1.location=T2.location SET T1.industry=T2.industry
WHERE T1.industry IS NULL 
AND T2.industry IS NOT NULL ;

SELECT * FROM layoff_staging2 ;
-- ----------------------------------------------------------------------------------------
-- 4. remove any columns and rows we need to
-- out of 2356 rows around 361 records have percentage_laid_off IS NULL and total_laid_off IS NULL
SELECT count(*)
FROM layoff_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

DELETE FROM layoff_staging2
WHERE total_laid_off IS NULL
AND percentage_laid_off IS NULL;

ALTER TABLE layoff_staging2 
DROP COLUMN row_num;

SELECT * FROM layoff_staging2 ;
-- -----------------------------------------------------------------------------------------------------
-- Exploratory Data Analysis

SELECT  * FROM layoff_staging2 
WHERE percentage_laid_off=1 
ORDER BY total_laid_off desc; 

SELECT  industry,SUM(total_laid_off) 
FROM layoff_staging2 
GROUP BY industry
ORDER BY 2 DESC; 

-- layoffs records from march 2020 to march 2023 .
SELECT MIN(`date`),MAX(`date`) FROM layoff_staging2;

-- max layoffs in US (around 256559)
SELECT country,SUM(total_laid_off) FROM layoff_staging2
GROUP  BY country 
ORDER BY 2 DESC;

-- AVG(percentage_laid_off) = 0.25
SELECT AVG(percentage_laid_off) FROM
 layoff_staging2 WHERE percentage_laid_off IS NOT NULL;


-- highest laid offs in year 2022(around 160661)
SELECT YEAR(`date`),SUM(total_laid_off)
FROM layoff_staging2
GROUP BY YEAR(`date`)
ORDER BY 2 DESC;

-- monthly laidoffs from 2020-2023
SELECT SUBSTRING(`date`,1,7) AS `year_month`,SUM(total_laid_off) 
OVER(PARTITION BY YEAR(`date`),MONTHNAME(`date`) order by MONTH(`date`)) AS monthly_laid
FROM layoff_staging2
WHERE SUBSTRING(`date`,1,7) IS NOT NULL
GROUP BY SUBSTRING(`date`,1,7)
ORDER BY 1 ASC;

-- rolling total of laidoffs 
WITH CTE AS(
SELECT SUBSTRING(`date`,1,7) AS `year_month`,SUM(total_laid_off) AS monthly_laid
FROM layoff_staging2
WHERE SUBSTRING(`date`,1,7) IS NOT NULL
GROUP BY `year_month`
ORDER BY 1 ASC) 
SELECT * , SUM(monthly_laid) OVER(ORDER BY `year_month`) AS rolling_total
FROM CTE; 

-- company wise yearly laid_off, ranking and finding top5 companies to have laidoff in each year.
WITH company_year (company,`year`,total_laid_off) AS(
SELECT company,YEAR(`date`) `year`,SUM(total_laid_off) total_laid_off
FROM layoff_staging2
GROUP BY company,YEAR(`date`)
) , 
top5_company_laidoffs AS(
SELECT *, DENSE_RANK() OVER(PARTITION BY `year` ORDER BY total_laid_off DESC) RNK
FROM company_year 
WHERE `year` IS NOT NULL
) 
SELECT *
FROM top5_company_laidoffs 
WHERE `year` IS NOT NULL AND RNK <=5;

-- max laidoffs occured in consumer domain industry
SELECT industry,industry_wise_laidoff FROM 
(SELECT *, SUM(total_laid_off) OVER(PARTITION BY industry) AS industry_wise_laidoff 
FROM layoff_staging2
WHERE stage='POST-IPO' AND industry IS NOT NULL AND total_laid_off IS NOT NULL) T
GROUP BY industry
ORDER BY 
industry_wise_laidoff DESC;

-- top3 companies having max laidoff in each industry
WITH CTE1 AS(
SELECT *, SUM(total_laid_off) OVER(PARTITION BY industry,company) AS industry_wise_laidoff 
FROM layoff_staging2
WHERE stage='POST-IPO' AND industry IS NOT NULL AND total_laid_off IS NOT NULL), 
CTE2 AS( 
SELECT industry,company , industry_wise_laidoff,
DENSE_RANK() OVER(PARTITION BY industry ORDER BY industry_wise_laidoff DESC) AS RNK
FROM CTE1
GROUP BY industry,company
ORDER BY  industry_wise_laidoff DESC) 
SELECT * FROM CTE2 WHERE RNK<=3
ORDER BY industry;
















