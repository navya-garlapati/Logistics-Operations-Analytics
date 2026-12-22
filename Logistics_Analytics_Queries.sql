
USE LogisticsAnalyticsDB;
GO
--Question 1: How many orders are in each shipment status?

SELECT
    ShipmentStatus,
    COUNT(*) AS TotalShipments
FROM dbo.Shipments$
GROUP BY ShipmentStatus
ORDER BY TotalShipments DESC;

--Question 2:Which warehouse handles the highest number of orders?

SELECT
    w.WarehouseName,
    w.City,
    COUNT(o.OrderID) AS TotalOrders
FROM dbo.Orders$ o
INNER JOIN dbo.Warehouses$ w
    ON o.WarehouseID = w.WarehouseID
GROUP BY
    w.WarehouseName,
    w.City
ORDER BY TotalOrders DESC;

--Question: How many shipments has each delivery partner handled, and how many were successfully delivered?

 SELECT
    dp.PartnerName,
    COUNT(s.OrderID) AS TotalShipments,
    SUM(CASE
        WHEN s.ShipmentStatus = 'Delivered' THEN 1
        ELSE 0
    END) AS DeliveredShipments
FROM dbo.Shipments$ s
INNER JOIN dbo.Delivery_Partners$ dp
    ON s.PartnerID = dp.PartnerID
GROUP BY dp.PartnerName
ORDER BY DeliveredShipments DESC;
 
 --Calculate delivery success percentage by partner
 
SELECT
    dp.PartnerName,
    COUNT(s.OrderID) AS TotalShipments,
    SUM(CASE
        WHEN s.ShipmentStatus = 'Delivered' THEN 1
        ELSE 0
    END) AS DeliveredShipments,
    CAST(
        SUM(CASE WHEN s.ShipmentStatus = 'Delivered' THEN 1.0 ELSE 0 END)
        / NULLIF(COUNT(s.OrderID), 0) * 100
        AS DECIMAL(5,2)
    ) AS DeliveryRate
FROM dbo.Shipments$ s
INNER JOIN dbo.Delivery_Partners$ dp
    ON s.PartnerID = dp.PartnerID
GROUP BY dp.PartnerName
ORDER BY DeliveryRate DESC;
 
 --Question 5: How many orders has each customer placed?
  
  SELECT
    c.CustomerID,
    c.CustomerName,
    COUNT(o.OrderID) AS TotalOrders
FROM dbo.Orders$ o
INNER JOIN dbo.Customers$ c
    ON o.CustomerID = c.CustomerID
GROUP BY
    c.CustomerID,
    c.CustomerName
ORDER BY TotalOrders DESC;

--Question 6: – Top 10 Customers

SELECT TOP 10
    c.CustomerID,
    c.CustomerName,
    COUNT(o.OrderID) AS TotalOrders
FROM dbo.Orders$ o
INNER JOIN dbo.Customers$ c
    ON o.CustomerID = c.CustomerID
GROUP BY
    c.CustomerID,
    c.CustomerName
ORDER BY TotalOrders DESC;

--Question 7: How does order volume change month by month?

SELECT
    YEAR(OrderDate) AS OrderYear,
    MONTH(OrderDate) AS OrderMonth,
    COUNT(OrderID) AS TotalOrders
FROM dbo.Orders$
GROUP BY
    YEAR(OrderDate),
    MONTH(OrderDate)
ORDER BY
    OrderYear,
    OrderMonth;

--Query 8 – Monthly Delivery Performance

SELECT
    YEAR(o.OrderDate) AS OrderYear,
    MONTH(o.OrderDate) AS OrderMonth,
    COUNT(s.OrderID) AS TotalShipments,
    SUM(CASE
        WHEN s.ShipmentStatus = 'Delivered' THEN 1
        ELSE 0
    END) AS DeliveredShipments,
    SUM(CASE
        WHEN s.ShipmentStatus = 'Delayed' THEN 1
        ELSE 0
    END) AS DelayedShipments
FROM dbo.Shipments$ s
INNER JOIN dbo.Orders$ o
    ON s.OrderID = o.OrderID
