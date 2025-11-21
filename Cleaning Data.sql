-- See how the table is look
Select *
from dbo.layoffs;

-- Creating a Back up before any changes
BACKUP DATABASE Layoffs
TO DISK = 'D:\Courses\Data Analysis\Projects\3 - Layoffs\Back_Up\Layoffs_Backup.bak'
WITH FORMAT,
     NAME = 'Layoffs_Backup';

-- Change a column data type
ALTER TABLE dbo.layoffs
ALTER COLUMN percentage_laid_off DECIMAL(10, 2);

/*
Data Cleaning
	1. Remove the duplicates
	2. Standardize the data
	3. Looking for Null or blank Values
	4. Remove any unnecessary columns
*/

-- Creating a table as a back up
SELECT *
INTO layoffs_staging
FROM dbo.layoffs;

SELECT *
from layoffs_staging;

-- This Code works for MySQL
select *,
ROW_NUMBER() over(
partition by company, industry, total_laid_off, percentage_laid_off, [Date]) as row_num
from layoffs_staging;

-- This Code works for SQL Server
-- In SQL Server when we use ROW_NUMBER() we have to use ORDER BY
SELECT *,
ROW_NUMBER() OVER(
  PARTITION BY company, industry, total_laid_off, percentage_laid_off, [Date]
  ORDER BY (SELECT NULL)
) AS row_num
FROM layoffs_staging;

-- now lets find duplacats
With duplicate_cte as 
(
SELECT *,
ROW_NUMBER() OVER(
  PARTITION BY company,[location], industry, total_laid_off, percentage_laid_off, [Date],stage,country,funds_raised_millions
  ORDER BY (SELECT NULL)
) AS row_num
FROM layoffs_staging
)
select *
from duplicate_cte
where row_num > 1;
-- Delete duplacats
With duplicate_cte as 
(
SELECT *,
ROW_NUMBER() OVER(
  PARTITION BY company,[location], industry, total_laid_off, percentage_laid_off, [Date],stage,country,funds_raised_millions
  ORDER BY (SELECT NULL)
) AS row_num
FROM layoffs_staging
)
Delete
from duplicate_cte
where row_num > 1;

-- Standardizing Data
-- 1. Trim any white space in case if it is exist then update the table with the new data
Select company, TRIM(company) Trimmed
from layoffs_staging

Update layoffs_staging
set company = TRIM(company);

select *
from layoffs_staging
where industry like 'Crypto%';

update layoffs_staging
set industry = 'Crypto'
where industry like 'Crypto%';

select distinct country, trim(trailing '.' from country)
from layoffs_staging
order by 1;

update layoffs_staging
set country = trim(trailing '.' from country)
where country like 'United States%'

select [date], format([Date],'dd MMMM yyyy') as new_formate
from layoffs_staging;

-- Publating Industry Data 
select *
from layoffs_staging
where industry = ''
or industry is null;

select *
from layoffs_staging
where company = 'airbnb';

select *
from layoffs_staging
where industry is null
or industry = '';

-- this is part is kinda advanced
select t1.industry, t2.industry
from layoffs_staging t1
join layoffs_staging t2
	on t1.company = t2.company
	and t1.[location] = t2.[location]
where t1.industry is null
and t2.industry is not null;
-- this code only works for MySQL
update layoffs_staging t1
join layoffs_staging t2
	on t1.company = t2.company
set t1.industry = t2.industry
where t1.industry is null
and t2.industry is not null;

-- this one works
UPDATE t1
SET t1.industry = t2.industry
FROM layoffs_staging AS t1
INNER JOIN layoffs_staging AS t2
    ON t1.company = t2.company
WHERE t1.industry IS NULL
  AND t2.industry IS NOT NULL;

-- Delete unnecessary data

select *
from layoffs_staging
where total_laid_off is null
and percentage_laid_off is null;

Delete
from layoffs_staging
where total_laid_off is null
and percentage_laid_off is null;

select *
from layoffs_staging;