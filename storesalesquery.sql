-------------
--Data Preparation & Cleaning Scripts
-------------
--1.Remove Duplicate Rows Based ON Row_ID

WITH cte AS (
    SELECT *, ROW_NUMBER() OVER (PARTITION BY Row_ID ORDER BY Row_ID) AS rn
    FROM storesales
)
DELETE FROM cte WHERE rn > 1;


-- 2.Handle Missing Values

-- check missing values
SELECT 
    SUM(CASE WHEN Order_ID IS NULL THEN 1 ELSE 0 END) AS Missing_OrderID,
    SUM(CASE WHEN Order_Date IS NULL THEN 1 ELSE 0 END) AS Missing_OrderDate,
    SUM(CASE WHEN Customer_ID IS NULL THEN 1 ELSE 0 END) AS Missing_CustomerID,
    SUM(CASE WHEN Ship_Date IS NULL THEN 1 ELSE 0 END) AS Missing_ShipDate,
    SUM(CASE WHEN Sales IS NULL THEN 1 ELSE 0 END) AS Missing_Sales,
    SUM(CASE WHEN Profit IS NULL THEN 1 ELSE 0 END) AS Missing_Profit
FROM storesales

-- Remove rows with critical missing values
DELETE FROM storesales
WHERE Order_Date IS NULL
   OR Ship_Date IS NULL
   OR Customer_ID IS NULL
   OR Sales IS NULL
   OR Profit IS NULL;


-- Replace missing text fields with 'Unknown'
UPDATE storesales
SET Segment = ISNULL(Segment, 'Unknown'),
    Region = ISNULL(Region, 'Unknown'),
    Category = ISNULL(Category, 'Unknown');

--3. Convert Data Types

-- Convert date fields
ALTER TABLE storesales
ALTER COLUMN Order_Date DATE;

ALTER TABLE storesales
ALTER COLUMN Ship_Date DATE;

-- Convert numeric fields
ALTER TABLE storesales
ALTER COLUMN Sales DECIMAL(18,2);

ALTER TABLE storesales
ALTER COLUMN Quantity INT;

ALTER TABLE storesales
ALTER COLUMN Discount DECIMAL(5,2);

ALTER TABLE storesales
ALTER COLUMN Profit DECIMAL(18,2);

-- Keep Postal Code as text
ALTER TABLE storesales
ALTER COLUMN Postal_Code NVARCHAR(20);

--4. Consistency & Logic Check

-- Standardize text (trim spaces, proper case)
UPDATE storesales
SET Segment = LTRIM(RTRIM(Segment)),
    Category = LTRIM(RTRIM(Category)),
    Sub_Category = LTRIM(RTRIM(Sub_Category)),
    Region = LTRIM(RTRIM(Region));

-- Check invalid Ship_Date < Order_Date
SELECT * 
FROM storesales
WHERE Ship_Date < Order_Date;


--5.Feature Engineering 

-- Add derived fields
ALTER TABLE storesales ADD Order_Year INT;
ALTER TABLE storesales ADD Order_Month INT;
ALTER TABLE storesales ADD Shipping_Days INT;
ALTER TABLE storesales ADD Profit_Margin DECIMAL(10,4);

-- Update values
UPDATE storesales
SET Order_Year = YEAR(Order_Date),
    Order_Month = MONTH(Order_Date),
    Shipping_Days = DATEDIFF(DAY, Order_Date, Ship_Date),
    Profit_Margin = CASE WHEN Sales <> 0 THEN Profit / Sales ELSE 0 END;


--Outlier Detection

-- Unusual discounts
SELECT * 
FROM storesales
WHERE Discount > 0.8;  -- more than 80%

-- Negative profit
SELECT * 
FROM storesales
WHERE Profit < 0;

-- Extremely high order quantities
SELECT * 
FROM storesales
WHERE Quantity > 100;


--7. Validation Check

-- Check unique customer mapping
SELECT Customer_ID, COUNT(DISTINCT Customer_Name) AS NameCount
FROM storesales
GROUP BY Customer_ID
HAVING COUNT(DISTINCT Customer_Name) > 1;

