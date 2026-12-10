-- Q1: How did orders and revenue change month by month?

-- Fix : the first version of Q1 doesn't has order_status filter.
-- I found it by comparing with python. add the filter, and now sql and python match
SELECT DATE_FORMAT(o.order_purchase_timestamp, '%Y-%m') AS month,
       COUNT(DISTINCT o.order_id) AS orders,
       ROUND(SUM(i.price),2) AS revenue
FROM orders_clean o
JOIN order_items_clean i ON o.order_id  = i.order_id
WHERE order_status NOT IN ('canceled','unavailable')
GROUP BY month
ORDER BY month; 

/*
Finding
        + Orders
         - 2016: 2016 has order only 3 months(September, October and December). There are no order in November. Orders peak is 324 in october
         - 2017: This year is a peak year because the order growth up than 2016, Orders grew from 787 in January 2017 to 7,421 in November 2017.
         - 2018: From january to august 2018 the order stay between about 6000 and 7300 orders and than growth slows down
        + Revenue: 
        The revenue is follow Orders, 2016 the revenue growth just on october, 2017 is a year revenue growth up becase  
        order growth too and higest revenue this year is 1,003,862.14 on November, and In 2018 the revenue stay between 
        about 837,895.43 and 993,592.98 and September 2018 has only 1 order, So the data seems to step around August 2018
*/


-- Q2: How many orders arrive late, and how late?
-- How many orders are late, on time, and not delivered?
SELECT delivery_status, COUNT(*) AS orders
FROM orders_clean 
GROUP BY delivery_status;
-- Finding: On time	88,649, Not delivered	2,965, late	7,827

-- What is the late rate?
SELECT ROUND(AVG(is_late) *100, 2) AS late_rate_pct
FROM orders_clean;
-- Finding : the late rate is 8.11%

-- How late are the late orders?
SELECT ROUND(AVG(days_late),1) AS avg_days_late, 
       ROUND(MAX(days_late),1) AS max_days_late
FROM orders_clean 
WHERE delivery_status = 'late';
-- Finding : avg_days_late is 9.6%, max_days_late is 189 days

-- How is the lateness spread?
SELECT CASE 
	WHEN days_late <= 3 THEN 'Up to 3 days'
	WHEN days_late <= 7 THEN '3 to 7 days'
	WHEN days_late <= 14 THEN '7 to 14 days'
	ELSE 'Over 14 days'
   END AS lateness,
   COUNT(*) AS orders
FROM orders_clean 
WHERE delivery_status = "late"
GROUP BY lateness 
ORDER BY MIN(days_late);

-- Finding:
/*
Up to 3  days |	2662
3  to 7  days |	1819
7  to 14 days |	1791
Over  14 days |	1555
*/

-- Q3: Do late orders get lower review scores?

SELECT o.delivery_status AS Delivery_status,
       ROUND(AVG(r.review_score),2) AS avg_review_score,
       COUNT(*) AS Review
FROM orders_clean o
JOIN reviews_clean r ON o.order_id = r.order_id 
GROUP BY Delivery_status;

-- Finding:
/*
On time: average score 4.29, from 88,168 reviews.
Late: average score 2.57, from 7,662 reviews.
Not delivered: average score 1.75, from 2,843 reviews.

So late order get lower review scores than on time order, and Not delivered has lowest review score
*/

-- Q 4AB
-- Q 4A: how many days ago did each person last buy? 
SELECT c.customer_unique_id AS Customer_unique_id,
       DATEDIFF((SELECT MAX(order_purchase_timestamp) FROM orders_clean),
                MAX(o.order_purchase_timestamp)) AS recency_days,
       COUNT(DISTINCT o.order_id) AS frequency,
       ROUND(SUM(i.price),2) AS monetary
FROM customers_clean c
JOIN orders_clean o ON c.customer_id = o.customer_id 
JOIN order_items_clean i ON o.order_id = i.order_id 
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY c.customer_unique_id 
ORDER BY monetary DESC
LIMIT 10;

-- Q 4B
SELECT c.customer_unique_id AS Customer_unique_id,
       DATEDIFF((SELECT MAX(order_purchase_timestamp) FROM orders_clean),
                MAX(o.order_purchase_timestamp)) AS recency_days,
       COUNT(DISTINCT o.order_id) AS frequency,
       ROUND(SUM(i.price),2) AS monetary
