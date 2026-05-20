/*
  PROJECT : AdventureWorks Business Analysis
  AUTHOR  : Handahamé DIA | DATE : May 2026
  TOOL    : SQL Server
*/

-- ===
-- Ex1 : Total sales by region
-- Context  : Management wants to identify the best performing regions
-- Objective: Calculate total sales by region
-- Recipient: Sales Management

-- the number of years 
SELECT  DISTINCT YEAR(ssoh.OrderDate) AS Year
FROM Sales.SalesOrderHeader ssoh
ORDER BY Year ASC 
-- 

SELECT 
    st.Name AS SalesRegion_Name,
    st.CountryRegionCode AS Country,
    st.[Group] AS SalesGroup,
    SUM(ssoh.TotalDue) AS Total_Sales
FROM Sales.SalesTerritory st
INNER JOIN Sales.SalesOrderHeader ssoh
ON st.TerritoryID = ssoh.TerritoryID
WHERE YEAR(ssoh.OrderDate) = 2014
GROUP BY st.NAME, st.CountryRegionCode, st.[Group]
ORDER BY Total_Sales DESC;

-- ===
-- Ex2 : Active customers
-- Context  : The sales team wants to identify customers who have recently placed orders
-- Objective: List customers with at least one order
-- Recipient: Sales Team

SELECT
    pp.FirstName + ' ' + pp.LastName AS Customer_Name,
    sc.CustomerID, 
    COUNT(ssoh.SalesOrderNumber) AS Total_Orders,
    SUM(ssoh.TotalDue) AS Total_Spent
FROM Sales.SalesOrderHeader ssoh
INNER JOIN Sales.Customer sc 
ON ssoh.CustomerID = sc.CustomerID
INNER JOIN Person.Person pp
ON sc.PersonID = pp.BusinessEntityID
GROUP BY pp.FirstName + ' ' + pp.LastName, sc.CustomerID
ORDER BY Total_Orders DESC;

-- ===
-- Ex3 : Total sales by product category
-- Context  : The product team wants to identify the most profitable categories
-- Objective: Calculate total sales per category
-- Recipient: Product Team 

SELECT
    ppc.Name AS Category_Name,
    SUM(ssod.LineTotal) AS CategoryTotal_Sales
FROM Sales.SalesOrderDetail ssod
INNER JOIN Production.Product ppr
ON ssod.ProductID = ppr.ProductID
INNER JOIN Production.ProductSubcategory ppsc
ON ppr.ProductSubcategoryID = ppsc.ProductSubcategoryID
INNER JOIN Production.ProductCategory ppc
ON ppsc.ProductCategoryID = ppc.ProductCategoryID
GROUP BY ppc.Name
ORDER BY CategoryTotal_Sales DESC;

-- ===
-- Ex4 : Total sales by sales agent
-- Context  : Management wants to evaluate each agent's performance
-- Objective: Calculate total sales per agent
-- Recipient: General Management

SELECT
    pp.FirstName + ' ' + pp.LastName AS SalesPerson_Name,
    ssp.SalesQuota AS Sales_Quota,
    ssp.Bonus AS Bonus,
    ssp.CommissionPct AS Commission,
    SUM(ssoh.TotalDue) AS Total_Sales
FROM Sales.SalesOrderHeader ssoh
INNER JOIN Person.Person pp
ON ssoh.SalesPersonID = pp.BusinessEntityID
INNER JOIN Sales.SalesPerson ssp
ON pp.BusinessEntityID = ssp.BusinessEntityID
GROUP BY pp.FirstName + ' ' + pp.LastName, ssp.SalesQuota, ssp.Bonus, ssp.CommissionPct
ORDER BY Total_Sales DESC;

-- ===
-- Ex5 : Top 5 most profitable products
-- Context  : The product team wants to focus on best performing products
-- Objective: Identify top 5 products by revenue
-- Recipient: Product Team

SELECT TOP 5 WITH TIES
    ppr.Name AS Product_Name,
    SUM(ssod.LineTotal) AS Total_Revenue
FROM Sales.SalesOrderDetail ssod
INNER JOIN Production.Product ppr
ON ssod.ProductID = ppr.ProductID
GROUP BY ppr.Name
ORDER BY Total_Revenue DESC;

-- ===
-- Ex6 : Sales by customer segment
-- Context  : The sales team wants to analyze revenue contribution per customer segment
-- Objective: Calculate total sales and number of customers per spending segment
-- Recipient: Sales Team

SELECT 
    Segment,
    COUNT(*) AS NumberClients,
    SUM(Total_Spent) AS TotalRevenue
