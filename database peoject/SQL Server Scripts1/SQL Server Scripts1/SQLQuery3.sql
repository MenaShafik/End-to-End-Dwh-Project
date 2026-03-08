
/*=============Dim_Book==============*/

--CREATE TABLE Dim_Book (
--book_key            INT IDENTITY(2,505) PRIMARY KEY,
--book_id             INT,
--title               NVARCHAR(400),
--isbn               VARCHAR(13),
--num_pages           INT,
--publication_date    DATE,
--publisher_name      NVARCHAR(255),
--language_name       NVARCHAR(50),
--author_name			NVARCHAR(400),
--);
--GO


SELECT DISTINCT  b.book_id,
title,
isbn13,
num_pages,
publication_date,
publisher_name,
language_name,
author_name
FROM gravity_books.dbo.book AS b
 JOIN publisher AS p
ON p.publisher_id = b.publisher_id
 JOIN book_language AS bl
ON bl.language_id = b.language_id
 JOIN book_author AS ba
ON b.book_id = ba.book_id
 JOIN author AS a 
ON a.author_id = ba.author_id


/*=============Dim_Shipping_Method==============*/
--CREATE TABLE Dim_Shipping_Method (
--shipping_method_key  INT IDENTITY(1,1) PRIMARY KEY,
--method_id            INT,
--method_name          NVARCHAR(100),
--cost                 DECIMAL(6,2)
--);
--GO

SELECT *
FROM shipping_method

/*=============Fact_Sales==============*/

--CREATE TABLE Fact_Sales (
--    sales_key              BIGINT IDENTITY(1,1) PRIMARY KEY,
--    order_id               INT,  -- Degenerate Dimension
--    book_key               INT NOT NULL,
--    customer_key           INT NOT NULL,
--    date_key               INT NOT NULL,
--    shipping_method_key    INT,
--    quantity               INT DEFAULT 1,
--    unit_price             DECIMAL(10,2),
--    total_amount           DECIMAL(12,2)
--);
--GO
SELECT  co.Order_ID,
		co.Customer_ID,
		o.Salesman_ID,
		o.OrderDate,
		od.Product_ID,
		od.Quantity,
		od.TotalPrice
FROM cust_order AS co
LEFT JOIN order_line AS ol
ON co.order_id = ol.order_id
LEFT JOIN order_history AS oh
ON co.order_id = oh.order_id
LEFT JOIN order_status AS os
ON os.status_id = oh.status_id

SELECT 
    o.order_id,
    CAST(o.order_date AS date) AS order_date,
    ol.book_id,
    o.customer_id,
    o.shipping_method_id,
    ol.price,
	sm.cost,
    1 AS quantity
FROM cust_order o
LEFT JOIN order_line ol
ON o.order_id = ol.order_id
LEFT JOIN shipping_method AS sm
ON o.shipping_method_id = sm.method_id
go

use gravity_books_OLAP
SELECT DateKey,FullDate
FROM DimDate
go
truncate TABLE   Fact_Sales
go
truncate TABLE dim_book
truncate TABLE dim_customer
truncate TABLE Dim_Shipping_Method

SELECT * FROM [address] AS a
left JOIN customer_address AS ca
ON a.address_id = ca.address_id


SELECT  DISTINCT 
    o.order_id,
    CAST(o.order_date AS date) AS order_date,
    ol.book_id,
    o.customer_id,
    o.shipping_method_id,
    ol.price,
    sm.cost,
    1 AS quantity
FROM cust_order o
LEFT JOIN order_line ol
ON o.order_id = ol.order_id
LEFT JOIN shipping_method AS sm
ON o.shipping_method_id = sm.method_id

go
select ol.order_id,count(ol.order_id)AS quantity,SUM(sm.cost+ol.price) AS total_price,SUM(sm.cost) AS shipping_cost,SUM(ol.price) AS unit_price FROM cust_order AS co
JOIN shipping_method AS sm
ON sm.method_id = co.shipping_method_id
JOIN order_line AS ol
ON ol.order_id = co.order_id
GROUP BY ol.order_id
ORDER BY ol.order_id

