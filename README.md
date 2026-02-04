# SQL Business Analysis - Retail Sales 

## Project Overview

**Project Title**: Retail Sales Analysis  
**Level**: Beginner/Intermediate  
**Database**: `retail_sales ` 

This project is designed to demonstrate SQL skills and techniques typically used by data analysts to explore, clean, and analyze retail sales data. The project involves setting up a retail sales database, performing exploratory data analysis (EDA), and answering specific business questions,  such as RFM, through SQL queries.

## Objectives

1. **Set up a retail sales database**: Create and populate a retail sales database with the provided sales data.
2. **Data Cleaning**: Identify and remove any records with missing or null values.
3. **Exploratory Data Analysis (EDA)**: Perform basic exploratory data analysis to understand the dataset.
4. **Business Analysis**: Use SQL to answer specific business questions and derive insights from the sales data.

## Project Structure

### 1. Database Setup

- **Database Creation**: The project starts by creating a database named `retail_sales`.
- **Table Creation**: A table named `r_s_table` is created to store the sales data. The table structure includes columns for transaction ID, sale date, sale time, customer ID, gender, age, product category, quantity sold, price per unit, cost of goods sold (COGS), and total sale amount.

```sql
USE retail_sales;

CREATE TABLE r_s_table
(
	 transactions_id INT,
	 sale_date DATE,
     sale_time TIME,
	 customer_id INT,
	 gender VARCHAR(10),
     age INT,
	 category VARCHAR(15),
	 quantiy INT,
	 price_per_unit FLOAT,
	 cogs FLOAT,	
	 total_sale FLOAT
);
```

### 2. Data Exploration & Cleaning

- **NULL values**: check for any NULLs in the dataset.
```sql
SELECT
SUM(CASE WHEN transactions_id IS NULL THEN 1 ELSE 0 END) AS n_transactions_id,
SUM(CASE WHEN sale_date IS NULL THEN 1 ELSE 0 END) AS n_sale_date,
SUM(CASE WHEN sale_time IS NULL THEN 1 ELSE 0 END) AS n_sale_time,
SUM(CASE WHEN customer_id IS NULL THEN 1 ELSE 0 END) AS n_customer_id,
SUM(CASE WHEN gender IS NULL THEN 1 ELSE 0 END) AS n_gender,
SUM(CASE WHEN category IS NULL THEN 1 ELSE 0 END) AS n_category,
SUM(CASE WHEN age IS NULL THEN 1 ELSE 0 END) AS n_age,
SUM(CASE WHEN quantiy IS NULL THEN 1 ELSE 0 END) AS n_quantiy,
SUM(CASE WHEN price_per_unit IS NULL THEN 1 ELSE 0 END) AS n_price_per_unit,
SUM(CASE WHEN cogs IS NULL THEN 1 ELSE 0 END) AS n_cogs,
SUM(CASE WHEN total_sale IS NULL THEN 1 ELSE 0 END) AS n_total_sale
FROM r_s_table;
```
- **RESULT**: no columns has NULL values
- **Record Count**: How many sales do we have?
 ```sql
SELECT COUNT(*) as total_sale FROM r_s_table ;
 ```
- **RESULT**: 1987
- **Customer Count**: how many unique customers are in the dataset?
 ```sql
SELECT COUNT(DISTINCT customer_id) FROM r_s_table;
 ```
- **RESULT**: 155
- **Category Count**:  how many categories do we have?
```sql
SELECT count(DISTINCT category) FROM r_s_table;
 ```
- **RESULT**: 3

### 3. Data Analysis & Findings

The following SQL queries were developed to answer specific business questions:

1. **Write a SQL query to retrieve all columns for sales made on '2022-11-05**:
```sql
SELECT *
FROM retail_sales
WHERE sale_date = '2022-11-05';
```

