-- Assignment 07: Data Warehouse for X-Mart
-- PRN: 23510014

-- 1. Create Database
DROP DATABASE IF EXISTS xmart_dw;
CREATE DATABASE xmart_dw;
\c xmart_dw;

-- 2. Create Dimensions

CREATE TABLE DimDate (
    DateKey INT PRIMARY KEY,
    Date DATE,
    DayName VARCHAR(15),
    WeekOfYear INT,
    Month INT,
    MonthName VARCHAR(15),
    Quarter INT,
    Year INT,
    IsWeekday BOOLEAN
);

CREATE TABLE DimTime (
    TimeKey INT PRIMARY KEY,
    TimeAltKey TIME,
    HourlyBucket VARCHAR(20),
    DayTimeBucket VARCHAR(20)
);

CREATE TABLE DimProduct (
    ProductKey SERIAL PRIMARY KEY,
    ProductName VARCHAR(100),
    ProductCost DECIMAL(10, 2)
);

CREATE TABLE DimCustomer (
    CustomerKey SERIAL PRIMARY KEY,
    CustomerName VARCHAR(100),
    Gender VARCHAR(10)
);

CREATE TABLE DimStores (
    StoreKey SERIAL PRIMARY KEY,
    StoreName VARCHAR(100),
    StoreLocation VARCHAR(255),
    City VARCHAR(100),
    State VARCHAR(100),
    Country VARCHAR(100)
);

CREATE TABLE DimSalesPerson (
    SalesPersonKey SERIAL PRIMARY KEY,
    SalesPersonName VARCHAR(100),
    StoreKey INT REFERENCES DimStores(StoreKey)
);

-- 3. Create Fact Table

CREATE TABLE FactProductSales (
    TransactionID SERIAL PRIMARY KEY,
    SalesInvoiceNumber INT,
    DateKey INT REFERENCES DimDate(DateKey),
    TimeKey INT REFERENCES DimTime(TimeKey),
    StoreKey INT REFERENCES DimStores(StoreKey),
    CustomerKey INT REFERENCES DimCustomer(CustomerKey),
    ProductKey INT REFERENCES DimProduct(ProductKey),
    SalesPersonKey INT REFERENCES DimSalesPerson(SalesPersonKey),
    Quantity INT,
    TotalAmount DECIMAL(10, 2),
    ActualCost DECIMAL(10, 2)
);

-- 4. Pre-Populate Data

INSERT INTO DimDate (DateKey, Date, DayName, WeekOfYear, Month, MonthName, Quarter, Year, IsWeekday) VALUES 
(20260201, '2026-02-01', 'Sunday', 5, 2, 'February', 1, 2026, FALSE),
(20260202, '2026-02-02', 'Monday', 6, 2, 'February', 1, 2026, TRUE),
(20260208, '2026-02-08', 'Sunday', 6, 2, 'February', 1, 2026, FALSE);

INSERT INTO DimTime (TimeKey, TimeAltKey, HourlyBucket, DayTimeBucket) VALUES 
(103000, '10:30:00', '10-11', 'Morning'),
(142000, '14:20:00', '14-15', 'Afternoon'),
(110000, '11:00:00', '11-12', 'Morning');

INSERT INTO DimProduct (ProductName, ProductCost) VALUES
('Laptop', 40000), ('Smartphone', 15000), ('Coffee Maker', 2000);

INSERT INTO DimCustomer (CustomerName, Gender) VALUES
('John Doe', 'Male'), ('Jane Smith', 'Female');

INSERT INTO DimStores (StoreName, StoreLocation, City, State, Country) VALUES
('X-Mart East', 'Sector 5', 'Pune', 'Maharashtra', 'India'),
('X-Mart West', 'Bandra', 'Mumbai', 'Maharashtra', 'India');

INSERT INTO DimSalesPerson (SalesPersonName, StoreKey) VALUES
('Rahul Sharma', 1), ('Amit Patel', 2);

INSERT INTO FactProductSales (SalesInvoiceNumber, DateKey, TimeKey, StoreKey, CustomerKey, ProductKey, SalesPersonKey, Quantity, TotalAmount, ActualCost) VALUES
(1, 20260201, 103000, 1, 1, 1, 1, 1, 55000.00, 40000.00),
(2, 20260201, 142000, 2, 2, 2, 2, 2, 44000.00, 30000.00),
(1, 20260202, 110000, 1, 1, 3, 1, 5, 17500.00, 10000.00),
(3, 20260208, 103000, 1, 2, 2, 1, 1, 22000.00, 15000.00);

