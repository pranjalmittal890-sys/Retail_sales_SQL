-- To change the datatype of sales_date and sales_time
ALTER TABLE dbo.Retail_Sales_Analysis
ALTER COLUMN sale_date DATE;

ALTER TABLE dbo.Retail_Sales_Analysis
ALTER COLUMN sale_time TIME(0);

SELECT TOP (1000) [transactions_id]
      ,[sale_date]
      ,[sale_time]
      ,[customer_id]
      ,[gender]
      ,[age]
      ,[category]
      ,[quantiy]
      ,[price_per_unit]
      ,[cogs]
      ,[total_sale]
  FROM [sql_project_1].[dbo].[Retail_Sales_Analysis]

--To get total number of records in the Retail_Sales_Analysis table
SELECT COUNT(*) FROM [dbo].[Retail_Sales_Analysis]

SELECT * FROM [dbo].[Retail_Sales_Analysis]

--To check for NULL values
SELECT * FROM [dbo].[Retail_Sales_Analysis]
WHERE transactions_id IS NULL
OR sale_date IS NULL
OR sale_time IS NULL
OR customer_id IS NULL
OR gender IS NULL
OR category IS NULL
OR age IS NULL
OR quantiy IS NULL
OR price_per_unit IS NULL
OR cogs IS NULL
OR total_sale IS NULL

SELECT * FROM [dbo].[Retail_Sales_Analysis]
WHERE age IS NULL
OR quantiy IS NULL
OR price_per_unit IS NULL
OR cogs IS NULL
OR total_sale IS NULL

--data Cleaning 
DELETE FROM [dbo].[Retail_Sales_Analysis]
WHERE transactions_id IS NULL
OR sale_date IS NULL
OR sale_time IS NULL
OR customer_id IS NULL
OR gender IS NULL
OR category IS NULL
OR age IS NULL
OR quantiy IS NULL
OR price_per_unit IS NULL
OR cogs IS NULL
OR total_sale IS NULL

--Data Exploration
--How many sales we have?
SELECT COUNT(*) AS Total_Sales FROM [dbo].[Retail_Sales_Analysis]

--How many customers we have?
SELECT COUNT(DISTINCT customer_id) AS Total_Customers FROM [dbo].[Retail_Sales_Analysis]

SELECT COUNT(customer_id) AS Total_Customers, customer_id
FROM [dbo].[Retail_Sales_Analysis]
GROUP BY customer_id

SELECT DISTINCT category AS Total_Categories FROM [dbo].[Retail_Sales_Analysis]

--Data Analysis and Business Key problems and answers
-- My Analysis & Findings
-- Q.1 Write a SQL query to retrieve all columns for sales made on '2022-11-05
-- Q.2 Write a SQL query to retrieve all transactions where the category is 'Clothing' and the quantity sold is more than 10 in the month of Nov-2022
-- Q.3 Write a SQL query to calculate the total sales (total_sale) for each category.
-- Q.4 Write a SQL query to find the average age of customers who purchased items from the 'Beauty' category.
-- Q.5 Write a SQL query to find all transactions where the total_sale is greater than 1000.
-- Q.6 Write a SQL query to find the total number of transactions (transaction_id) made by each gender in each category.
-- Q.7 Write a SQL query to calculate the average sale for each month. Find out best selling month in each year
-- Q.8 Write a SQL query to find the top 5 customers based on the highest total sales 
-- Q.9 Write a SQL query to find the number of unique customers who purchased items from each category.
-- Q.10 Write a SQL query to create each shift and number of orders (Example Morning <=12, Afternoon Between 12 & 17, Evening >17)

 -- Q.1 Write a SQL query to retrieve all columns for sales made on '2022-11-05'
 SELECT * 
 FROM [dbo].[Retail_Sales_Analysis]
 WHERE sale_date = '2022-11-05'

 -- Q.2 Write a SQL query to retrieve all transactions where the category is 'Clothing' and the quantity sold is more than 4 in the month of Nov-2022
 SELECT category, SUM(quantiy) AS Total_Quantity
 FROM [dbo].[Retail_Sales_Analysis]
 WHERE category='Clothing'
 GROUP BY category
 
 SELECT *
 FROM [dbo].[Retail_Sales_Analysis]
 WHERE category='Clothing' AND YEAR(sale_date) = 2022 AND MONTH(sale_date) = 11
 AND quantiy>=4
 ORDER BY sale_date 

 -- Q.3 Write a SQL query to calculate the total sales (total_sale) for each category.
 SELECT SUM(total_sale) AS Total_Sales, category,
 COUNT(*) AS Total_Orders   --this will count total number of orders for each category
 FROM [dbo].[Retail_Sales_Analysis]
 GROUP BY category

 -- Q.4 Write a SQL query to find the average age of customers who purchased items from the 'Beauty' category.