2. **transactions where category = 'Clothing' and quantity sold is > 10 in Nov 2022**:
```sql
SELECT * FROM r_s_table 
WHERE category = 'Clothing' AND quantiy >3 AND (sale_date >= '2022-11-01'AND sale_date <  '2022-12-01');
```
- **RESULT**: 17 transactions

3. **total sale of each category**:
```sql
SELECT SUM(total_sale) AS category_total_sale, COUNT(*) AS category_total_orders, category FROM r_s_table GROUP BY category;
```
- **RESULT**: 286790	Beauty, 309995	Clothing, 311445	Electronics 

4. **avg(age) of people who purchased from the category = 'Beauty' (customer target range)**:
```sql
SELECT AVG(age) FROM r_s_table WHERE category = 'Beauty' ;
```
- **RESULT**: customers who purchase from the Beauty category are around the age of 40.
  
5. **Write a SQL query to find all transactions where the total_sale is greater than 1000.**:
```sql
SELECT * FROM retail_sales WHERE total_sale > 1000
```
- **RESULT**: 306 transactions.
  
6. **how many transaction made in each category by each gender**:
```sql
SELECT category,gender,count(*)
FROM r_s_table
GROUP BY category, gender
ORDER BY count(*);
```
- **RESULT**: most purchases made by female and male customers are from the Clothing category.  Females are more likely to purchase in the Beauty category, whereas males are more likely to purchase from the Electronics category.
  
7. **find avg(total_sales) for each monthr**:
```sql
SELECT ROUND(AVG(total_sale),2) AS avg_total_sale,
       EXTRACT(month FROM sale_date) AS month,
       EXTRACT(year FROM sale_date) AS year 
FROM r_s_table 
GROUP BY month, year 
ORDER BY year,month;
```

8. **which months from each year gives best results revenue-wise?**:
```sql
SELECT month, year, avg_total_sale FROM(

SELECT ROUND(AVG(total_sale),2) AS avg_total_sale, 
	   EXTRACT(month FROM sale_date) AS month, 
       EXTRACT(year FROM sale_date) AS year,
       RANK() OVER(PARTITION BY EXTRACT(YEAR FROM sale_date) ORDER BY AVG(total_sale) DESC) AS ranking
FROM r_s_table 
GROUP BY month, year ) AS t

 WHERE ranking=1;
```
- **RESULT**: for 2023, FEB with total 541. for 2024, JUL with total 535

9. **the top 5 customers based on their total sales**:
```sql
SELECT customer_id, SUM(total_sale) 
FROM r_s_table
GROUP BY customer_id
ORDER BY SUM(total_sale) DESC
LIMIT 5;
```
- **RESULT**: customer 3-> 1 -> 5 -> 2-> 4
  
10. **select number of unique customers that purchased items from each category**:
```sql
SELECT  COUNT(DISTINCT customer_id) as customers, category
FROM r_s_table
GROUP BY category;
```
- **RESULT**:
                141	Beauty
                149	Clothing
                144	Electronics
 11. **select number of unique customers that purchased from ALL categories**:
 ```sql
SELECT COUNT( customer_id) AS num_customers
FROM (
  SELECT customer_id
  FROM r_s_table
  GROUP BY customer_id
  HAVING COUNT(DISTINCT category) = (
    SELECT COUNT(DISTINCT category) FROM r_s_table
  )
) t;
``` 
- **RESULT**: 128 customers.

12. **create a 'shift' system and see the total_sales and total orders in each shift** (shift 1:  before or during 12pm , 2: 1-5pm, 3: after 5pm):
 ```sql
SELECT SUM(total_sale) AS total_sales, 
	   COUNT(*) as total_orders,
	   CASE
			WHEN sale_time <  '12:00:00' THEN  'Morning' -- or EXTRACT(HOUR FROM sale_time)<12
			WHEN sale_time BETWEEN '12:00:00'AND '18:00:00' THEN 'Afternoon'
			ELSE  'Evening'
	   END AS shift
FROM r_s_table
GROUP BY shift;
``` 
- **RESULT**: 256,410	Morning/ 475,940 Evening/ 175,880 Afternoon