GROUP BY
    YEAR(o.OrderDate),
    MONTH(o.OrderDate)
ORDER BY
    OrderYear,
    OrderMonth;

   -- Query 9 – Delayed Shipments Analysis

SELECT
    dp.PartnerName,
    COUNT(s.OrderID) AS DelayedShipments
FROM dbo.Shipments$ s
INNER JOIN dbo.Delivery_Partners$ dp
    ON s.PartnerID = dp.PartnerID
WHERE s.ShipmentStatus = 'Delayed'
GROUP BY dp.PartnerName
ORDER BY DelayedShipments DESC;

--Question 10: Which warehouse has the highest delivery success rate?

SELECT
    w.WarehouseName,
    COUNT(s.OrderID) AS TotalShipments,
    SUM(CASE
        WHEN s.ShipmentStatus = 'Delivered' THEN 1
        ELSE 0
    END) AS DeliveredShipments,
    CAST(
        SUM(CASE
            WHEN s.ShipmentStatus = 'Delivered' THEN 1.0
            ELSE 0
        END) / NULLIF(COUNT(s.OrderID), 0) * 100
        AS DECIMAL(5,2)
    ) AS DeliveryRate
FROM dbo.Shipments$ s
INNER JOIN dbo.Orders$ o
    ON s.OrderID = o.OrderID
INNER JOIN dbo.Warehouses$ w
    ON o.WarehouseID = w.WarehouseID
GROUP BY w.WarehouseName
ORDER BY DeliveryRate DESC;

--Query 11 – City-wise Order Analysis

SELECT
    w.City,
    w.State,
    COUNT(o.OrderID) AS TotalOrders
FROM dbo.Orders$ o
INNER JOIN dbo.Warehouses$ w
    ON o.WarehouseID = w.WarehouseID
GROUP BY
    w.City,
    w.State
ORDER BY TotalOrders DESC;

-- Question12: How many delivered shipments arrived on time versus late?

SELECT
    CASE
        WHEN ActualDeliveryDate <= ExpectedDeliveryDate
            THEN 'On Time'
        ELSE 'Late'
    END AS DeliveryPerformance,
    COUNT(*) AS TotalShipments
FROM dbo.Shipments$
WHERE ShipmentStatus = 'Delivered'
GROUP BY
    CASE
        WHEN ActualDeliveryDate <= ExpectedDeliveryDate
            THEN 'On Time'
        ELSE 'Late'
    END
ORDER BY TotalShipments DESC;

--Query 13 – Revenue Analysis by Product Category

SELECT
    ProductCategory,
    COUNT(OrderID) AS TotalOrders,
    SUM(Quantity) AS TotalQuantity,
    CAST(SUM(Ordervalue) AS DECIMAL(12,2)) AS TotalRevenue
FROM dbo.Orders$
GROUP BY ProductCategory
ORDER BY TotalRevenue DESC;

--question 14: How does revenue change month by month?

SELECT
    YEAR(OrderDate) AS OrderYear,
    MONTH(OrderDate) AS OrderMonth,
    COUNT(OrderID) AS TotalOrders,
    CAST(SUM(Ordervalue) AS DECIMAL(12,2)) AS MonthlyRevenue
FROM dbo.Orders$
GROUP BY
    YEAR(OrderDate),
    MONTH(OrderDate)
ORDER BY
    OrderYear,
    OrderMonth;

--question 15: Which warehouses generate the highest revenue?

WITH WarehouseRevenue AS
(
    SELECT
        w.WarehouseName,
        w.City,
        SUM(o.OrderValue) AS TotalRevenue
    FROM dbo.Orders$ o
    INNER JOIN dbo.Warehouses$ w
        ON o.WarehouseID = w.WarehouseID
    GROUP BY
        w.WarehouseName,
        w.City
)
SELECT
    WarehouseName,
    City,
    CAST(TotalRevenue AS DECIMAL(12,2)) AS TotalRevenue,
    RANK() OVER (ORDER BY TotalRevenue DESC) AS RevenueRank
FROM WarehouseRevenue
ORDER BY RevenueRank;