select order_id,
SUM(quantity)AS quantity,
SUM([shipping_cost]+[unit_price]) AS total_price
FROM Fact_Sales GROUP BY order_id ORDER BY order_id


WITH OrderAggregates AS (
    SELECT 
        ol.order_id,
        COUNT(ol.order_id) AS quantity,
        SUM(sm.cost + ol.price) AS total_price,
        SUM(sm.cost) AS shipping_cost,
        SUM(ol.price) AS unit_price
    FROM cust_order AS co
    JOIN shipping_method AS sm
        ON sm.method_id = co.shipping_method_id
    JOIN order_line AS ol
        ON ol.order_id = co.order_id
    GROUP BY ol.order_id
)

-- Combine aggregates with order details
SELECT 
    oa.order_id,
    CAST(o.order_date AS date) AS order_date,
    ol.book_id,
    o.customer_id,
    o.shipping_method_id,
    oa.unit_price,
    oa.shipping_cost,
    1 AS quantity,            -- per-line quantity (can be adjusted)
    oa.quantity AS total_quantity,
    oa.total_price
FROM cust_order o
JOIN order_line ol
    ON o.order_id = ol.order_id
JOIN shipping_method sm
    ON o.shipping_method_id = sm.method_id
LEFT JOIN OrderAggregates oa
    ON o.order_id = oa.order_id
ORDER BY o.order_id;




SELECT  c.customer_id,
c.first_name,
c.last_name,
c.email,
a.street_number,
a.street_name,
co.country_name,
a.city,
ast.address_status
FROM gravity_books.dbo.customer AS c
JOIN customer_address AS ca
ON c.customer_id = ca.customer_id
JOIN address_status AS ast
ON ast.status_id = ca.status_id
JOIN [address] AS a
ON a.address_id = ca.address_id
JOIN country AS co
ON co.country_id = a.country_id




SELECT * FROM Fact_Sales

SELECT 
    o.order_id,
    CAST(o.order_date AS date) AS order_date,
    ol.book_id,
    o.customer_id,
    o.shipping_method_id,
    ol.price,
    sm.cost,
    1 AS quantity
FROM cust_order o
JOIN order_line ol
ON o.order_id = ol.order_id
JOIN shipping_method AS sm
ON o.shipping_method_id = sm.method_id


SELECT order_id,
COUNT(order_id) AS Quantity,
SUM(unit_price) AS unit_price,
SUM(shipping_cost) AS shipping_cost,
SUM(unit_price+shipping_cost) AS total_amount
FROM Fact_Sales
GROUP BY order_id
ORDER BY order_id


SELECT 
    o.order_id,
    CAST(o.order_date AS date) AS order_date,
    ol.book_id,
    o.customer_id,
    o.shipping_method_id,
    os.status_id,
    ol.price AS unit_price,
    sm.cost AS shipping_cost,
    1 AS quantity
	FROM cust_order o
JOIN order_line ol
    ON o.order_id = ol.order_id
JOIN shipping_method sm
    ON o.shipping_method_id = sm.method_id
JOIN order_history oh
    ON o.order_id = oh.order_id
JOIN order_status os
    ON os.status_id = oh.status_id
WHERE oh.status_date = (
    SELECT MAX(oh2.status_date)
    FROM order_history oh2
    WHERE oh2.order_id = o.order_id
)
ORDER BY order_id


SELECT customer_key,SUM(quantity) AS quantity,SUM(total_amount) AS total_amount FROM Fact_Sales f
--JOIN Dim_Shipping_Method AS shm
--ON shm.shipping_method_key = f.shipping_method_key
GROUP BY customer_key
ORDER BY customer_key

SELECT * FROM Dim_Customer