## Some Business KPIs
1. **Select the total revenue, COGS, profit, margin**:
 ```sql
SELECT ROUND(SUM(total_sale),2) as revenue,
	   ROUND(SUM(cogs) ,2) as total_cogs,
       ROUND(SUM(total_sale - cogs),2)  as profit,
       ROUND(100* ( (SUM(total_sale))/(SUM(cogs)) ), 2) as margin_percentage
FROM r_s_table;
``` 
**RESULT**: 
- The calculated profit margin (480.7%) is unusually high for retail.
- This indicates that the COGS field likely represents partial costs only.
- The margin should therefore be interpreted as gross margin, not net profit.

2. **AOV and items per transaction**:
 ```sql
SELECT ROUND(AVG(total_sale),2) AS AOV,
	   ROUND(AVG(quantiy),2) AS AVG_QNT
FROM r_s_table;
``` 
**RESULT**: AOV -> 457.09	AVG_QNT -> 2.51

3. **RFM segmentation of customers**:
 ```sql
WITH rfm AS (SELECT customer_id,
			 DATEDIFF((SELECT MAX(sale_date) FROM r_s_table), MAX(sale_date)) AS recency_days,
             COUNT(*) AS frequency,
			 SUM(total_sale) AS monetary
FROM r_s_table
GROUP BY customer_id
ORDER BY customer_id), 
``` 
**RESULT**:
- recency days = how many days since they last bought 
- frequency = how much they purchased 
- monetary = how much they spent overall
  
4. **Use RFM to put customers into segments**:
```sql
WITH rfm AS (SELECT customer_id,
			 DATEDIFF((SELECT MAX(sale_date) FROM r_s_table), MAX(sale_date)) AS recency_days,
             COUNT(*) AS frequency,
			 SUM(total_sale) AS monetary
FROM r_s_table
GROUP BY customer_id
ORDER BY customer_id),
scores AS (
	   SELECT * ,
	   NTILE(4) OVER (ORDER BY recency_days ASC) AS r_score,
       NTILE(4) OVER (ORDER BY frequency DESC) AS f_score,
       NTILE(4) OVER (ORDER BY monetary DESC) AS m_score
FROM rfm)
SELECT CONCAT(r_score,f_score,m_score) AS rfm_segment,
	   COUNT(*) AS no_customers,
       ROUND(AVG(monetary),2) as avg_spent
FROM scores
GROUP BY rfm_segment
ORDER BY no_customers DESC; 
``` 
**RESULT**:
- 444 -> best case (recent, very frequent, high spend)
- 111 -> worst case (old, not frequent, low spend)
- From 444, we had 14 customers, who are considered the 'loyal' customers
- From 212, we have 4 customers who purchase almost regularly, not much in the last days. These can be our potential loyal customers
- From  142, we have a recent customer that had spend so much. They can be motivated by special offers to become regulars.

5. **Use SCORES to see who are our most loyal customers (444)**:
```sql
WITH rfm AS (SELECT customer_id,
			 DATEDIFF((SELECT MAX(sale_date) FROM r_s_table), MAX(sale_date)) AS recency_days,
             COUNT(*) AS frequency,
			 SUM(total_sale) AS monetary
FROM r_s_table
GROUP BY customer_id
ORDER BY customer_id), 
scores AS (
	   SELECT customer_id ,
	   NTILE(4) OVER (ORDER BY recency_days ASC) AS r_score,
       NTILE(4) OVER (ORDER BY frequency DESC) AS f_score,
       NTILE(4) OVER (ORDER BY monetary DESC) AS m_score       
FROM rfm)
SELECT customer_id
FROM scores
WHERE CONCAT(r_score,f_score,m_score)= 444;  
``` 
**RESULT**: customers 126, 136, 10, 153, etc. deserve a gift voucher for their loyalty :)

