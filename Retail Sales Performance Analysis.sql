CREATE DATABASE retail_sales_db;

USE retail_sales_db;

SELECT * FROM sales;

-- 1. TOTAL SALES ANALYSIS
-- Total Revenue
SELECT ROUND(SUM(total_amount)) AS total_revenue
FROM sales;

-- Total Orders
SELECT COUNT(sale_id) AS total_orders
FROM sales;

-- Total Quantity Sold
SELECT SUM(quantity) AS total_quantity_sold
FROM sales;

-- 2. TOP 5 PRODUCTS
-- The top 5 products by total sales revenue
SELECT 
	s.product_id, 
    p.product_name, 
    ROUND(SUM(s.total_amount)) AS total_sales_revenue
FROM sales s 
LEFT JOIN products p 
ON s.product_id = p.product_id
GROUP BY s.product_id, p.product_name -- MySQL requires that all non-aggregated columns in SELECT must appear in the GROUP BY. In this case both the s.product_id, p.product_name columns are non-aggregated and that's why they both must appear in the GROUP BY.
ORDER BY total_sales_revenue DESC
LIMIT 5;

-- 3. TOP 5 CUSTOMERS
-- The top 5 customers by total purchase amount
SELECT 
	s.customer_id, 
    c.customer_name, 
    ROUND(SUM(s.total_amount)) AS total_purchase_amount
FROM sales s
LEFT JOIN customers c 
ON s.customer_id = c.customer_id
GROUP BY s.customer_id, c.customer_name -- MySQL requires that all non-aggregated columns in SELECT must appear in the GROUP BY. In this case both the s.customer_id, c.customer_name columns are non-aggregated and that's why they both must appear in the GROUP BY.
ORDER BY total_purchase_amount DESC
LIMIT 5;

-- 4. REGIONAL PERFORMANCE
-- Total sales by region and ranking regions by performance
SELECT 
	RANK() OVER(ORDER BY SUM(s.total_amount) DESC) AS 'rank', 
    c.region, 
    ROUND(SUM(s.total_amount)) AS total_sales 
FROM sales s
LEFT JOIN customers c
ON s.customer_id = c.customer_id
GROUP BY c.region
ORDER BY total_sales DESC;

-- 5. MONTHLY SALES TREND
-- Displaying month-by-month total sales for trend analysis
SELECT 
	DATE_FORMAT(order_date, '%M') AS order_month,
    ROUND(SUM(total_amount)) AS total_sales
FROM sales
GROUP BY order_month, MONTH(order_date) -- In MySQL, any column used in ORDER BY must either be in the GROUP BY or be an aggregate. In this case MONTH(order_date) is not an aggregated function, so it should be in GROUP BY. 
ORDER BY MONTH(order_date); -- ORDER BY MONTH(order_date) means the months will be organized from January to December chronologically.

-- 6. PROFITABILITY
-- Calculating total profit (total_amount – cost_price × quantity) by category
SELECT 
	p.category, 
    ROUND(SUM(s.total_amount - s.quantity*p.cost_price)) AS total_profit
FROM sales s 
LEFT JOIN products p
ON s.product_id = p.product_id
GROUP BY p.category
ORDER BY total_profit DESC;

-- 7. HIGH-VALUE ORDERS
-- Finding all orders where the total amount > 1000
SELECT * 
FROM sales
WHERE total_amount > 1000
ORDER BY total_amount DESC;

-- 8. CITY-WISE AVERAGE SALES
-- Showing average sales amount per order for each city
SELECT
    st.city,
    ROUND(AVG(s.total_amount)) AS avg_sales_amount
FROM sales s
LEFT JOIN stores st
ON s.store_id = st.store_id
GROUP BY st.city
ORDER BY avg_sales_amount DESC;

-- 9. CUSTOMER RETENTION
-- Finding how many customers made repeat purchases
WITH CTE1 AS(
SELECT 
    customer_id,
    COUNT(sale_id) AS total_orders
FROM sales
GROUP BY customer_id
HAVING total_orders > 1)
SELECT 
	COUNT(customer_id) AS number_of_repeated_customer
FROM CTE1;

-- 10. STORE PERFORMANCE
-- Showing which store had the highest sales in the last quarter (October to December)
SELECT 
    st.store_name,
    ROUND(SUM(s.total_amount)) AS total_sales
FROM sales s
LEFT JOIN stores st
ON s.store_id = st.store_id
WHERE QUARTER(s.order_date) = 4
GROUP BY st.store_name
ORDER BY total_sales DESC
LIMIT 1;