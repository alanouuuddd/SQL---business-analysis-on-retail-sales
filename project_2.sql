USE retail_sales;

-- step 1: create table
DROP TABLE IF EXISTS r_s_table;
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

-- step 2: import data from C:\Users\alano\Downloads\SQL - Retail Sales Analysis_utf .csv

-- step 2: check data imported from ("C:\Users\alano\Downloads\SQL - Retail Sales Analysis_utf .csv")
SELECT COUNT(*) FROM r_s_table;

-- step 3: CHECK FOR NULLs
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
-- RESULT: no columns has NULL values

-- how many sales do we have?
SELECT COUNT(*) as total_sale FROM r_s_table ;
-- RESULT: 1987

-- how many customers do we have?
SELECT COUNT(DISTINCT customer_id) FROM r_s_table;
-- RESULT: 155

-- how many categories do we have?
SELECT count(DISTINCT category) FROM r_s_table;
-- RESULT: 3

-- what are the categories we have?
SELECT DISTINCT category FROM r_s_table;
-- RESULT: Clothing, Beauty, Electronics

-- Data analysis 

-- 1. sales made on the '2022-11-05'
SELECT * FROM r_s_table WHERE sale_date='2022-11-05';

-- 2. transactions where category = 'Clothing' and quantity sold is > 10 in Nov 2022
SELECT * FROM r_s_table 
WHERE category = 'Clothing' AND quantiy >3 AND (sale_date >= '2022-11-01'AND sale_date <  '2022-12-01');
-- RESULT: 17 transactions

-- 3. total sale of each category 
SELECT SUM(total_sale) AS category_total_sale, COUNT(*) AS category_total_orders, category FROM r_s_table GROUP BY category;
-- RESULT: 	286790	Beauty, 309995	Clothing, 311445	Electronics 

-- 4. avg(age) of people who purchased from the category = 'Beauty' (customer target range)
SELECT AVG(age) FROM r_s_table WHERE category = 'Beauty' ;
-- RESULT: customers who purchase from the Beauty category are around the age of 40

-- 5. all transactions where total sales > 1000
SELECT * FROM r_s_table WHERE total_sale > 1000;
-- RESULT: 306 transactions 

-- 6. how many transaction made in each category by each gender
SELECT category, gender,count(*) from r_s_table GROUP BY category, gender ORDER BY count(*);
-- RESULT: - most purchases made by female and male customers are from the Clothing category. 
-- 		  - females are more likely to purchase in the Beauty category, whereas males are more 
-- 			likely to purchase from the Electronics category.

-- 7. find avg(total_sales) for each month
SELECT ROUND(AVG(total_sale),2) AS avg_total_sale, EXTRACT(month FROM sale_date) AS month, EXTRACT(year FROM sale_date) AS year 
FROM r_s_table 
GROUP BY month, year 
ORDER BY year,month;

-- 8. which months from each year gives best results revenue-wise?
SELECT month, year, avg_total_sale FROM(

SELECT ROUND(AVG(total_sale),2) AS avg_total_sale, 
	   EXTRACT(month FROM sale_date) AS month, 
       EXTRACT(year FROM sale_date) AS year,
       RANK() OVER(PARTITION BY EXTRACT(YEAR FROM sale_date) ORDER BY AVG(total_sale) DESC) AS ranking
FROM r_s_table 
GROUP BY month, year ) AS t

 WHERE ranking=1;

-- RESULT: - for 2023, FEB with total 541
-- 		   - for 2024, JUL with total 535

-- 9. the top 5 customers based on their total sales
SELECT customer_id, SUM(total_sale) 
FROM r_s_table
GROUP BY customer_id
ORDER BY SUM(total_sale) DESC
LIMIT 5;
-- RESULT: customer 3-> 1 -> 5 -> 2-> 4

-- 10. select number of unique customers that purchased items from each category
SELECT  COUNT(DISTINCT customer_id) as customers, category
FROM r_s_table
GROUP BY category;

