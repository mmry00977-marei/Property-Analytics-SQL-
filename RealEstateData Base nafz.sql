-- Database: RealEstateDB

CREATE DATABASE RealEstateDB;


USE RealEstateDB;


-- Table Locations 
CREATE TABLE Locations (
    LocationID INT IDENTITY(1,1) PRIMARY KEY,
    LocationName NVARCHAR(100) NOT NULL UNIQUE
);


-- Table Properties 
CREATE TABLE Properties (
    PropertyID INT IDENTITY(1,1) PRIMARY KEY,
    LocationID INT NOT NULL,
    Area DECIMAL(10,2) NOT NULL,           -- Squared meters
    Bedrooms TINYINT NOT NULL,
    Bathrooms TINYINT NOT NULL,
    HouseAge SMALLINT NOT NULL,            --  years
    Price BIGINT NOT NULL,                 --  EGP
    PricePerSqm AS (CASE WHEN Area > 0 THEN Price / Area ELSE 0 END) PERSISTED,  -- Computed Column
    
    CONSTRAINT FK_Properties_Locations 
        FOREIGN KEY (LocationID) REFERENCES Locations(LocationID),
    
    CONSTRAINT CHK_Area_Positive CHECK (Area > 0),
    CONSTRAINT CHK_Price_Positive CHECK (Price > 0)
);


-- Indexes 4Higher Performance
CREATE NONCLUSTERED INDEX IX_Properties_LocationID ON Properties(LocationID);
CREATE NONCLUSTERED INDEX IX_Properties_Price ON Properties(Price DESC);
CREATE NONCLUSTERED INDEX IX_Properties_Area ON Properties(Area);
CREATE NONCLUSTERED INDEX IX_Properties_Bedrooms ON Properties(Bedrooms);
CREATE NONCLUSTERED INDEX IX_Properties_PricePerSqm ON Properties(PricePerSqm DESC);


-- ===============================================


-- Insert Locations first
INSERT INTO Locations (LocationName)
VALUES 
    ('Cairo'), ('Giza'), ('Alexandria'), ('New Cairo');

-- Insert Properties
INSERT INTO Properties (LocationID, Area, Bedrooms, Bathrooms, HouseAge, Price)
SELECT 
    l.LocationID,
    c.Area,
    c.Bedrooms,
    c.Bathrooms,
    c.HouseAge,
    c.Price
FROM (
    VALUES
        ('Cairo', 120, 3, 2, 10, 1500000),
        ('Giza', 200, 4, 3, 5, 2500000),
        ('Alexandria', 150, 3, 2, 8, 1800000),
        ('Cairo', 90, 2, 1, 15, 900000),
        ('New Cairo', 300, 5, 4, 2, 4000000),
        ('Giza', 220, 4, 3, 7, 2700000),
        ('Alexandria', 170, 3, 2, 6, 2000000),
        ('Cairo', 110, 2, 2, 12, 1200000),
        ('New Cairo', 250, 4, 3, 3, 3500000),
        ('Giza', 130, 3, 2, 9, 1600000),
        ('Alexandria', 140, 3, 2, 10, 1700000),
        ('New Cairo', 280, 5, 4, 1, 4200000),
        ('Cairo', 160, 3, 2, 11, 1900000),
        ('Giza', 100, 2, 1, 14, 1000000),
        ('Alexandria', 210, 4, 3, 4, 2600000)
) AS c (LocationName, Area, Bedrooms, Bathrooms, HouseAge, Price)
INNER JOIN Locations l ON l.LocationName = c.LocationName;

-- ===========================================
-- Average Prices by City

SELECT 
    l.LocationName AS City,
    COUNT(*) AS Number_of_Properties,
    AVG(CAST(Price AS DECIMAL(18,2))) AS Avg_Price,
    MIN(Price) AS Min_Price,
    MAX(Price) AS Max_Price
FROM Properties p
JOIN Locations l ON p.LocationID = l.LocationID
GROUP BY l.LocationName
ORDER BY Avg_Price DESC;


-- =================================================
    -- The Cheapest & Most Expensive Properties --
-- =================================================

-- Cheapest 5 Properties
SELECT TOP 5 
    p.PropertyID,
    l.LocationName AS City,
    p.Area,
    p.Bedrooms,
    p.Bathrooms,
    p.HouseAge,
    p.Price,
    p.PricePerSqm AS Price_Per_Sqm
FROM Properties p
JOIN Locations l ON p.LocationID = l.LocationID
ORDER BY p.Price ASC;


-- Most Expensive 5 Properties
SELECT TOP 5 
    p.PropertyID,
    l.LocationName AS City,
    p.Area,
    p.Bedrooms,
    p.Bathrooms,
    p.HouseAge,
    p.Price,
    p.PricePerSqm AS Price_Per_Sqm
FROM Properties p
JOIN Locations l ON p.LocationID = l.LocationID
ORDER BY p.Price DESC;


-- ==========================================================

-- Filter Properties by Bedrooms and Area
SELECT 
    l.LocationName AS City,
    p.Area,
    p.Bedrooms,
    p.Bathrooms,
    p.Price,
    p.PricePerSqm AS Price_Per_Sqm
FROM Properties p
JOIN Locations l ON p.LocationID = l.LocationID
WHERE p.Bedrooms >= 3 
  AND p.Area >= 150
ORDER BY p.PricePerSqm ASC;


-- ================================================

-- House Age Impact on Price Analysis
SELECT 
    CASE 
        WHEN HouseAge <= 5 THEN '0-5 Years'
        WHEN HouseAge <= 10 THEN '6-10 Years'
        ELSE 'More than 10 Years'
    END AS Age_Category,
    COUNT(*) AS Number_of_Properties,
    AVG(Price) AS Avg_Price,
    AVG(PricePerSqm) AS Avg_Price_Per_Sqm
FROM Properties
GROUP BY 
    CASE 
        WHEN HouseAge <= 5 THEN '0-5 Years'
        WHEN HouseAge <= 10 THEN '6-10 Years'
        ELSE 'More than 10 Years'
    END
ORDER BY Avg_Price_Per_Sqm DESC;


-- ==========================================

-- Top 5 Properties by Price Per Sqm
SELECT TOP 5 
    p.PropertyID,
    l.LocationName AS City,
    p.Area,
    p.Bedrooms,
    p.Bathrooms,
    p.HouseAge,
    p.Price,
    p.PricePerSqm AS Price_Per_Sqm
FROM Properties p
JOIN Locations l ON p.LocationID = l.LocationID
ORDER BY p.PricePerSqm DESC;