-- 5. Analytical Queries (OLAP)

-- Q1. Daily, weekly, monthly, quarterly profit of each store
SELECT 
    s.StoreName, d.Year, d.Quarter, d.MonthName, d.WeekOfYear, d.Date,
    SUM(f.TotalAmount - f.ActualCost) AS TotalProfit
FROM FactProductSales f
JOIN DimStores s ON f.StoreKey = s.StoreKey
JOIN DimDate d ON f.DateKey = d.DateKey
GROUP BY ROLLUP (s.StoreName, d.Year, d.Quarter, d.MonthName, d.WeekOfYear, d.Date)
ORDER BY s.StoreName, d.Year, d.Quarter, d.MonthName, d.WeekOfYear, d.Date;

-- Q2. Comparison of sales and profit on various time periods
SELECT 
    d.Year, d.Quarter, d.MonthName,
    SUM(f.TotalAmount) AS TotalSales,
    SUM(f.TotalAmount - f.ActualCost) AS TotalProfit
FROM FactProductSales f
JOIN DimDate d ON f.DateKey = d.DateKey
GROUP BY ROLLUP (d.Year, d.Quarter, d.MonthName)
ORDER BY d.Year, d.Quarter, d.MonthName;

-- Q3. Comparison of sales in various time bands of the day
SELECT 
    t.DayTimeBucket,
    SUM(f.TotalAmount) AS TotalSales
FROM FactProductSales f
JOIN DimTime t ON f.TimeKey = t.TimeKey
GROUP BY t.DayTimeBucket
ORDER BY TotalSales DESC;

-- Q4. Which product has more demand on which location?
SELECT 
    s.City,
    p.ProductName,
    SUM(f.Quantity) AS TotalQuantity
FROM FactProductSales f
JOIN DimStores s ON f.StoreKey = s.StoreKey
JOIN DimProduct p ON f.ProductKey = p.ProductKey
GROUP BY s.City, p.ProductName
ORDER BY s.City, TotalQuantity DESC;

-- Q5. Trend of sales by time period of the day over the week, month, and year
SELECT 
    d.Year, d.MonthName, d.WeekOfYear, d.DayName, t.DayTimeBucket,
    SUM(f.TotalAmount) AS TotalSales
FROM FactProductSales f
JOIN DimDate d ON f.DateKey = d.DateKey
JOIN DimTime t ON f.TimeKey = t.TimeKey
GROUP BY ROLLUP (d.Year, d.MonthName, d.WeekOfYear, d.DayName, t.DayTimeBucket)
ORDER BY d.Year, d.MonthName, d.WeekOfYear, d.DayName;

-- Q6. On what day sales is higher?
SELECT 
    d.Date,
    d.DayName,
    SUM(f.TotalAmount) AS TotalSales
FROM FactProductSales f
JOIN DimDate d ON f.DateKey = d.DateKey
GROUP BY d.Date, d.DayName
ORDER BY TotalSales DESC
LIMIT 1;

-- Q7. Every Sunday of this month, what is sales and profit?
SELECT 
    d.Date,
    SUM(f.TotalAmount) AS TotalSales,
    SUM(f.TotalAmount - f.ActualCost) AS TotalProfit
FROM FactProductSales f
JOIN DimDate d ON f.DateKey = d.DateKey
WHERE d.DayName = 'Sunday' AND d.Month = 2 AND d.Year = 2026
GROUP BY d.Date;

-- Q8. Trend of sales on weekday and weekend?
SELECT 
    CASE WHEN d.IsWeekday THEN 'Weekday' ELSE 'Weekend' END AS DayType,
    SUM(f.TotalAmount) AS TotalSales
FROM FactProductSales f
JOIN DimDate d ON f.DateKey = d.DateKey
GROUP BY CASE WHEN d.IsWeekday THEN 'Weekday' ELSE 'Weekend' END;

-- Q9. Weekly, monthly and yearly sales comparison for KPI
SELECT 
    d.Year,
    d.MonthName,
    d.WeekOfYear,
    SUM(f.TotalAmount) AS TotalSales
FROM FactProductSales f
JOIN DimDate d ON f.DateKey = d.DateKey
GROUP BY ROLLUP(d.Year, d.MonthName, d.WeekOfYear)
ORDER BY d.Year, d.MonthName, d.WeekOfYear;