-- Verify region-state consistency
SELECT Region, State, COUNT(DISTINCT Region) AS RegionCount
FROM storesales
GROUP BY State, Region
HAVING COUNT(DISTINCT Region) > 1;


----------------------------------------------------------------------------
----------------------------------DATA ANALYSIS-----------------------------
----------------------------------------------------------------------------
---------------------------------
--1. Sales & Revenue Performance
---------------------------------

--1.What is our total revenue and profit for the selected period?
SELECT 
    COUNT(Order_ID) AS Total_Orders,
    SUM(Sales) AS TotalRevenue,
    SUM(Profit) AS TotalProfit
FROM storesales
WHERE Order_Date BETWEEN '2011-01-01' AND '2014-12-31'


--2.How are sales and profit trending month-over-month and year-over-year?
SELECT 
    Order_Year,
    Order_Month, 
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit 
FROM storesales 
GROUP BY Order_Year, Order_Month
ORDER BY Order_Year, Order_Month 

--3.Which month/quarter is peak season for sales?
SELECT
    Order_Month, 
    SUM(Sales) AS Total_Sales
FROM storesales
GROUP BY Order_Month 
ORDER BY Total_Sales DESC

--4.What is the average order value (AOV)?
WITH CTE AS (
        SELECT
            Order_ID, 
            SUM(Sales) AS Total_Sales
        FROM storesales
        GROUP BY Order_ID 
            ) 
SELECT AVG(Total_Sales) AS Average_Sales 
FROM CTE 

--5.What percentage of sales come from high-value (>$500) orders?
SELECT 
    SUM(TotalSales) AS High_Value_Sales,
    SUM(TotalSales) / (SELECT SUM(Sales) FROM storesales) * 100 Percentage_Of_Total_Sales

FROM (
        SELECT 
            Order_ID,
            Sum(Sales) AS Totalsales
        FROM storeSales
        GROUP BY Order_ID
        HAVING Sum(Sales)  > 500
     )  AS High_Value_Orders

--6.Which customers bring the most revenue?
SELECT TOP 10
    Customer_ID,
    Customer_Name,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit
FROM storesales 
GROUP BY Customer_ID,Customer_Name 
ORDER BY Total_Sales DESC

--7.Which customers bring the most profit?
SELECT TOP 10
    Customer_ID,
    Customer_Name,
    SUM(Profit) AS Total_Profit
FROM storesales 
GROUP BY Customer_ID,Customer_Name 
ORDER BY Total_Profit DESC

--8.Which regions contribute the most to revenue?
SELECT 
    Region, 
    SUM(Sales) AS Total_Sales 
FROM storesales
GROUP BY Region
ORDER BY Total_Sales DESC

--9.Which states/cities are underperforming in sales?
SELECT TOP 10 
    State,
    City,
    SUM(Sales) AS Total_Sales 
FROM storesales
GROUP BY State,City 
ORDER BY Total_Sales ASC

--10. What is the Discount impact on profit? 
SELECT 
    CASE 
        WHEN Discount = 0 THEN 'No_Discount'
        WHEN Discount > 0 AND Discount <=0.1 THEN '0% - 10%'
        WHEN Discount > 0.1 AND Discount <= 0.2 THEN '10% - 20%'
        ELSE '20%+'
    END AS Discount_Range,
    SUM(Sales) AS Total_Sales, 
    SUM(Profit) AS Total_Profit,
    AVG(Profit/Sales) AS Average_Profit_Margin
FROM storesales
GROUP BY CASE 
            WHEN Discount = 0 THEN 'No_Discount'
            WHEN Discount > 0 AND Discount <=0.1 THEN '0% - 10%'
            WHEN Discount > 0.1 AND Discount <= 0.2 THEN '10% - 20%'
            ELSE '20%+'
         END
ORDER BY Discount_Range 

-------------------------
--2. Orders & Shipping
-------------------------


--11.How many total orders do we receive per month?
SELECT 
    Order_Year, 
    Order_Month, 
    COUNT(*) AS Total_Orders
FROM storesales
GROUP BY Order_Year, Order_Month
ORDER BY Order_Year, Order_Month

--12.What is the average order size (items per order)?
SELECT 
    AVG(TotalOrders) Average_Order_Size
