-- =========================================================================
-- PHASE 2: E-COMMERCE SQL ANALYSIS
-- Database Context: Standard SQL (PostgreSQL/SQLite compatible)
-- Assuming Data is imported to table: cleaned_superstore
-- =========================================================================

-- 1. Total Revenue, Total Profit, and Profit Margin by Year and Quarter
-- Business Logic: Executives need to see the high-level financial health of the business over time.
-- Profit margin indicates efficiency (how much of our revenue is actually profit instead of pure overhead).
SELECT 
    "Order Year",
    "Order Quarter",
    ROUND(SUM("Sales")::NUMERIC, 2) AS Total_Revenue,
    ROUND(SUM("Profit")::NUMERIC, 2) AS Total_Profit,
    ROUND((SUM("Profit") / SUM("Sales"))::NUMERIC * 100, 2) AS Profit_Margin_Pct
FROM 
    cleaned_superstore
GROUP BY 
    "Order Year", 
    "Order Quarter"
ORDER BY 
    "Order Year", 
    "Order Quarter";


-- 2a. Top 10 Best-Selling Products by Revenue
-- Business Logic: We want to identify our "Cash Cows" — products that generate the most gross cash flow.
SELECT 
    "Product Name", 
    ROUND(SUM("Sales")::NUMERIC, 2) AS Total_Revenue
FROM 
    cleaned_superstore
GROUP BY 
    "Product Name"
ORDER BY 
    Total_Revenue DESC
LIMIT 10;

-- 2b. Top 10 Best-Selling Products by Profit
-- Business Logic: Revenue is vanity, Profit is sanity. We need to identify our actual money-makers to heavily promote them.
SELECT 
    "Product Name", 
    ROUND(SUM("Profit")::NUMERIC, 2) AS Total_Profit
FROM 
    cleaned_superstore
GROUP BY 
    "Product Name"
ORDER BY 
    Total_Profit DESC
LIMIT 10;


-- 3. Top 5 Loss-Making Products
-- Business Logic: Identify products constantly draining our resources. If they are in a specific category, the whole category pricing strategy needs a review.
SELECT 
    "Product Name", 
    "Category",
    ROUND(SUM("Profit")::NUMERIC, 2) AS Total_Loss
FROM 
    cleaned_superstore
WHERE 
    "Loss Orders" = 'Yes'
GROUP BY 
    "Product Name", "Category"
ORDER BY 
    Total_Loss ASC
LIMIT 5;


-- 4. Month-over-Month (MoM) Revenue Growth Rate using Window Functions
-- Business Logic: Growth rate tells us momentum. A negative MoM growth rate is an early warning indicator for executives.
WITH Monthly_Sales AS (
    SELECT 
        "Order Year",
        "Order Month",
        SUM("Sales") AS Current_Month_Revenue
    FROM 
        cleaned_superstore
    GROUP BY 
        "Order Year", "Order Month"
)
SELECT 
    "Order Year",
    "Order Month",
    ROUND(Current_Month_Revenue::NUMERIC, 2) AS Revenue,
    ROUND(LAG(Current_Month_Revenue) OVER (ORDER BY "Order Year", "Order Month")::NUMERIC, 2) AS Previous_Month_Revenue,
    ROUND(((Current_Month_Revenue - LAG(Current_Month_Revenue) OVER (ORDER BY "Order Year", "Order Month")) / 
           NULLIF(LAG(Current_Month_Revenue) OVER (ORDER BY "Order Year", "Order Month"), 0) * 100)::NUMERIC, 2) AS MoM_Growth_Pct
FROM 
    Monthly_Sales;


-- 5. Customer Segmentation by Total Spend
-- Business Logic: We need to know who our VIPs are vs low-spenders for targeted marketing (VIP loyalty programs vs discount emails).
WITH Customer_Spend AS (
    SELECT 
        "Customer ID",
        "Customer Name",
        SUM("Sales") AS Total_Spend
    FROM 
        cleaned_superstore
    GROUP BY 
        "Customer ID", "Customer Name"
)
SELECT 
    "Customer ID",
    "Customer Name",
    ROUND(Total_Spend::NUMERIC, 2) AS Lifetime_Value,
    CASE 
        WHEN Total_Spend > 10000 THEN 'High Value'
        WHEN Total_Spend BETWEEN 5000 AND 10000 THEN 'Mid Value'
        ELSE 'Low Value'
    END AS Customer_Segment
FROM 
    Customer_Spend
ORDER BY 
    Lifetime_Value DESC;


-- 6. Average Delivery Days by Ship Mode and Region
-- Business Logic: Operational efficiency. If "First Class" is taking 5 days in a specific region, we are failing SLAs and losing customer trust.
SELECT 
    "Region",
    "Ship Mode",
    ROUND(AVG("Delivery Days")::NUMERIC, 1) AS Avg_Delivery_Days,
    COUNT("Order ID") AS Total_Shipments
FROM 
    cleaned_superstore
GROUP BY 
    "Region", "Ship Mode"
ORDER BY 
    "Region", Avg_Delivery_Days DESC;


-- 7. Which Sub-Category has the highest discount rate and how does it effect profit?
-- Business Logic: Aggressive discounting severely hurts margins. Are we discounting too heavily to push inventory, leading to massive negative profits?
SELECT 
    "Sub-Category",
    ROUND(AVG("Discount")::NUMERIC, 2) AS Avg_Discount_Rate,
    ROUND(SUM("Sales")::NUMERIC, 2) AS Total_Revenue,
    ROUND(SUM("Profit")::NUMERIC, 2) AS Total_Profit
FROM 
    cleaned_superstore
GROUP BY 
    "Sub-Category"
ORDER BY 
    Avg_Discount_Rate DESC;


-- 8. Cohort Analysis: Repeat Customers vs One-Time Buyers
-- Business Logic: Assessing customer retention. Acquiring new customers is 5x more expensive than retaining old ones. We need to track our baseline retention ratio.
WITH Customer_Orders AS (
    SELECT 
        "Customer ID",
        COUNT(DISTINCT "Order ID") AS Order_Count,
        SUM("Sales") AS Total_Spend
    FROM 
        cleaned_superstore
    GROUP BY 
        "Customer ID"
),
Cohort_Classification AS (
    SELECT 
        "Customer ID",
        Total_Spend,
        CASE 
            WHEN Order_Count > 1 THEN 'Repeat Buyer'
            ELSE 'One-Time Buyer'
        END AS Buyer_Type
    FROM 
        Customer_Orders
)
SELECT 
    Buyer_Type,
    COUNT("Customer ID") AS Customer_Count,
    ROUND(SUM(Total_Spend)::NUMERIC, 2) AS Total_Revenue,
    ROUND((SUM(Total_Spend) / (SELECT SUM(Total_Spend) FROM Cohort_Classification) * 100)::NUMERIC, 2) AS Revenue_Share_Pct
FROM 
    Cohort_Classification
GROUP BY 
    Buyer_Type;
