drop table if exists zepto;

create table zepto(
sku_id SERIAL PRIMARY KEY,
category VARCHAR(120),
name VARCHAR(150) NOT NULL,
mrp NUMERIC(8,2),
discountPercent NUMERIC(5,2),
avalaibleQuantity INTEGER,
discountedSellingPrice NUMERIC(8,2),
weightInGms INTEGER,
outOfStock BOOLEAN,
quantity INTEGER
);

--data exploration

--count of rows
SELECT count(*) from zepto;

--sample data
SELECT * from zepto
LIMIT 10;

--null values
SELECT * from zepto
WHERE name is NULL
OR
category is NULL
OR
mrp is NULL
OR
discountPercent is NULL
OR
avalaibleQuantity is NULL
OR
discountedSellingPrice is NULL
OR
weightInGms is NULL
OR
outOfStock is NULL
OR
quantity is NULL;

--different product categories
SELECT DISTINCT category
FROM zepto
ORDER BY category

--product in stock vs out of stock
SELECT outOfStock, count(sku_id) 
FROM zepto
group by outOfStock

--product names present multi times
SELECT name, COUNT(sku_id) as "Number of SKUs"
FROM zepto
GROUP BY name
HAVING count(sku_id) > 1
ORDER BY count(sku_id)DESC;

--data cleaning

--products with prices = 0
SELECT * FROM zepto 
WHERE mrp = 0 OR discountedSellingPrice = 0;

DELETE FROM zepto
WHERE mrp = 0;

--Convert paise to rupees
UPDATE zepto
SET mrp = mrp/100.0,
discountedSellingPrice = discountedSellingPrice/100.0

SELECT mrp, discountedSellingPrice from zepto

--1. Top 10 best values products based on discount percentage
SELECT DISTINCT name, mrp, discountPercent
FROM zepto
ORDER BY discountPercent DESC
LIMIT 10;

--2. products with high MRP but Out of stock
SELECT DISTINCT name, mrp
FROM zepto
WHERE outOfStock = True and mrp > 300
ORDER BY mrp DESC

--3. calculate estimated revenue for each category
SELECT category,
SUM(discountedSellingPrice * avalaibleQuantity) AS total_revenue
FROM zepto
GROUP BY category
ORDER BY total_revenue;

--4. Find all product where MRP is greater than 500 and discount is less then 10%
SELECT DISTINCT name, mrp, discountPercent
FROM zepto
WHERE mrp > 500 and discountPercent < 10
ORDER BY mrp DESC, discountPercent DESC

--5. Identify the top 5 category offering the highest average discount percentage
SELECT category,
ROUND(AVG(discountPercent),2) AS avg_discount
FROM zepto
GROUP BY category
ORDER BY avg_discount DESC
LIMIT 5;

--6. Find the price per gram for product above 100g and sort by best value
SELECT DISTINCT name, weightInGms, discountedSellingPrice,
ROUND(discountedSellingPrice / weightInGms,2) AS price_per_gram
FROM zepto
WHERE weightInGms >= 100
ORDER BY price_per_gram

--7. Group the product into category like low, medium, bulk
SELECT DISTINCT name, weightInGms,
CASE WHEN weightInGms < 1000 THEN 'Low'
	WHEN weightInGms < 5000 THEN 'Medium'
	ELSE 'Bulk'
	END AS weight_category
FROM zepto

--8. Total Inventory Weight Per Category
SELECT category,
SUM(weightInGms *avalaibleQuantity) AS total_weight
FROM zepto
GROUP BY category
ORDER BY total_weight