FROM ( 
    SELECT 
        Order_ID, 
        SUM(Quantity) AS TotalOrders
    FROM storesales
    GROUP BY Order_ID 
    )t

--13.How long does it take to ship an order (average delivery time)?
SELECT 
    AVG(Shipping_Days) AS Average_Shipping_Days
FROM storesales

--14.Which shipping mode is most popular?
SELECT
    Ship_Mode,
    COUNT(DISTINCT Order_ID) AS Total_Orders,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit
FROM storesales
GROUP BY Ship_Mode
ORDER BY Total_Orders DESC 

--15.Which shipping mode is most profitable?
SELECT TOP 1
    Ship_Mode,
    SUM(Profit) AS Total_Profit
FROM storesales
GROUP BY Ship_Mode
ORDER BY Total_Profit DESC 

--16.Do we face delays ( More than 5 day) in certain regions/states?
SELECT 
    Region,
    State,
    Shipping_Days
FROM storesales
WHERE Shipping_Days > 5
ORDER BY Shipping_Days DESC

--17.What is the average discount per order?
SELECT AVG(Discount) AS Average_Discount_Per_Order
FROM storesales

--18.Does a higher discount lead to increased orders or just reduced profit?
SELECT 
    CASE 
        WHEN Discount = 0 THEN 'No Discount'
        WHEN Discount BETWEEN 0.01 AND 0.10 THEN 'Low (1%-10%)'
        WHEN Discount BETWEEN 0.11 AND 0.25 THEN 'Medium (11%-25%)'
        WHEN Discount BETWEEN 0.26 AND 0.50 THEN 'High (26%-50%)'
        ELSE 'Very High (>50%)'
    END AS Discount_Range,
    COUNT(DISTINCT Order_ID) AS Total_Orders,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    AVG(Profit) AS Avg_Profit_Per_Order
FROM storesales
GROUP BY 
    CASE 
        WHEN Discount = 0 THEN 'No Discount'
        WHEN Discount BETWEEN 0.01 AND 0.10 THEN 'Low (1%-10%)'
        WHEN Discount BETWEEN 0.11 AND 0.25 THEN 'Medium (11%-25%)'
        WHEN Discount BETWEEN 0.26 AND 0.50 THEN 'High (26%-50%)'
        ELSE 'Very High (>50%)'
    END
ORDER BY Total_Orders DESC;

--19.Are there customers who always purchase during discounts?
SELECT 
    COUNT( DISTINCT Customer_ID) AS Discount_Taken_Customers
FROM storesales
WHERE Discount > 0

