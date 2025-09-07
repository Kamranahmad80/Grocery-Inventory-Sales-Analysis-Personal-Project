/*
   GROCERY INVENTORY & SALES ANALYSIS PROJECT
   Author: Kamran Ahmad Khan
   Description:
     - Data profiling & exploration
     - Data quality checks
     - Data cleaning & standardization
     - Business analysis queries
     - Advanced SQL examples
     - Reusable views for reporting
*/

--1 DATA PROFILING

-- 1.1 View a sample of the raw dataset
SELECT TOP 10 *
FROM Grocery_Inventory_and_Sales_Dataset;


-- 1.2 Find the earliest and latest Date_Received in the dataset
SELECT MIN(Date_Received) AS earliest_received,
       MAX(Date_Received) AS latest_received
FROM Grocery_Inventory_and_Sales_Dataset;

-- 1.3 Count how many products exist in each category
SELECT Catagory, COUNT(*) AS product_count
FROM Grocery_Inventory_and_Sales_Dataset
GROUP BY Catagory
ORDER BY product_count DESC;

-- 1.4 Count distinct products, suppliers, and categories
SELECT COUNT(DISTINCT Product_ID) AS unique_products,
       COUNT(DISTINCT Supplier_Name) AS unique_suppliers,
       COUNT(DISTINCT Catagory) AS unique_categories
FROM Grocery_Inventory_and_Sales_Dataset;

-- 2 DATA QUALITY CHECKS

-- 2.1 Identify products with negative or zero stock or price
SELECT Product_ID, Product_Name, Stock_Quantity, Unit_Price
FROM Grocery_Inventory_and_Sales_Dataset
WHERE Stock_Quantity < 0 OR Unit_Price <= 0;

-- 2.2 Find products where Expiration_Date is before Date_Received
SELECT Product_ID, Product_Name, Date_Received, Expiration_Date
FROM Grocery_Inventory_and_Sales_Dataset
WHERE Expiration_Date < Date_Received
ORDER BY Date_Received DESC;

-- 2.3 Count and percentage of invalid expiry dates
SELECT COUNT(*) AS bad_date_count,
       COUNT(*) * 100.0 / (SELECT COUNT(*) FROM Grocery_Inventory_and_Sales_Dataset) AS pct_bad
FROM Grocery_Inventory_and_Sales_Dataset
WHERE Expiration_Date < Date_Received;

-- 2.4 Products with stock above reorder level but marked as Backordered
SELECT Product_ID, Product_Name, Stock_Quantity, Reorder_Level, Status
FROM Grocery_Inventory_and_Sales_Dataset
WHERE Stock_Quantity > Reorder_Level AND Status = 'Backordered';

-- 3 DATA CLEANING

-- 3.1 Flag invalid expiry dates for review
SELECT *,
       CASE WHEN Expiration_Date < Date_Received THEN 'INVALID_EXPIRY'
            ELSE 'OK'
       END AS expiry_status
FROM Grocery_Inventory_and_Sales_Dataset;

/* 3.2 Standardize all date formats and save into a cleaned table
Converts Date_Received and Expiration_Date to DATE type
 Handles both MM/DD/YYYY (101) and DD/MM/YYYY (103) formats
*/
SELECT Product_ID,
       Product_Name,
       Catagory,
       Supplier_ID,
       Supplier_Name,
       Stock_Quantity,
       Reorder_Level,
       Reorder_Quantity,
       Unit_Price,
       CASE 
         WHEN TRY_CONVERT(DATE, Date_Received, 101) IS NOT NULL 
              THEN TRY_CONVERT(DATE, Date_Received, 101)
         WHEN TRY_CONVERT(DATE, Date_Received, 103) IS NOT NULL 
              THEN TRY_CONVERT(DATE, Date_Received, 103)
         ELSE NULL
       END AS Date_Received,
       CASE 
         WHEN TRY_CONVERT(DATE, Expiration_Date, 101) IS NOT NULL 
              THEN TRY_CONVERT(DATE, Expiration_Date, 101)
         WHEN TRY_CONVERT(DATE, Expiration_Date, 103) IS NOT NULL 
              THEN TRY_CONVERT(DATE, Expiration_Date, 103)
         ELSE NULL
       END AS Expiration_Date,
       Warehouse_Location,
       Sales_Volume,
       Inventory_Turnover_Rate,
       Status