SELECT ROUND(AVG(age),2) AS Average_Age
FROM [dbo].[Retail_Sales_Analysis]
WHERE category = 'Beauty'

-- Q.5 Write a SQL query to find all transactions where the total_sale is greater than 1000.
SELECT transactions_id
FROM [dbo].[Retail_Sales_Analysis]
WHERE total_sale > 1000

-- Q.6 Write a SQL query to find the total number of transactions (transaction_id) made by each gender in each category.
SELECT COUNT(transactions_id) AS Total_Transactions, gender, category
FROM [dbo].[Retail_Sales_Analysis]
GROUP BY gender, category
ORDER BY 3 -- this will order the result by category as category is in 3rd position in the select statement
--Total_Transactions DESC

-- Q.7 Write a SQL query to calculate the average sale for each month. Find out best selling month in each year
--write a subquery
SELECT Average_Sale, Sale_Month, Sale_Year FROM (
SELECT ROUND(AVG(total_sale),2) AS Average_Sale, MONTH(sale_date) AS Sale_Month, YEAR(sale_date) AS Sale_Year,
RANK() OVER (PARTITION BY YEAR(sale_date) ORDER BY AVG(total_sale) DESC) AS Sale_Rank
FROM [dbo].[Retail_Sales_Analysis]
GROUP BY MONTH(sale_date), YEAR(sale_date)) AS t1
WHERE Sale_Rank = 1
--ORDER BY 3, 1 DESC -- this will order the result by year and then by average sale in descending order to find the best selling month in each year
--3,2 this will order the result by year and then by month

-- Q.8 Write a SQL query to find the top 5 customers based on the highest total sales 
SELECT TOP(5) customer_id, COUNT(customer_id) AS Total_Customers, SUM(total_sale) AS Total_Sales
FROM [dbo].[Retail_Sales_Analysis]
GROUP BY customer_id
ORDER BY Total_Sales DESC


-- Q.9 Write a SQL query to find the number of unique customers who purchased items from each category.
SELECT COUNT(DISTINCT customer_id) AS Total_Customers, category
FROM [dbo].[Retail_Sales_Analysis]
GROUP BY category

-- Q.10 Write a SQL query to create each shift and number of orders (Example Morning <12, Afternoon Between 12 & 17, Evening >17)
SELECT COUNT(transactions_id) AS Total_Orders,
    CASE
        WHEN sale_time < '12:00:00' THEN 'Morning Shift'
        WHEN sale_time >= '12:00:00' AND sale_time <= '17:00:00' THEN 'Afternoon Shift'
        ELSE 'Evening Shift'
    END AS Shift
FROM [dbo].[Retail_Sales_Analysis]
GROUP BY 
 CASE
        WHEN sale_time < '12:00:00' THEN 'Morning Shift'
        WHEN sale_time >= '12:00:00' AND sale_time <= '17:00:00' THEN 'Afternoon Shift'
        ELSE 'Evening Shift'
    END


--2nd way
WITH Hourly_sale
AS(
    SELECT *,
        CASE
            WHEN sale_time < '12:00:00' THEN 'Morning Shift'
            WHEN sale_time >= '12:00:00' AND sale_time <= '17:00:00' THEN 'Afternoon Shift'
            ELSE 'Evening Shift'
        END AS Shift
    FROM [dbo].[Retail_Sales_Analysis]
   )
SELECT Shift, COUNT(transactions_id) AS Total_Orders
FROM Hourly_sale
GROUP BY Shift