FROM customers_clean c
JOIN orders_clean o ON c.customer_id = o.customer_id 
JOIN order_items_clean i ON o.order_id = i.order_id 
WHERE o.order_status NOT IN ('canceled', 'unavailable')
GROUP BY c.customer_unique_id 
ORDER BY monetary DESC
LIMIT 10;
/*
 Finding: 
        - 9 of the top 10 spender bought only one time
        - The last purchase was between 84 and 612 days before the end of data
        - So biggest spender just but one time and did not comeback. That matters for our business question,"Which customers should Olist keep?"
        
 */

-- Q4c: Which group does each customer belong to,
-- based on recency, frequency and monetary value?

WITH rfm AS (
    SELECT c.customer_unique_id AS Customer_unique_id,
       DATEDIFF((SELECT MAX(order_purchase_timestamp) FROM orders_clean),
                MAX(o.order_purchase_timestamp)) AS recency_days,
       COUNT(DISTINCT o.order_id) AS frequency,
       ROUND(SUM(i.price),2) AS monetary
   FROM customers_clean c
   JOIN orders_clean o ON c.customer_id = o.customer_id 
   JOIN order_items_clean i ON o.order_id = i.order_id 
   WHERE o.order_status NOT IN ('canceled', 'unavailable')
   GROUP BY c.customer_unique_id 
)
SELECT customer_unique_id, recency_days, frequency, monetary,
       NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,
       CASE WHEN frequency = 1 THEN 1
            WHEN frequency = 2 THEN 2
            ELSE 3 END AS f_score,
       NTILE(5) OVER (ORDER BY monetary ASC) AS m_score
FROM rfm 
ORDER BY monetary  DESC
LIMIT 10;

/*
 Finding: 
        - The top 10 spenders all have m_score = 5 that mean top score for spender
        - Their r_score goes from 1 to 5, so some customer bought recently and some bought long time ago
        - 9 of 10 have f_score = 1, mean they bought just one time
 */

-- Q 4D : Which customer groups bring the most revenue?
WITH rfm AS (
   SELECT c.customer_unique_id AS Customer_unique_id,
       DATEDIFF((SELECT MAX(order_purchase_timestamp) FROM orders_clean),
                MAX(o.order_purchase_timestamp)) AS recency_days,
       COUNT(DISTINCT o.order_id) AS frequency,
       ROUND(SUM(i.price),2) AS monetary
   FROM customers_clean c
   JOIN orders_clean o ON c.customer_id = o.customer_id 
   JOIN order_items_clean i ON o.order_id = i.order_id 
   WHERE o.order_status NOT IN ('canceled', 'unavailable')
   GROUP BY c.customer_unique_id  
),
scored AS (
    SELECT customer_unique_id, monetary,
    NTILE(5) OVER (ORDER BY recency_days DESC) AS r_score,
    CASE WHEN frequency = 1 THEN 1
         WHEN frequency = 2 THEN 2
         ELSE 3 END AS f_score,
    NTILE(5) OVER (ORDER BY monetary ASC) AS m_score
    FROM rfm 
),
grouped AS (
    SELECT customer_unique_id, monetary,
    CASE WHEN f_score >= 2 THEN 'Repeat buyers'
         WHEN r_score >= 4 AND m_score >= 4 THEN 'Big spenders, recent'
         WHEN r_score <= 2 AND m_score >= 4 THEN 'Big spenders, long ago'
         ELSE 'Others' END AS customer_group
    FROM scored
)
SELECT customer_group,
       COUNT(*) AS customers,
       ROUND(SUM(monetary),2) AS revenue,
       ROUND(AVG(monetary),2) AS revenue_per_customer,
       ROUND(SUM(monetary) * 100 / (SELECT SUM(monetary) FROM grouped),1) AS revenue_pct