INTO GroceryData_Clean
FROM Grocery_Inventory_and_Sales_Dataset;

-- 4 BUSINESS ANALYSIS

-- 4.1 Top 10 products by total revenue
SELECT TOP 10 Product_Name,
       Catagory,
       Supplier_Name,
       SUM(Sales_Volume * Unit_Price) AS revenue
FROM Grocery_Inventory_and_Sales_Dataset
GROUP BY Product_Name, Catagory, Supplier_Name
ORDER BY revenue DESC;

-- 4.2 Category performance: revenue and % share of total
WITH category_rev AS (
    SELECT Catagory,
           SUM(Sales_Volume * Unit_Price) AS revenue
    FROM Grocery_Inventory_and_Sales_Dataset
    GROUP BY Catagory
),
total AS (
    SELECT SUM(revenue) AS total_rev FROM category_rev
)
SELECT c.Catagory, c.revenue,
       CAST(100.0 * c.revenue / t.total_rev AS DECIMAL(5,2)) AS pct_of_total
FROM category_rev c
CROSS JOIN total t
ORDER BY c.revenue DESC;

-- 4.3 Supplier performance: revenue and product count
SELECT Supplier_Name,
       SUM(Sales_Volume * Unit_Price) AS revenue,
       COUNT(DISTINCT Product_ID) AS product_count
FROM Grocery_Inventory_and_Sales_Dataset
GROUP BY Supplier_Name
ORDER BY revenue DESC;

-- 4.4 Low stock alerts: products at or below reorder level
SELECT Product_Name, Stock_Quantity, Reorder_Level,
       (Reorder_Level - Stock_Quantity) AS shortage
FROM Grocery_Inventory_and_Sales_Dataset
WHERE Stock_Quantity <= Reorder_Level
ORDER BY shortage DESC;

-- 4.5 Days to expiry and status classification
SELECT 
    Product_Name,
    Date_Received,
    Expiration_Date,
    DATEDIFF(DAY, GETDATE(), Expiration_Date) AS days_to_expiry,
    CASE 
        WHEN Expiration_Date IS NULL THEN 'UNKNOWN'
        WHEN Expiration_Date < GETDATE() THEN 'EXPIRED'
        WHEN DATEDIFF(DAY, GETDATE(), Expiration_Date) <= 30 THEN 'EXPIRING_SOON'
        ELSE 'FRESH'
    END AS expiry_status
FROM GroceryData_Clean
ORDER BY expiry_status, days_to_expiry;


-- 5 ADVANCE SQL ANALYSIS

-- 5.1 Top 3 products per category by revenue using window functions
WITH prod_rev AS (
    SELECT Catagory, Product_Name,
           SUM(Sales_Volume * Unit_Price) AS revenue
    FROM Grocery_Inventory_and_Sales_Dataset
    GROUP BY Catagory, Product_Name
),
ranked AS (
    SELECT Catagory, Product_Name, revenue,
           DENSE_RANK() OVER (PARTITION BY Catagory ORDER BY revenue DESC) AS rnk
    FROM prod_rev
)
SELECT Catagory, Product_Name, revenue
FROM ranked
WHERE rnk <= 3
ORDER BY Catagory, rnk;

-- 5.2 Stock status classification
SELECT Product_Name, Stock_Quantity, Reorder_Level,
       CASE 
           WHEN Stock_Quantity <= 0 THEN 'CRITICAL'
           WHEN Stock_Quantity <= Reorder_Level THEN 'LOW'
           ELSE 'OK'
       END AS stock_status
FROM Grocery_Inventory_and_Sales_Dataset
ORDER BY stock_status, Stock_Quantity;


-- 6. REUSABLE VIEWS

-- 6.1 Monthly stock value view for trend analysis
CREATE VIEW vw_monthly_stock_value AS
SELECT FORMAT(Date_Received, 'yyyy-MM') AS month_received,
       SUM(Stock_Quantity * Unit_Price) AS total_stock_value
FROM Grocery_Inventory_and_Sales_Dataset
GROUP BY FORMAT(Date_Received, 'yyyy-MM');

-- 6.2 Low stock view for quick reporting
CREATE VIEW vw_low_stock AS
SELECT Product_Name, Stock_Quantity, Reorder_Level
FROM Grocery_Inventory_and_Sales_Dataset
WHERE Stock_Quantity <= Reorder_Level;