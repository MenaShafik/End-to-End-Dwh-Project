


CREATE DATABASE gravityBooksDW
use gravityBooksDW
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
book_key            INT IDENTITY(1,3) PRIMARY KEY,
book_id             INT,
title               NVARCHAR(400),
isbn                NVARCHAR(13),
num_pages           INT,
publication_date    DATE,
publisher_name      NVARCHAR(255),
language_name       NVARCHAR(50),
author_name			NVARCHAR(MAX),

);
GO

CREATE INDEX IX_Dim_Book_BookID ON Dim_Book(book_id);

/*=============Dim_Customer==============*/
CREATE TABLE Dim_Customer (
    customer_key    INT IDENTITY(2,2) PRIMARY KEY,
    customer_id     INT,
    first_name      NVARCHAR(200),
    last_name       NVARCHAR(200),
    email           NVARCHAR(350),
	street_number	NVARCHAR(20),
	street_name		NVARCHAR(200),
    country_name    NVARCHAR(200),
    city            NVARCHAR(100),
	address_status	NVARCHAR(30),
	StartDate DATETIME NOT NULL DEFAULT GETDATE(),
    EndDate DATETIME NULL,
	is_current BIT NOT NULL DEFAULT 1
);
GO

CREATE INDEX IX_Dim_Customer_CustomerID ON Dim_Customer(customer_id,is_current);

/*=============Dim_Shipping_Method==============*/
	CREATE TABLE Dim_Shipping_Method (
	shipping_method_key  INT IDENTITY(3,4) PRIMARY KEY,
	method_id            INT,
	method_name          NVARCHAR(100),
	);
	GO

	CREATE INDEX IX_Dim_Shipping_Method_MethodID 
	ON Dim_Shipping_Method(method_id);


/*=============dim_order_status==============*/

CREATE TABLE dim_order_status (
    order_status_key    INT IDENTITY(3,4) PRIMARY KEY,
    status_id           INT NOT NULL,  -- natural key
    status_value        NVARCHAR(20)
);
go 
CREATE INDEX IX_Dim_order_status_Status_id 
ON dim_order_status(status_id);


/*=============Fact_Sales==============*/
CREATE TABLE Fact_Sales (
    sales_key              BIGINT IDENTITY(4,3) PRIMARY KEY,
    book_key               INT NOT NULL,
    customer_key           INT NOT NULL,
    date_key               INT NOT NULL,
    shipping_method_key    INT,
	order_status_key	   INT,
    order_id               INT,
    quantity               INT DEFAULT 1,
    unit_price             DECIMAL(10,2),
	shipping_cost          DECIMAL(6,2),
    total_amount           DECIMAL(12,2),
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

ALTER TABLE Fact_Sales
ADD  CONSTRAINT fk_status
FOREIGN KEY (order_status_key) 
REFERENCES dim_order_status(order_status_key)


USE gravityBooksDW
EXEC sp_changedbowner 'sa'
ALTER AUTHORIZATION ON DATABASE::gravityBooksDW TO sa;