-- 11. select number of unique customers that purchased from ALL categories
SELECT COUNT( customer_id) AS num_customers
FROM (
  SELECT customer_id
  FROM r_s_table
  GROUP BY customer_id
  HAVING COUNT(DISTINCT category) = (
    SELECT COUNT(DISTINCT category) FROM r_s_table
  )
) t;

-- 12. create a 'shift' system and see the total_sales and total orders in each shift 
-- (shift 1:  before or during 12pm , 2: 1-5pm, 3: after 5pm)

SELECT SUM(total_sale) AS total_sales, 
	   COUNT(*) as total_orders,
	   CASE
			WHEN sale_time <  '12:00:00' THEN  'Morning' -- or EXTRACT(HOUR FROM sale_time)<12
			WHEN sale_time BETWEEN '12:00:00'AND '18:00:00' THEN 'Afternoon'
			ELSE  'Evening'
	   END AS shift
FROM r_s_table
GROUP BY shift;
-- RESULT: 256,410	Morning/ 475,940 Evening/ 175,880 Afternoon

-- 													//Some business KPIs//
-- 1. select the total revenue, COGS, profit, margin
SELECT ROUND(SUM(total_sale),2) as revenue,
	   ROUND(SUM(cogs) ,2) as total_cogs,
       ROUND(SUM(total_sale - cogs),2)  as profit,
       ROUND(100* ( (SUM(total_sale))/(SUM(cogs)) ), 2) as margin_percentage
FROM r_s_table;
/* RESULT:
The calculated profit margin (480.7%) is unusually high for retail.
This indicates that the COGS field likely represents partial costs only.
The margin should therefore be interpreted as gross margin, not net profit.
*/

-- 2. AOV and items per transaction
SELECT ROUND(AVG(total_sale),2) AS AOV,
	   ROUND(AVG(quantiy),2) AS AVG_QNT
FROM r_s_table;

SELECT * from r_s_table;
-- RESULT: AOV -> 457.09	AVG_QNT -> 2.51

-- 3. RFM segmentation of customers
WITH rfm AS (SELECT customer_id,
			 DATEDIFF((SELECT MAX(sale_date) FROM r_s_table), MAX(sale_date)) AS recency_days,
             COUNT(*) AS frequency,
			 SUM(total_sale) AS monetary
FROM r_s_table
GROUP BY customer_id
ORDER BY customer_id), 
/* RESULT: recency days = how many days since they last bought 
		   frequency = how much they purchased 
           monetary = how much they spent overall
*/

-- 4. use RFM to put customers into segments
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
/* RESULT: 
- 444 -> best case (recent, very frequent, high spend)
- 111 -> worst case (old, not frequent, low spend)
- From 444, we had 14 customers, who are considered the 'loyal' customers
- From 212, we have 4 customers who purchase almost regularly, not much in the last days. These can be our potential loyal customers
- From  142, we have a recent customer that had spend so much. They can be motivated by special offers to become regulars.
*/

-- 5. use SCORES to see who are our most loyal customers (444)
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
/* RESULT: customers 126, 136, 10, 153, etc. deserve a gift voucher for their loyalty :)*/

-- 6. get an insight on our loyal customers and create a separate table for them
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

-- RESULT: table created

-- 7. some facts on loyal customers
SELECT COUNT(*) no_of_customers, 
	   gender,
       AVG(age),
       AVG(no_orders)
FROM vip_customers
GROUP BY gender;

-- RESULTS: 13/14 of the loyal customers are males, with avg age of 57 and avg no. of orders of ~5

-- 8. how many customers from the VIP customers purchased in each category
SELECT s.category,
	  COUNT( DISTINCT v.customer_id) AS no_vip_customers
FROM vip_customers v
JOIN r_s_table s USING (customer_id)
GROUP BY s.category ;
-- RESULTS: the loyal customers are more likely leaning into Electronics purchases