6. **Get an insight on our loyal customers and create a separate table for them**:
```sql
CREATE TABLE vip_customers AS
WITH rfm AS (SELECT customer_id,
			 DATEDIFF((SELECT MAX(sale_date) FROM r_s_table), MAX(sale_date)) AS recency_days,
             COUNT(*) AS frequency,
			 SUM(total_sale) AS monetary
FROM r_s_table
GROUP BY customer_id
ORDER BY customer_id), 
scores AS (
	   SELECT customer_id ,
	   NTILE(4) OVER (ORDER BY recency_days ASC) AS r_score,
       NTILE(4) OVER (ORDER BY frequency DESC) AS f_score,
       NTILE(4) OVER (ORDER BY monetary DESC) AS m_score       
FROM rfm),
loyal_customers_details AS (
SELECT r.customer_id,
	   MAX(s.gender) AS gender,
       MAX(s.age) AS age,
       r.frequency AS no_orders,
       r.monetary AS total_spent
FROM rfm r
JOIN r_s_table s USING (customer_id)
JOIN scores sc USING (customer_id) 
WHERE sc.r_score = 4 AND sc.f_score = 4 AND sc.m_score = 4
GROUP BY r.customer_id, r.frequency, r.monetary
ORDER BY r.monetary DESC)
SELECT *
FROM loyal_customers_details;

SELECT * from vip_customers;  
```
**RESULT**: Table `vip_customers ` created 

7. General facts on loyal customers
```sql
SELECT COUNT(*) no_of_customers, 
	   gender,
       AVG(age),
       AVG(no_orders)
FROM vip_customers
GROUP BY gender;
```
**RESULT**: 13/14 of the loyal customers are males, with avg age of 57 and avg no. of orders of ~5

8. **How many customers from the VIP customers purchased in each category?**:
```sql
SELECT s.category,
	  COUNT( DISTINCT v.customer_id) AS no_vip_customers
FROM vip_customers v
JOIN r_s_table s USING (customer_id)
GROUP BY s.category ;
```
**RESULT**: the loyal customers are more likely leaning into Electronics purchases



## Findings

- **Electronics and Clothing** are the top-performing categories in terms of total revenue, while Beauty contributes slightly less overall.
- Clothing has the highest number of transactions across both genders.
- **Female** customers are more likely to purchase from the **Beauty** category, whereas **male** customers show a stronger preference for **Electronics**.
- The average order value **(AOV)** is relatively high, indicating that customers often purchase multiple items per transaction.
- Sales performance varies by time of day, with Evening shifts generating the highest total revenue.
- A small group of customers contributes a disproportionately high share of total sales, confirming the presence of high-value customers.


## Reports
- **Customer Segmentation (RFM)** revealed clear behavioral differences between customers, allowing the identification of loyal, at-risk, and potential loyal customers.
- Customers in the **444 RFM segment** are the most valuable: they purchase frequently, recently, and spend the most.
- Customers in mid-range segments (e.g., 212 or 142) represent growth opportunities and can be targeted with promotions or loyalty incentives.
- **VIP customers** tend to **favor Electronics purchases**, suggesting premium or bundled offers in this category could increase revenue.
- **Time-based sales analysis** suggests staffing and marketing efforts should be optimized for **Evening** hours.


## Conclusion

This project demonstrates how SQL can be used to explore, analyze, and extract meaningful insights from retail sales data. By performing exploratory analysis, answering business-driven questions, and applying RFM segmentation, the project highlights practical SQL techniques commonly used in data analysis roles.

The results show how transactional data can support data-driven decision-making related to customer behavior, product performance, and revenue optimization.

## How to Use

1. Create the database and table using the provided SQL scripts.
2. Import or insert the retail sales data into the `r_s_table`.
3. Run the SQL queries section by section to reproduce the analysis.
4. Modify queries to explore additional business questions or test different customer segmentation strategies.

## Credits

This project was inspired by and adapted from SQL learning content by **Zero Analyst** on YouTube.  
The dataset structure and analysis approach were customized and extended for educational purposes.

