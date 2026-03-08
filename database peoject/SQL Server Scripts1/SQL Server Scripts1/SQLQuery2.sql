--CREATE TABLE Dim_Customer (
--    customer_key    INT IDENTITY(245,242) PRIMARY KEY,
--    customer_id     INT,
--    first_name      VARCHAR(100),
--    last_name       VARCHAR(100),
--    email           VARCHAR(255),
--	street_number	VARCHAR(20),
--	street_name		VARCHAR(100),
--    country_name    VARCHAR(100),
--    city            VARCHAR(100),
--	address_status	VARCHAR(100),
--);
--GO


SELECT DISTINCT B.book_id,
		B.title,
		A.author_name,
		P.publisher_name,
		BL.language_code,
		BL.language_name
FROM book AS B
JOIN publisher AS P
ON P.publisher_id = B.publisher_id
JOIN book_language AS BL
ON BL.language_id = B.language_id
JOIN book_author AS BA
ON B.book_id = BA.book_id
JOIN author AS A
ON A.author_id = BA.author_id


/*=======================================*/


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



SELECT status_id,status_value FROM order_status



SELECT 
    o.order_id,
    CAST(o.order_date AS date) AS order_date,
    ol.book_id,
    o.customer_id,
    o.shipping_method_id,
	os.status_id,
    ol.price,
    sm.cost,
    1 AS quantity
FROM cust_order o
JOIN order_line ol
ON o.order_id = ol.order_id
JOIN shipping_method AS sm
ON o.shipping_method_id = sm.method_id
JOIN order_history AS oh
ON o.order_id = oh.order_id
JOIN order_status AS os
ON os.status_id = oh.status_id




SELECT DISTINCT B.book_id,
		B.title,
		A.author_name,
		P.publisher_name,
		BL.language_code,
		BL.language_name
FROM book AS B
LEFT JOIN publisher AS P
ON P.publisher_id = B.publisher_id
LEFT JOIN book_language AS BL
ON BL.language_id = B.language_id
LEFT JOIN book_author AS BA
ON B.book_id = BA.book_id
JOIN author AS A
ON A.author_id = BA.author_id


SELECT * FROM dimDate