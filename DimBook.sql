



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



use gravity_books_OLAP
/*=============DimDate==============*/

CREATE TABLE DimDate (
    DateKey INT PRIMARY KEY, -- Format: YYYYMMDD
    FullDate DATE NOT NULL,
    DayNumber INT,
    DayName NVARCHAR(20),
    DayOfWeek INT,
    DayOfYear INT,
    WeekNumber INT,
    MonthNumber INT,
    MonthName NVARCHAR(20),
    QuarterNumber INT,
    YearNumber INT,
    IsWeekend BIT
);
go
CREATE INDEX IX_Dim_Date_FullDate ON [dbo].[DimDate](FullDate);
go
DECLARE @StartDate DATE = '2015-01-01';
DECLARE @EndDate DATE = '2035-12-31';

WHILE @StartDate <= @EndDate
BEGIN
    INSERT INTO DimDate
    SELECT
        CONVERT(INT, FORMAT(@StartDate, 'yyyyMMdd')),
        @StartDate,
        DAY(@StartDate),
        DATENAME(WEEKDAY, @StartDate),
        DATEPART(WEEKDAY, @StartDate),
        DATEPART(DAYOFYEAR, @StartDate),
        DATEPART(WEEK, @StartDate),
        MONTH(@StartDate),
        DATENAME(MONTH, @StartDate),
        DATEPART(QUARTER, @StartDate),
        YEAR(@StartDate),
        CASE WHEN DATEPART(WEEKDAY, @StartDate) IN (6,7) THEN 1 ELSE 0 END;

    SET @StartDate = DATEADD(DAY, 1, @StartDate);
END;

/*=============Dim_Book==============*/

CREATE TABLE Dim_Book (
book_key            INT IDENTITY(2,505) PRIMARY KEY,
book_id             INT,
title               VARCHAR(255),
isbn               VARCHAR(255),
num_pages           INT,
publication_date    DATE,
publisher_name      NVARCHAR(255),
language_name       NVARCHAR(100),
author_name			NVARCHAR(100),
);
GO

CREATE INDEX IX_Dim_Book_BookID ON Dim_Book(book_id);

/*=============Dim_Customer==============*/
CREATE TABLE Dim_Customer (
    customer_key    INT IDENTITY(245,242) PRIMARY KEY,
    customer_id     INT,
    first_name      VARCHAR(100),
    last_name       VARCHAR(100),
    email           VARCHAR(255),
	street_number	VARCHAR(20),
	street_name		VARCHAR(100),
    country_name    VARCHAR(100),
    city            VARCHAR(100),
	address_status	VARCHAR(100),
);
GO

CREATE INDEX IX_Dim_Customer_CustomerID ON Dim_Customer(customer_id);

/*=============Dim_Shipping_Method==============*/
CREATE TABLE Dim_Shipping_Method (
shipping_method_key  INT IDENTITY(1,1) PRIMARY KEY,
method_id            INT,
method_name          VARCHAR(100),
cost                 DECIMAL(10,2)
);
GO

CREATE INDEX IX_Dim_Shipping_Method_MethodID 
ON Dim_Shipping_Method(method_id);




/*=============Fact_Sales==============*/
CREATE TABLE Fact_Sales (
    sales_key              BIGINT IDENTITY(1,1) PRIMARY KEY,

    order_id               INT,  -- Degenerate Dimension

    book_key               INT NOT NULL,
    customer_key           INT NOT NULL,
    date_key               INT NOT NULL,
    shipping_method_key    INT,
    quantity               INT DEFAULT 1,
    unit_price             DECIMAL(10,2),
    total_amount           DECIMAL(12,2)
);
GO

/*=============Fact_Sales==============*/

ALTER TABLE Fact_Sales
ADD CONSTRAINT FK_Fact_Book
FOREIGN KEY (book_key) REFERENCES Dim_Book(book_key);

ALTER TABLE Fact_Sales
ADD CONSTRAINT FK_Fact_Customer
FOREIGN KEY (customer_key) REFERENCES Dim_Customer(customer_key);

ALTER TABLE Fact_Sales
ADD CONSTRAINT FK_Fact_Date
FOREIGN KEY (date_key) REFERENCES DimDate(DateKey);

ALTER TABLE Fact_Sales
ADD CONSTRAINT FK_Fact_Shipping
FOREIGN KEY (shipping_method_key) 
REFERENCES Dim_Shipping_Method(shipping_method_key);


CREATE CLUSTERED COLUMNSTORE INDEX CCI_Fact_Sales
ON Fact_Sales;
GO

USE gravity_books_OLAP
EXEC sp_changedbowner 'sa'
ALTER AUTHORIZATION ON DATABASE::gravity_books_OLAP TO sa;