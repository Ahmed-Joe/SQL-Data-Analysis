-- Explorty Data Analysis "EDA"

select *
from layoffs_staging;

select max(total_laid_off), max(percentage_laid_off)
from layoffs_staging;

select *
from layoffs_staging
where percentage_laid_off = 1
order by funds_raised_millions desc;

select company, sum(total_laid_off)
from layoffs_staging
group by company
order by 2 desc;

select min([date]),max([date])
from layoffs_staging;

select industry, sum(total_laid_off)
from layoffs_staging
group by industry
order by 2 desc;

select year([date]),sum(total_laid_off)
from layoffs_staging
group by year([date])
order by 1 desc;

select stage ,sum(total_laid_off)
from layoffs_staging
group by stage
order by 1 desc;

/* 
SUBSTRING ( expression "has to be TEXT" , start [ , length ] )
So to follow up with the course,
we need to convert the date to string type
*/

-- First Method
select month([date]) 'Month'
from layoffs_staging;

-- Second Method
select substring(CAST([date] AS varchar(30)),6,2) 'Month'
from layoffs_staging;

-- Third Method
select substring(CONVERT(varchar(10), [date], 120),6,2) 'Month'
from layoffs_staging;

-- First try
select substring(CAST([date] AS varchar(30)),1,7) 'Month', sum(total_laid_off)
from layoffs_staging
where substring(CAST([date] AS varchar(30)),1,7) is not null
group by substring(CAST([date] AS varchar(30)),1,7)
order by 1 asc;

-- Second try using CTE method
with cte as (
	select substring(CAST([date] AS varchar(30)),1,7) 'Month', total_laid_off
	from layoffs_staging
)
select Month, sum(total_laid_off)
from cte
WHERE Month IS NOT NULL
GROUP BY Month
ORDER BY 1 asc;

/*
in this part there is a slight differnt then MySQL for some reason
we have to put order by out of the CTE
*/
with Rolling_Total AS 
(
select substring(CAST([date] AS varchar(30)),1,7) 'Month', sum(total_laid_off) as total_off
from layoffs_staging
where substring(CAST([date] AS varchar(30)),1,7) is not null
group by substring(CAST([date] AS varchar(30)),1,7)
)
select Month,
total_off,
sum(total_off) over(order by Month) as roling_total
from Rolling_Total
order by 1 asc;

-- in this part we will search for the total lay out per year for each company
Select company, sum(total_laid_off) 'sum of total_laid_off'
from layoffs_staging
group by company
order by 2 desc;

-- what per year for each company
Select 
company
,year([date]) 'Year'
,total_laid_off 'sum of total_laid_off'
from layoffs_staging
order by 1 desc;


select *
from layoffs_staging;

/*
AI Trail
and he did the same in the course
*/
SELECT 
    company,
    YEAR([date]) AS Year,
    SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging
GROUP BY 
    company,
    YEAR([date])
ORDER BY 3 desc;


with Company_Year as
(
SELECT company, YEAR([date]) AS years, SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging
GROUP BY company, YEAR([date])
)
select *, DENSE_RANK() over(partition by years order by total_laid_off desc) Ranking
from Company_Year
where years is not null
order by Ranking asc, years;

/*in the last code we added "order by Ranking asc, years" 
to make things the same as the course*/

/*
This one detect the top 5 total lay off for each year for companies
*/
with Company_Year as
(
SELECT company, YEAR([date]) AS years, SUM(total_laid_off) AS total_laid_off
FROM layoffs_staging
GROUP BY company, YEAR([date])
), Company_Year_Rank as
(select *, DENSE_RANK() over(partition by years order by total_laid_off desc) Ranking
from Company_Year
where years is not null
)
Select *
from Company_Year_Rank
where Ranking <= 5;