FROM grouped
GROUP BY customer_group 
ORDER BY revenue DESC;
/* Groups (made from R, F and M score) 
        - Repeat buyers = bought 2+ times
        - Big spender, long ago = r_score 1-2 and m_score 4-5
        - Big spendermm, recent = r_score 4-5 and m_score4-5
        - Others is a mixed group. It include low spende, and big spenders with a middle r_score 3
   Finding 1:
        - Others is the biggest group in revenue (36.4%), but it has the most customers around 63,400,
          Eash customer bought only 77.46, the lowest than the four groups.
   Finding 2:
        - The two big spender group have far fewer customers around (13,900 and 14,700), 
        - But each group bring about 28.8% and 29.2% of revenue,
        - Each customer bought around 267 to 278 per customer.
   Finding 3:
        - Repeat buyers have to loweest just around 2,887 customers and they bring only 5.6% of revenue
    
    -- Meaning:
       - Most revenue come from customers who buy only one time. Only 5.6% come from repeat buyer, so few customer come back
       - Big spender, long ago (13,946 customers, 28.8% of revenue) bought once and did not return
       - Big spender, recent (14,741 customers, 29.2%) are the best forup to keep. Olist should doing something for them to comeback again.
 */

-- Q5a : Which sates have the slowest delivery?

SELECT c.customer_state AS state,
       COUNT(*) AS orders,
       SUM(o.is_late) AS late_orders,
       ROUND(AVG(o.delivery_days),1) AS avg_delivery_days,
       ROUND(AVG(o.is_late) * 100,2) AS late_rate_pct
FROM orders_clean o
JOIN customers_clean c ON o.customer_id = c.customer_id 
WHERE o.delivery_days  IS NOT NULL
GROUP BY state 
ORDER BY late_orders  DESC;

/*
 Finding: 
         - The slowest state are RR, AP, AM is about(26 - 29 days), but they have very less orders (41-145)
         - Slow does not mean late. These state still have low late rates.
         - The highest late rate are in MA(19.67%) and AL(23.93%).
         - SP has the most late orders like 2,387orders but a late rate just 5.89%. RJ is second has 1,664 late orders with a high late rate by 13,47%, so it will affect many customers.
         - SP is the fastest delivery just around 8.8 days and has the most orders 40,495 orders.
         Meaning:
                - Olist should fix late delivery in RJ first, because it has many orders and high late rate.
                -AL and MA have the highest late rates, but have less late orders.
*/

-- Q5b : Which product categories have the slowest delivery?

WITH order_cat AS (
    SELECT DISTINCT i.order_id, p.product_category_name AS category
    FROM order_items_clean i
    JOIN products_clean p ON i.product_id  = p.product_id 
)
SELECT oc.category,
       COUNT(*) AS orders,
       SUM(o.is_late) AS late_orders,
       ROUND(AVG(o.delivery_days),1) AS avg_delivery_days,
       ROUND(AVG(o.is_late)*100,2) AS late_rate_pct
FROM orders_clean o
JOIN order_cat oc ON o.order_id  = oc.order_id
WHERE o.delivery_days IS NOT NULL
GROUP BY oc.category 
HAVING COUNT(*) >= 100
ORDER BY late_orders DESC;
/*
 Finding: 
         - The most late orders come from the biggest categories: cama_mesa_banho has 811 late orders, beleza_saude has 776 and esporte_lazer has 584.
           Their late rate(7.76% to 8.97%) is close to overall rate 
         - movies_escritorio (office furniture) is the slowest delivery around 20.6days, but its late rate is normal 9.17%
         - The hihest late rates are in small categories: audio (12.93%, with 348orders) and fashion_underwear_e_moda_praia (12.82%, with 117orders)
         Meaning:
                - So from Q5a, Late delivery depends more on the customer's state than on the product category
                - Olist should focus on delivery routes to state like RJ, not on sigle categories.
*/

-- Q6: How do customers pay?

SELECT payment_type,
       COUNT(DISTINCT order_id) AS orders,
       ROUND(SUM(payment_value), 2) AS total_paid,
       ROUND(SUM(payment_value) * 100 / (SELECT SUM(payment_value) FROM payments_clean),1) AS paid_pct
FROM payments_clean 
GROUP BY payment_type 
ORDER BY total_paid DESC;

/*
 Finding:
         - Credit card is the popular use to may: 78.3% of all money paid (76,505orders)
         - Boleto is second: 17.9% (19,784orders)
         - Voucher (2.4%) and debit_card (1.4%) are small.
         - not_defined has 3orders with 0.0paid
         Meaning:
                - Almost 4 of 5 money pay by credit card, so card payment must always work well.
                - Boleto is still important for about 1 in 5 of the money paid. So Olist should keep it for customers without a credit card
*/