--20.Which shipping mode has the highest late delivery rate (Order_Date vs Ship_Date
SELECT TOP 1
    Ship_Mode, 
    AVG(Shipping_Days) AS Delivery_Time 
FROM storesales
GROUP BY Ship_Mode 
ORDER BY Delivery_Time DESC

---------------------------
--Customer Segment Analysis
---------------------------
--21.	Which customer segment (Consumer, Corporate, Home Office) is most profitable?
SELECT 
    Segment,
    SUM(Quantity) AS Total_Orders,
    SUM(Sales) AS Total_Revenue,
    SUM(Profit) AS Total_Profit
FROM storesales 
GROUP BY Segment 
ORDER BY Total_Profit DESC

--22.	What is the lifetime value (LTV) of a customer segment?
SELECT 
    Segment,
    SUM(Profit) AS Lifetime_Value
FROM storesales 
GROUP BY Segment 
ORDER BY Lifetime_Value DESC

--23.	Which segment is growing fastest year-over-year?
SELECT 
    segment,
    Order_Year, 
    SUM(Sales) AS Yearly_Sales,
    LAG(SUM(Sales)) OVER(PARTITION BY segment ORDER BY Order_Year) AS Previous_Year_Sales,
    ((SUM(Sales) - LAG(SUM(Sales)) OVER(PARTITION BY segment ORDER BY Order_Year))
    / LAG(SUM(Sales)) OVER(PARTITION BY segment ORDER BY Order_Year))*100 as YoY_growth
FROM storesales
GROUP BY Segment,Order_Year
ORDER BY segment, Order_Year

--24.	Which customer is the most frequent buyer?
SELECT TOP 1
    Customer_ID,
    Customer_Name,
    COUNT(DISTINCT Order_ID)  AS Total_Orders
FROM storesales 
GROUP BY Customer_ID,Customer_Name
ORDER BY Total_Orders DESC

--25.	How many new vs. repeat customers do we have?
WITH FirstPurchase AS 
    (
        SELECT 
            Customer_ID,
            MIN(Order_Year) AS First_Year 
        FROM storesales
        GROUP BY Customer_ID
    )
SELECT 
    --s.Order_Year,
    s.Region,
    SUM(CASE WHEN f.First_Year = s.Order_Year THEN 1 ELSE 0 END) AS New_Customer,
    SUM(CASE WHEN s.Order_Year > f.First_Year THEN 1 ELSE 0 END) AS Old_Customer

FROM storesales AS s
JOIN FirstPurchase AS f
ON s.Customer_ID = f.Customer_ID
--GROUP BY s.Order_Year
GROUP BY s.Region
--ORDER BY Order_Year 
ORDER BY s.Region

--26.	What percentage of sales comes from repeat customers?
WITH FirstPurchase AS (
SELECT 
    Customer_ID, 
    MIN(Order_Date) AS First_Order_Date
FROM storesales
GROUP BY Customer_ID
) 
SELECT 
    SUM(CASE WHEN s.Order_Date > f.First_Order_Date THEN s.Sales ELSE 0 END ) 
    / SUM(s.sales) * 100 

FROM storesales AS s
JOIN FirstPurchase AS f
ON f.Customer_ID = s.Customer_ID 

--27.	Which regions have the most loyal(multiple orders) customers?
SELECT 
    Region,
    COUNT(DISTINCT CASE WHEN Order_Count > 1 THEN Customer_ID END) AS Loyal_Customers,
    COUNT(DISTINCT Customer_ID) AS Total_Customers,
    CAST(COUNT(DISTINCT CASE WHEN Order_Count > 1 THEN Customer_ID END) * 100.0 
         / COUNT(DISTINCT Customer_ID) AS DECIMAL(5,2)) AS Loyalty_Percent
FROM (
    SELECT 
        Customer_ID, 
        Region, 
        COUNT(DISTINCT Order_ID) AS Order_Count
    FROM storesales
    GROUP BY Customer_ID, Region
    ) t
GROUP BY Region
ORDER BY Loyalty_Percent DESC;

--28.	Who are the top customers by discount availed?
SELECT
    Customer_ID,
    Customer_Name,
    SUM(Discount) Total_Discount_Taken,
    SUM(Sales) AS Total_Sales
FROM storesales 
GROUP BY Customer_ID,Customer_Name 
ORDER BY Total_Discount_Taken DESC

--29.	Are certain segments more price-sensitive (buy only with discounts)?
SELECT 
    Segment,
    COUNT(DISTINCT Customer_ID) AS Total_Customers,
    COUNT(DISTINCT CASE WHEN Avg_Discount > 0 THEN Customer_ID END) AS Discount_Customers,
    CAST(COUNT(DISTINCT CASE WHEN Avg_Discount > 0 THEN Customer_ID END) * 100.0 
         / COUNT(DISTINCT Customer_ID) AS DECIMAL(5,2)) AS Percent_Discount_Customers
FROM (
    SELECT Customer_ID, Segment, AVG(Discount) AS Avg_Discount
    FROM storesales
    GROUP BY Customer_ID, Segment
) t
GROUP BY Segment
ORDER BY Percent_Discount_Customers DESC;

--30.	Do different customer segments prefer different shipping modes?
SELECT 
    Segment,
    Ship_Mode,
    COUNT(DISTINCT Order_ID) AS Total_Orders,
    CAST(COUNT(DISTINCT Order_ID) * 100.0 
        / SUM(COUNT(DISTINCT Order_ID)) OVER (PARTITION BY Segment) AS DECIMAL(5,2)) AS Preference_Percent
FROM storesales
GROUP BY Segment,Ship_Mode
ORDER BY Segment,Preference_Percent DESC

--------------------------------
--4. Product & Category Insights
--------------------------------
--31.	Which category (Furniture, Office Supplies, Technology) generates the most sales?
SELECT
    Category, 
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit
FROM storesales 
GROUP BY Category 
ORDER BY Total_Sales DESC

--32.	Which sub-category has the highest profit margin?
SELECT
    Sub_Category, 
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    SUM(Profit)*100 / NULLIF(SUM(Sales),0) AS Profit_Margin_percent
FROM storesales 
GROUP BY Sub_Category 
ORDER BY Profit_Margin_percent DESC

--33.	Which products sell the most by quantity?
SELECT 
    Product_ID,
    Product_Name,
    SUM(Quantity) AS Total_Unit_Sold
FROM storesales 
GROUP BY Product_ID, Product_Name 
ORDER BY Total_Unit_Sold DESC 

--34.	Which products are profitable despite low sales?
SELECT 
    Product_ID,
    Product_Name, 
    SUM(Profit) AS Total_Profit,
    SUM(Sales) AS Total_Sales 
FROM storesales 
GROUP BY Product_ID, Product_Name
HAVING  SUM(Profit) > 0 AND 
        SUM(Sales) < (SELECT AVG(Sales) FROM storesales)
ORDER BY Total_Profit DESC

--35.	Which products have negative profit margins?
SELECT 
    Product_ID, 
    Product_Name,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    SUM(Profit) * 100 / COALESCE (SUM(Sales),0) AS Profit_Margin
FROM storesales
GROUP BY Product_ID, Product_Name 
HAVING  SUM(Profit) * 100 / SUM(Sales) < 0 
ORDER BY Profit_Margin ASC

--36.	Which products are frequently bundled together (cross-sell opportunity)?
SELECT 
    a.Product_ID AS Product_A,
    a.Product_Name AS Product_A_Name,
    b.Product_ID AS Product_B,
    b.Product_Name AS Product_B_Name,
    COUNT(*) AS Times_Bought_Together
FROM storesales a
JOIN storesales b 
    ON a.Order_ID = b.Order_ID 
   AND a.Product_ID < b.Product_ID   -- avoid duplicates
GROUP BY a.Product_ID, a.Product_Name, b.Product_ID, b.Product_Name
ORDER BY Times_Bought_Together DESC;

--37.	What is the average discount per category?
SELECT 
    Category, 
    AVG(Discount) AS Average_Discount
FROM storesales 
GROUP BY Category 
ORDER BY Average_Discount DESC

--38.	Are there products that need clearance sales (low sales, low profit)?
SELECT 
    Product_ID, 
    Product_Name,
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit
FROM storesales
GROUP BY Product_ID, Product_Name 
HAVING  SUM(Profit) < (SELECT AVG(Profit) FROM storesales) 
        AND SUM(Sales) < (SELECT AVG(Sales) FROM storesales) 
ORDER BY Total_Sales ASC, Total_Profit ASC;

--39.	Which product is the best-seller in each region?
WITH Regional_Sales AS (
    SELECT 
        Region, 
        Product_ID, 
        Product_Name, 
        SUM(Sales) AS Total_Sales,
        RANK() OVER(PARTITION BY Region ORDER BY SUM(Sales) DESC) AS RanK_In_Region
    FROM storesales 
    GROUP BY Region,Product_ID, Product_Name 
) 
SELECT 
    Region,
    Product_ID, 
    Product_Name,
    RanK_In_Region
FROM Regional_Sales 
WHERE RanK_In_Region = 1

--40.	Are we too dependent on a few top-selling products?
SELECT  TOP 5
    Product_ID,
    SUM(Sales) AS Total_Sales,
    SUM(Sales)*100 / (SELECT SUM(Sales) FROM storesales) AS Weight 
FROM storesales 
GROUP BY Product_ID 
ORDER BY Total_Sales DESC, Weight DESC ; 


-----------------------------------
--5. Growth, Forecasting & Strategy
-----------------------------------
--41.	What is our year-over-year revenue growth?
SELECT 
    Order_Year, 
    SUM(Sales) AS Current_Year_Revenue,
    LAG(SUM(Sales)) OVER(ORDER BY Order_Year) AS Previous_Year_Revenue,
    (SUM(Sales)-LAG(SUM(Sales)) OVER(ORDER BY Order_Year)) * 100
    / LAG(SUM(Sales)) OVER(ORDER BY Order_Year) AS YOY_Growth
FROM storesales
GROUP BY Order_Year;

--42.	What is the compound monthly growth rate (CMGR) of sales?
WITH Months AS (
    SELECT 
        MIN(Order_Date) AS MinDate,
        MAX(Order_Date) AS MaxDate
    FROM storesales
),
Totals AS (
    SELECT Order_Year AS Yr, Order_Month AS Mo, 
           SUM(Sales) AS Sales
    FROM storesales
    GROUP BY Order_Year, Order_Month
)
SELECT
    -- overall start and end monthly sales
    (SELECT Sales FROM Totals t WHERE (t.Yr = YEAR(m.MinDate) AND t.Mo = MONTH(m.MinDate))) AS Start_Month_Sales,
    (SELECT Sales FROM Totals t WHERE (t.Yr = YEAR(m.MaxDate) AND t.Mo = MONTH(m.MaxDate))) AS End_Month_Sales,
    DATEDIFF(MONTH, m.MinDate, m.MaxDate) AS Months,
    POWER(
        NULLIF((SELECT Sales FROM Totals t WHERE (t.Yr = YEAR(m.MaxDate) AND t.Mo = MONTH(m.MaxDate))),0)
        * 1.0
        / NULLIF((SELECT Sales FROM Totals t WHERE (t.Yr = YEAR(m.MinDate) AND t.Mo = MONTH(m.MinDate))),0)
    , 1.0 / NULLIF(DATEDIFF(MONTH, m.MinDate, m.MaxDate), 0)
    ) - 1.0 AS CMGR
FROM Months m;

--43.	What is the profit margin trend over time?
SELECT 
    Order_Year, 
    Order_Month, 
    SUM(Sales) AS Total_Sales,
    SUM(Profit) AS Total_Profit,
    SUM(Profit) * 100 / SUM(Sales) AS Profit_Margin_Percent
FROM storesales
GROUP BY Order_year, Order_Month
ORDER BY Order_Year, Order_Month 

--44.	Which categories are growing fastest?
SELECT 
    Category,
    Order_Year,
    SUM(Sales) AS Total_Sales,
    LAG(SUM(Sales)) OVER(PARTITION BY Category ORDER BY Order_Year) AS Previous_Year_Sales,
    (SUM(Sales)-LAG(SUM(Sales)) OVER(PARTITION BY Category ORDER BY Order_Year))*100
    / LAG(SUM(Sales)) OVER(PARTITION BY Category ORDER BY Order_Year) AS YOY_Growth_Percent 
FROM storesales
GROUP BY Category,Order_Year 
ORDER BY YOY_Growth_Percent DESC

--45.	Which regions are declining in sales?

WITH YearlyRegion AS (
    SELECT 
        Region, 
        Order_Year AS Yr, 
        SUM(Sales) AS Sales
    FROM storesales
    GROUP BY Region, Order_Year
),
LatestTwo AS (
    SELECT 
        Region,
        MAX(Yr) AS Yr_Max
    FROM YearlyRegion
    GROUP BY Region
)
SELECT
    yr.Region,
    yr.Yr,
    yr.Sales AS Latest_Year_Sales,
    prev.Sales AS Prev_Year_Sales,
    (yr.Sales - prev.Sales) * 100.0 / NULLIF(prev.Sales,0) AS YoY_Growth_Percent
FROM YearlyRegion yr
JOIN LatestTwo lt 
ON yr.Region = lt.Region AND yr.Yr = lt.Yr_Max
LEFT JOIN YearlyRegion prev 
ON prev.Region = yr.Region AND prev.Yr = yr.Yr - 1
WHERE (prev.Sales IS NOT NULL) AND (yr.Sales < prev.Sales)
ORDER BY YoY_Growth_Percent ASC;


--46.	What is the forecasted sales and profit for the next quarter/year?

DECLARE @months INT = 12;          -- lookback months to compute average monthly growth
DECLARE @months_forward INT = 3;   -- months to forecast (3 for next quarter), set 12 for next year

;WITH Monthly AS (
    SELECT
        DATEFROMPARTS(YEAR(Order_Date), MONTH(Order_Date), 1) AS MonthStart,
        SUM(Sales) AS Sales,
        SUM(Profit) AS Profit
    FROM storesales
    GROUP BY DATEFROMPARTS(YEAR(Order_Date), MONTH(Order_Date), 1)
),
Recent AS (
    SELECT TOP (@months) *
    FROM Monthly
    ORDER BY MonthStart DESC
),
Growth AS (
    SELECT
        MonthStart,
        Sales,
        LAG(Sales) OVER (ORDER BY MonthStart) AS Prev_Sales,
        CASE WHEN LAG(Sales) OVER (ORDER BY MonthStart) IS NULL THEN NULL
             ELSE (Sales * 1.0 / LAG(Sales) OVER (ORDER BY MonthStart) - 1.0) END AS MoM_Growth
    FROM Monthly
    WHERE MonthStart >= (SELECT MIN(MonthStart) FROM (SELECT TOP (@months) MonthStart FROM Monthly ORDER BY MonthStart DESC) x)
)
SELECT
    (SELECT AVG(MoM_Growth) FROM Growth WHERE MoM_Growth IS NOT NULL) AS Avg_MoM_Growth
INTO #g;

DECLARE @avg_growth FLOAT = (SELECT Avg_MoM_Growth FROM #g);

-- current totals (last month)
DECLARE @lastSales FLOAT = (SELECT TOP 1 Sales FROM Monthly ORDER BY MonthStart DESC);
DECLARE @lastProfit FLOAT = (SELECT TOP 1 Profit FROM Monthly ORDER BY MonthStart DESC);

-- Generate forecast table
;WITH Numbers AS (
    SELECT 1 AS n
    UNION ALL
    SELECT n + 1 FROM Numbers WHERE n + 1 <= @months_forward
),
Forecast AS (
    SELECT 
        DATEADD(MONTH, n, (SELECT TOP 1 MonthStart FROM Monthly ORDER BY MonthStart DESC)) AS Forecast_Month,
        POWER(1.0 + ISNULL(@avg_growth,0), n) * @lastSales AS Forecast_Sales,
        POWER(1.0 + ISNULL(@avg_growth,0), n) * @lastProfit AS Forecast_Profit
    FROM Numbers
)
SELECT Forecast_Month, Forecast_Sales, Forecast_Profit
FROM Forecast
ORDER BY Forecast_Month
OPTION (MAXRECURSION 1000);

DROP TABLE #g;


--47.	What happens if we reduce discount levels — does profit increase?

DECLARE @reduce_pct FLOAT = 0.5; -- reduce current discount by 50% (0.5). Use 1.0 to remove discount entirely.

;WITH Prod AS (
    SELECT
        SUM(Sales) AS Total_Sales,
        SUM(Profit) AS Total_Profit,
        SUM(Sales * Discount) AS Total_Discount_Amount -- dollars discounted
    FROM storesales
),
Sim AS (
    SELECT
        Total_Sales,
        Total_Profit,
        Total_Discount_Amount,
        Total_Discount_Amount * (1 - @reduce_pct) AS New_Discount_Amount,
        -- naive new profit assumes discount dollars go to profit
        Total_Profit + (Total_Discount_Amount - Total_Discount_Amount * (1 - @reduce_pct)) AS Simulated_Profit
    FROM Prod
)
SELECT
    Total_Sales,
    Total_Profit,
    Total_Discount_Amount,
    New_Discount_Amount,
    Simulated_Profit,
    Simulated_Profit - Total_Profit AS Profit_Improvement
FROM Sim;


--48.	Are there opportunities to expand into underserved regions?
;WITH RegionStats AS (
    SELECT
        Region,
        SUM(Sales) AS Region_Sales,
        COUNT(DISTINCT Customer_ID) AS Distinct_Customers,
        SUM(Sales) * 1.0 / NULLIF(COUNT(DISTINCT Order_ID),0) AS Avg_Order_Value
    FROM storesales
    GROUP BY Region
),
Overall AS (
    SELECT AVG(Avg_Order_Value) AS Overall_AOV
    FROM (
        SELECT SUM(Sales) * 1.0 / NULLIF(COUNT(DISTINCT Order_ID),0) AS Avg_Order_Value
        FROM storesales
        GROUP BY Region
    ) t
),
MedianSales AS (
    SELECT PERCENTILE_CONT(0.5) WITHIN GROUP (ORDER BY Region_Sales) OVER () AS Median_Region_Sales
    FROM RegionStats
)
SELECT r.Region, r.Region_Sales, r.Distinct_Customers, r.Avg_Order_Value
FROM RegionStats r
CROSS JOIN Overall o
CROSS JOIN MedianSales m
WHERE r.Region_Sales < m.Median_Region_Sales       -- below median sales (underserved)
  AND r.Avg_Order_Value >= o.Overall_AOV          -- good avg order value
ORDER BY r.Region_Sales ASC;

--49.	Which segment/region should we target more in marketing campaigns?
WITH SegReg AS (
    SELECT
        Segment, Region,
        SUM(Sales) AS Total_Sales,
        SUM(Profit) AS Total_Profit,
        YEAR(Order_Date) AS Yr
    FROM storesales
    GROUP BY Segment, Region, YEAR(Order_Date)
),
LatestTwo AS (
    SELECT Segment, Region, 
           MAX(Yr) AS Yr_Max
    FROM SegReg
    GROUP BY Segment, Region
)
SELECT
    cur.Segment,
    cur.Region,
    cur.Total_Sales AS Latest_Year_Sales,
    prev.Total_Sales AS Prev_Year_Sales,
    CASE WHEN prev.Total_Sales IS NULL THEN NULL
         ELSE (cur.Total_Sales - prev.Total_Sales) * 100.0 / NULLIF(prev.Total_Sales,0) END AS YoY_Growth_Percent,
    cur.Total_Profit
FROM SegReg cur
JOIN LatestTwo lt ON cur.Segment = lt.Segment AND cur.Region = lt.Region AND cur.Yr = lt.Yr_Max
LEFT JOIN SegReg prev ON cur.Segment = prev.Segment AND cur.Region = prev.Region AND prev.Yr = cur.Yr - 1
ORDER BY (CASE WHEN CASE WHEN prev.Total_Sales IS NULL THEN NULL
         ELSE (cur.Total_Sales - prev.Total_Sales) * 100.0 / NULLIF(prev.Total_Sales,0) END IS NULL THEN 0 ELSE CASE WHEN prev.Total_Sales IS NULL THEN NULL
         ELSE (cur.Total_Sales - prev.Total_Sales) * 100.0 / NULLIF(prev.Total_Sales,0) END END) DESC, Total_Profit DESC;



--50.	If we cut our bottom 10% unprofitable products, how much profit improves?
WITH ProductProfit AS (
    SELECT
        Product_ID,
        Product_Name,
        SUM(Sales) AS Product_Sales,
        SUM(Profit) AS Product_Profit
    FROM storesales
    GROUP BY Product_ID, Product_Name
),
Threshold AS (
    SELECT TOP 1 Product_Profit
    FROM (
        SELECT Product_Profit, 
               PERCENT_RANK() OVER (ORDER BY Product_Profit) AS pr
        FROM ProductProfit
    ) t
    WHERE pr >= 0.10
    ORDER BY pr ASC
),
Bottom AS (
    SELECT pp.*
    FROM ProductProfit pp
    WHERE pp.Product_Profit <= (SELECT ISNULL(MIN(Product_Profit), 0) FROM Threshold)
),
Totals AS (
    SELECT SUM(Product_Profit) AS Overall_Profit FROM ProductProfit
)
SELECT
    (SELECT COUNT(*) FROM ProductProfit) AS Total_Products,
    (SELECT COUNT(*) FROM Bottom) AS Bottom_Product_Count,
    (SELECT SUM(Product_Profit) FROM Bottom) AS Bottom_Total_Profit,
    (SELECT Overall_Profit FROM Totals) AS Current_Overall_Profit,
    (SELECT Overall_Profit FROM Totals) - (SELECT SUM(Product_Profit) FROM Bottom) AS New_Overall_Profit,
    (( (SELECT Overall_Profit FROM Totals) - ((SELECT Overall_Profit FROM Totals) - (SELECT SUM(Product_Profit) FROM Bottom)) ) * 100.0 
       / NULLIF( (SELECT Overall_Profit FROM Totals), 0)) AS Percent_Profit_Change
FROM Totals;

------------------------------------------------------------------------------------------