FROM (
    SELECT 
        pp.FirstName + ' ' + pp.LastName AS Customer_Name,
        SUM(ssoh.TotalDue) AS Total_Spent,
        CASE WHEN SUM(ssoh.TotalDue) < 1000 THEN 'Low'
            WHEN SUM(ssoh.TotalDue) BETWEEN 1000 AND 5000 THEN 'Medium'
            WHEN SUM(ssoh.TotalDue) BETWEEN 5000 AND 10000 THEN 'High'
            ELSE 'VIP' END AS Segment
    FROM Sales.SalesOrderHeader ssoh
    INNER JOIN Sales.Customer sc
    ON ssoh.CustomerID = sc.CustomerID
    INNER JOIN Person.Person pp
    ON sc.PersonID = pp.BusinessEntityID
    GROUP BY pp.FirstName + ' ' + pp.LastName) AS CustomerSegments
GROUP BY Segment
ORDER BY TotalRevenue DESC;

-- ===
-- Ex7 : Customer segmentation by total spent
-- Context  : The sales team wants to assign a spending segment to each individual customer
-- Objective: Assign Low, Medium, High or VIP segment to each customer based on total spent
-- Recipient: Sales Team

SELECT 
    pp.FirstName + ' ' + pp.LastName AS Customer_Name,
    SUM(ssoh.TotalDue) AS Total_Spent,
    CASE 
        WHEN SUM(ssoh.TotalDue) < 1000 THEN 'Low'
        WHEN SUM(ssoh.TotalDue) BETWEEN 1000 AND 5000 THEN 'Medium'
        WHEN SUM(ssoh.TotalDue) BETWEEN 5000 AND 10000 THEN 'High'
        ELSE 'VIP'
    END AS Segment
FROM Sales.SalesOrderHeader ssoh
INNER JOIN Sales.Customer sc
ON ssoh.CustomerID = sc.CustomerID
INNER JOIN Person.Person pp
ON sc.PersonID = pp.BusinessEntityID
GROUP BY pp.FirstName + ' ' + pp.LastName
ORDER BY Total_Spent DESC;

-- ===
-- Ex8 : Top 10 customers by revenue
-- Context  : Management wants to identify the most valuable customers to prioritize
-- Objective: Identify the 10 customers who generated the most revenue
-- Recipient: Sales Management 

SELECT TOP 10 WITH TIES
pp.FirstName + ' ' + pp.LastName AS Customer_Name,
COUNT(ssoh.SalesOrderID) AS Total_Orders,
SUM(ssoh.TotalDue) AS TotalRevenue_Generated
FROM Sales.Customer sc
INNER JOIN Sales.SalesOrderHeader ssoh
ON sc.CustomerID = ssoh.CustomerID
INNER JOIN Person.Person pp
ON sc.PersonID = pp.BusinessEntityID
GROUP BY pp.FirstName + ' ' + pp.LastName
ORDER BY TotalRevenue_Generated DESC

-- ===
-- Ex9 : Online vs Store customers
-- Context  : The sales team wants to understand the difference between online and store customer behavior
-- Objective: Compare total sales and customer count between online and store customers
-- Recipient: Sales Team 

SELECT 
    CASE 
        WHEN  sc.StoreID IS NULL THEN 'Online_Customer'
        ELSE 'Store_Customer'
    END AS Customer_Type,
    COUNT(DISTINCT sc.CustomerID) AS Number_Clients,
           COALESCE (SUM(ssoh.TotalDue),0) AS Total_Revenue
    FROM Sales.Customer sc 
    LEFT JOIN Sales.SalesOrderHeader ssoh
    ON sc.CustomerID = ssoh.CustomerID
    GROUP BY CASE 
        WHEN  sc.StoreID IS NULL THEN 'Online_Customer'
        ELSE 'Store_Customer'
    END
    ORDER BY Total_Revenue DESC

-- ===
-- Ex10 : Most popular products last 12 months
-- ===
-- Context  : The product team wants to identify trending products to optimize stock
-- Objective: Identify most purchased products over the last 12 months

SELECT 
    ppr.Name AS Product_Name,
    SUM(ssod.LineTotal) AS Total_Sales
FROM Sales.SalesOrderDetail ssod
INNER JOIN Sales.SalesOrderHeader ssoh
ON ssod.SalesOrderID = ssoh.SalesOrderID
INNER JOIN Production.Product ppr
ON ssod.ProductID = ppr.ProductID
WHERE ssoh.OrderDate >= (
SELECT DATEADD(MONTH, -12, MAX(OrderDate))
FROM Sales.SalesOrderHeader)
GROUP BY ppr.Name
ORDER BY Total_Sales DESC;

-- ===
-- Ex11 : Sales by product type
-- Context  : The product team wants to analyze performance by product type
-- Objective: Display total sales by product subcategory
-- Recipient: Product Team 

SELECT 
ppc.Name AS Category_Name,
ppsc.Name Subcategory_Name,
SUM(ssod.OrderQty*ssod.UnitPrice) AS Total_Sales
FROM Sales.SalesOrderDetail ssod
INNER JOIN Production.Product ppr
ON ssod.ProductID = ppr.ProductID
INNER JOIN Production.ProductSubCategory ppsc
ON ppr.ProductSubcategoryID = ppsc.ProductSubcategoryID
INNER JOIN Production.ProductCategory ppc
ON ppsc.ProductCategoryID = ppc.ProductCategoryID
GROUP BY ppc.Name , ppsc.Name
ORDER BY Total_Sales DESC;

-- ===
-- Ex12 : Monthly sales per product
-- Context  : The finance team wants to track  monthly revenue per product
-- Objective: Display total sales per product per month over 12 months
-- Recipient: Finance Team 

 SELECT  
 ppr.Name AS Product_Name,
 Month(ssoh.OrderDate) AS Order_Month,
 YEAR(ssoh.OrderDate) AS Order_Year,
 SUM(ssod.OrderQty*ssod.UnitPrice) AS Total_Sales
 FROM Sales.SalesOrderDetail ssod
 INNER JOIN Sales.SalesOrderHeader ssoh
 ON ssod.SalesOrderID = ssoh.SalesOrderID
 INNER JOIN Production.Product ppr
 ON ssod.ProductID = ppr.ProductID
 GROUP BY ppr.Name, Month(ssoh.OrderDate), YEAR(ssoh.OrderDate)
 ORDER BY Order_Year ASC, Order_Month ASC, Total_Sales DESC

-- ===
-- Ex13 : Sales by region and product
-- Context  : Management wants to identify which products perform best in each region
-- Objective: Display total sales per product for each region
-- Recipient: Sales Management 

SELECT  TOP 10 
    sst.Name AS Region_Name,
    ppr.Name AS Product_Name,
    SUM(ssod.LineTotal) AS Total_Sales
 FROM Sales.SalesOrderHeader ssoh
 INNER JOIN Sales.SalesOrderDetail ssod
 ON ssoh.SalesOrderID = ssod.SalesOrderID
 INNER JOIN Production.Product ppr
 ON ssod.ProductID = ppr.ProductID
 INNER JOIN Sales.SalesTerritory sst
 ON ssoh.TerritoryID = sst.TerritoryID
 GROUP BY sst.Name, ppr.Name
 ORDER BY Region_Name ASC, Total_Sales DESC 

-- ===
-- -- Ex14 : Product rejection rate
-- Context  : The finance team wants to identify products with high rejection rates
-- Objective: Calculate rejection rate per product Status 3 = Rejected purchase orders  used as proxy for product returns
-- Recipient: Finance Team


SELECT TOP 10
	ppr.Name AS Product_Name,
	SUM(ppod.OrderQty) AS Total_Sold,
	SUM(CASE WHEN ppoh.status = 3 THEN ppod.OrderQty ELSE 0 END) AS Total_Returned,
	ROUND(CAST (SUM(CASE WHEN ppoh.status = 3 THEN ppod.OrderQty ELSE 0 END) AS FLOAT) / NULLIF(SUM(ppod.OrderQty), 0  ) * 100, 2) AS Rejection_Rate_Pct
FROM Purchasing.PurchaseOrderDetail ppod
INNER JOIN  Purchasing.PurchaseOrderHeader ppoh
ON ppod.PurchaseOrderID = ppoh.PurchaseOrderID
INNER JOIN Production.Product ppr
ON ppod.ProductID = ppr.ProductID
GROUP BY ppr.Name
ORDER BY Rejection_Rate_Pct ASC


-- ===
-- Ex15 : Product profitability and least profitable products
-- Objective: Identify profitable products and those not generating enough revenue
-- Recipient: General Management
-- FR : Affiche le nom du produit, le revenu total, le coût total et la marge bénéficiaire %, trié du plus au moins rentable


SELECT TOP 10
	ppr.Name AS Product_Name,
    SUM(ssod.OrderQty) AS Total_Oders,
    SUM(ssod.OrderQty * (ssod.UnitPrice * (1 - ssod.UnitPriceDiscount))) AS Total_Revenue, 
    SUM(ssod.OrderQty * ppr.StandardCost) AS Total_Cost,
   SUM(ssod.OrderQty * (ssod.UnitPrice * (1 - ssod.UnitPriceDiscount)))
    - SUM(ssod.OrderQty * ppr.StandardCost) AS Gross_Profit,
	ROUND(CAST (  (SUM(ssod.OrderQty * (ssod.UnitPrice * (1 - ssod.UnitPriceDiscount))) - SUM(ssod.OrderQty * ppr.StandardCost))  AS FLOAT) / NULLIF(SUM(ssod.OrderQty * ssod.UnitPrice), 0  ) * 100, 2) AS  Margin_Rate_Pct
FROM sales.SalesOrderDetail ssod
INNER JOIN Production.Product ppr
ON ssod.ProductID = ppr.ProductID
GROUP BY ppr.Name
ORDER BY Margin_Rate_Pct ASC;

