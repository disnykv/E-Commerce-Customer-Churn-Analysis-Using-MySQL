-- PART 1: DATA CLEANING
-- STEP 1: IDENTIFY MISSING VALUES
-- =====================================================

-- Select the database
USE ecomm;

-- Count total records and identify missing values
-- IS NULL checks whether a column contains missing data
-- SUM() counts the number of missing values in each column

SELECT
    COUNT(*) AS Total_Records,
    SUM(Tenure IS NULL) AS Missing_Tenure,
    SUM(WarehouseToHome IS NULL) AS Missing_WarehouseToHome,
    SUM(HourSpendOnApp IS NULL) AS Missing_HourSpendOnApp,
    SUM(OrderAmountHikeFromlastYear IS NULL) AS Missing_OrderAmountHike,
    SUM(CouponUsed IS NULL) AS Missing_CouponUsed,
    SUM(OrderCount IS NULL) AS Missing_OrderCount,
    SUM(DaySinceLastOrder IS NULL) AS Missing_DaySinceLastOrder
FROM customer_churn;



-- PART 1: DATA CLEANING
-- STEP 2A: CALCULATE MEAN VALUES
-- =====================================================

-- AVG() calculates the average and ignores NULL values.
-- ROUND() rounds the result to the nearest integer.

SELECT
    ROUND(AVG(WarehouseToHome)) AS Mean_WarehouseToHome,
    ROUND(AVG(HourSpendOnApp)) AS Mean_HourSpendOnApp,
    ROUND(AVG(OrderAmountHikeFromlastYear)) AS Mean_OrderAmountHike,
    ROUND(AVG(DaySinceLastOrder)) AS Mean_DaySinceLastOrder
FROM customer_churn;



-- PART 1: DATA CLEANING
-- STEP 2B: CALCULATE MODE VALUES
-- =====================================================

-- Find the most frequently occurring Tenure value
SELECT Tenure AS Mode_Tenure
FROM customer_churn
WHERE Tenure IS NOT NULL
GROUP BY Tenure
ORDER BY COUNT(*) DESC, Tenure ASC
LIMIT 1;

-- Find the most frequently occurring CouponUsed value
SELECT CouponUsed AS Mode_CouponUsed
FROM customer_churn
WHERE CouponUsed IS NOT NULL
GROUP BY CouponUsed
ORDER BY COUNT(*) DESC, CouponUsed ASC
LIMIT 1;

-- Find the most frequently occurring OrderCount value
SELECT OrderCount AS Mode_OrderCount
FROM customer_churn
WHERE OrderCount IS NOT NULL
GROUP BY OrderCount
ORDER BY COUNT(*) DESC, OrderCount ASC
LIMIT 1;


-- PART 1: DATA CLEANING
-- STEP 3A: HANDLE MISSING VALUES
-- =====================================================

-- Replace NULL values with the calculated mean values

UPDATE customer_churn
SET WarehouseToHome = 16
WHERE WarehouseToHome IS NULL;

UPDATE customer_churn
SET HourSpendOnApp = 3
WHERE HourSpendOnApp IS NULL;

UPDATE customer_churn
SET OrderAmountHikeFromlastYear = 16
WHERE OrderAmountHikeFromlastYear IS NULL;

UPDATE customer_churn
SET DaySinceLastOrder = 5
WHERE DaySinceLastOrder IS NULL;


-- Replace NULL values with the calculated mode values

UPDATE customer_churn
SET Tenure = 1
WHERE Tenure IS NULL;

UPDATE customer_churn
SET CouponUsed = 1
WHERE CouponUsed IS NULL;

UPDATE customer_churn
SET OrderCount = 2
WHERE OrderCount IS NULL;



-- PART 1: DATA CLEANING
-- STEP 3B: VERIFY MISSING VALUE IMPUTATION
-- =====================================================

-- Check whether any NULL values remain

SELECT
    SUM(Tenure IS NULL) AS Missing_Tenure,
    SUM(WarehouseToHome IS NULL) AS Missing_WarehouseToHome,
    SUM(HourSpendOnApp IS NULL) AS Missing_HourSpendOnApp,
    SUM(OrderAmountHikeFromlastYear IS NULL) AS Missing_OrderAmountHike,
    SUM(CouponUsed IS NULL) AS Missing_CouponUsed,
    SUM(OrderCount IS NULL) AS Missing_OrderCount,
    SUM(DaySinceLastOrder IS NULL) AS Missing_DaySinceLastOrder
FROM customer_churn;



-- PART 1: DATA CLEANING
-- STEP 4A: IDENTIFY OUTLIERS
-- =====================================================

-- Count customers whose warehouse distance exceeds 100 km

SELECT
    COUNT(*) AS Outlier_Count
FROM customer_churn
WHERE WarehouseToHome > 100;

-- Display the customer records containing these outliers

SELECT *
FROM customer_churn
WHERE WarehouseToHome > 100;


-- PART 1: DATA CLEANING
-- STEP 4B: REMOVE OUTLIERS
-- =====================================================

-- Delete customer records where warehouse distance exceeds 100 km

DELETE FROM customer_churn
WHERE WarehouseToHome > 100;

-- Verify that no outliers remain

SELECT COUNT(*) AS Remaining_Outliers
FROM customer_churn
WHERE WarehouseToHome > 100;

-- Check the updated total number of customers

SELECT COUNT(*) AS Total_Customers
FROM customer_churn;


-- PART 1: DATA CLEANING
-- STEP 5A: STANDARDIZE DEVICE AND ORDER CATEGORIES
-- =====================================================

-- Replace 'Phone' with 'Mobile Phone'
-- in the PreferredLoginDevice column

UPDATE customer_churn
SET PreferredLoginDevice = 'Mobile Phone'
WHERE PreferredLoginDevice = 'Phone';

-- Replace 'Mobile' with 'Mobile Phone'
-- in the PreferedOrderCat column

UPDATE customer_churn
SET PreferedOrderCat = 'Mobile Phone'
WHERE PreferedOrderCat = 'Mobile';

-- Verify the updated device categories

SELECT
    PreferredLoginDevice,
    COUNT(*) AS Customer_Count
FROM customer_churn
GROUP BY PreferredLoginDevice;

-- Verify the updated order categories

SELECT
    PreferedOrderCat,
    COUNT(*) AS Customer_Count
FROM customer_churn
GROUP BY PreferedOrderCat;


-- PART 1: DATA CLEANING
-- STEP 5B: STANDARDIZE PAYMENT MODES
-- =====================================================

-- Replace COD with Cash on Delivery

UPDATE customer_churn
SET PreferredPaymentMode = 'Cash on Delivery'
WHERE PreferredPaymentMode = 'COD';

-- Replace CC with Credit Card

UPDATE customer_churn
SET PreferredPaymentMode = 'Credit Card'
WHERE PreferredPaymentMode = 'CC';


-- Verify the standardized payment modes

SELECT
    PreferredPaymentMode,
    COUNT(*) AS Customer_Count
FROM customer_churn
GROUP BY PreferredPaymentMode
ORDER BY Customer_Count DESC;



-- PART 2: DATA TRANSFORMATION
-- STEP 6: RENAME COLUMNS
-- =====================================================

-- Rename PreferedOrderCat to PreferredOrderCat

ALTER TABLE customer_churn
RENAME COLUMN PreferedOrderCat TO PreferredOrderCat;

-- Rename HourSpendOnApp to HoursSpentOnApp

ALTER TABLE customer_churn
RENAME COLUMN HourSpendOnApp TO HoursSpentOnApp;



-- PART 2: DATA TRANSFORMATION
-- STEP 7: CREATE NEW COLUMNS
-- =====================================================

-- Add ComplaintReceived column to the table

ALTER TABLE customer_churn
ADD COLUMN ComplaintReceived VARCHAR(3);

-- Add ChurnStatus column to the table

ALTER TABLE customer_churn
ADD COLUMN ChurnStatus VARCHAR(7);


-- Populate ComplaintReceived based on Complain values

UPDATE customer_churn
SET ComplaintReceived =
    CASE
        WHEN Complain = 1 THEN 'Yes'
        ELSE 'No'
    END;


-- Populate ChurnStatus based on Churn values

UPDATE customer_churn
SET ChurnStatus =
    CASE
        WHEN Churn = 1 THEN 'Churned'
        ELSE 'Active'
    END;


-- Verify the newly created columns

SELECT
    ComplaintReceived,
    ChurnStatus,
    COUNT(*) AS Customer_Count
FROM customer_churn
GROUP BY ComplaintReceived, ChurnStatus
ORDER BY ChurnStatus;


-- PART 2: DATA TRANSFORMATION
-- STEP 8: DROP ORIGINAL COLUMNS
-- =====================================================

-- Remove the original Churn and Complain columns
-- Their information is now stored in the new columns

ALTER TABLE customer_churn
DROP COLUMN Churn,
DROP COLUMN Complain;



-- Display sample records to verify the transformation

SELECT *
FROM customer_churn
LIMIT 10;


-- PART 3: DATA EXPLORATION AND ANALYSIS
-- QUESTION 1: COUNT CHURNED AND ACTIVE CUSTOMERS
-- =====================================================

-- Group customers based on their churn status
-- COUNT(*) calculates the number of customers in each group

SELECT
    ChurnStatus,
    COUNT(*) AS Customer_Count
FROM customer_churn
GROUP BY ChurnStatus;



-- PART 3: DATA EXPLORATION AND ANALYSIS
-- QUESTION 2: AVERAGE TENURE AND TOTAL CASHBACK
-- OF CHURNED CUSTOMERS
-- =====================================================

-- Calculate average tenure and total cashback
-- Only consider customers whose ChurnStatus is 'Churned'

SELECT
    ROUND(AVG(Tenure), 2) AS Average_Tenure,
    SUM(CashbackAmount) AS Total_Cashback
FROM customer_churn
WHERE ChurnStatus = 'Churned';



-- QUESTION 3: PERCENTAGE OF CHURNED CUSTOMERS
-- WHO COMPLAINED

SELECT
    ROUND(
        SUM(CASE WHEN ComplaintReceived = 'Yes' THEN 1 ELSE 0 END)
        * 100.0 / COUNT(*), 2
    ) AS Complaint_Percentage
FROM customer_churn
WHERE ChurnStatus = 'Churned';



-- QUESTION 4: CITY TIER WITH MOST CHURNED
-- LAPTOP & ACCESSORY CUSTOMERS

SELECT
    CityTier,
    COUNT(*) AS Customer_Count
FROM customer_churn
WHERE ChurnStatus = 'Churned'
  AND PreferredOrderCat = 'Laptop & Accessory'
GROUP BY CityTier
ORDER BY Customer_Count DESC
LIMIT 1;



-- QUESTION 5: MOST PREFERRED PAYMENT MODE
-- AMONG ACTIVE CUSTOMERS

SELECT
    PreferredPaymentMode,
    COUNT(*) AS Customer_Count
FROM customer_churn
WHERE ChurnStatus = 'Active'
GROUP BY PreferredPaymentMode
ORDER BY Customer_Count DESC
LIMIT 1;



-- QUESTION 6: TOTAL ORDER AMOUNT HIKE
-- FOR SINGLE CUSTOMERS WHO PREFER MOBILE PHONES

SELECT
    SUM(OrderAmountHikeFromlastYear) AS Total_OrderAmount_Hike
FROM customer_churn
WHERE MaritalStatus = 'Single'
  AND PreferredOrderCat = 'Mobile Phone';


-- QUESTION 7: AVERAGE NUMBER OF REGISTERED DEVICES
-- AMONG CUSTOMERS USING UPI

SELECT
    ROUND(AVG(NumberOfDeviceRegistered), 2)
        AS Average_Registered_Devices
FROM customer_churn
WHERE PreferredPaymentMode = 'UPI';



-- QUESTION 8: CITY TIER WITH HIGHEST
-- NUMBER OF CUSTOMERS

SELECT
    CityTier,
    COUNT(*) AS Customer_Count
FROM customer_churn
GROUP BY CityTier
ORDER BY Customer_Count DESC
LIMIT 1;



-- QUESTION 9:
-- Identify the gender that utilized the highest number of coupons.
-- ============================================================

SELECT
    Gender,
    SUM(CouponUsed) AS Total_Coupons_Used
FROM customer_churn
GROUP BY Gender
ORDER BY Total_Coupons_Used DESC
LIMIT 1;


-- ============================================================
-- QUESTION 10:
-- List the number of customers and the maximum hours spent
-- on the app in each preferred order category.
-- ============================================================

SELECT
    PreferredOrderCat,
    COUNT(*) AS Customer_Count,
    MAX(HoursSpentOnApp) AS Maximum_Hours_Spent
FROM customer_churn
GROUP BY PreferredOrderCat
ORDER BY Customer_Count DESC;


-- ============================================================
-- QUESTION 11:
-- Calculate the total order count for customers who prefer
-- using credit cards and have the maximum satisfaction score.
-- ============================================================

SELECT
    SUM(OrderCount) AS Total_Order_Count
FROM customer_churn
WHERE PreferredPaymentMode = 'Credit Card'
  AND SatisfactionScore = (
      SELECT MAX(SatisfactionScore)
      FROM customer_churn
  );


-- ============================================================
-- QUESTION 12:
-- What is the average satisfaction score of customers
-- who have complained?
-- ============================================================

SELECT
    ROUND(AVG(SatisfactionScore), 2)
        AS Average_Satisfaction_Score
FROM customer_churn
WHERE ComplaintReceived = 'Yes';


-- ============================================================
-- QUESTION 13:
-- List the preferred order category among customers
-- who used more than 5 coupons.
-- ============================================================

SELECT
    PreferredOrderCat,
    COUNT(*) AS Customer_Count
FROM customer_churn
WHERE CouponUsed > 5
GROUP BY PreferredOrderCat
ORDER BY Customer_Count DESC;


-- ============================================================
-- QUESTION 14:
-- List the top 3 preferred order categories with the
-- highest average cashback amount.
-- ============================================================

SELECT
    PreferredOrderCat,
    ROUND(AVG(CashbackAmount), 2) AS Average_Cashback
FROM customer_churn
GROUP BY PreferredOrderCat
ORDER BY Average_Cashback DESC
LIMIT 3;


-- ============================================================
-- QUESTION 15:
-- Find the preferred payment modes of customers whose
-- average tenure is 10 months and have placed more than
-- 500 orders.
-- ============================================================

SELECT
    PreferredPaymentMode,
    ROUND(AVG(Tenure), 2) AS Average_Tenure,
    SUM(OrderCount) AS Total_Orders
FROM customer_churn
GROUP BY PreferredPaymentMode
HAVING AVG(Tenure) = 10
   AND SUM(OrderCount) > 500;


-- ============================================================
-- QUESTION 16:
-- Categorize customers based on warehouse-to-home distance:
-- <= 5 km  : Very Close Distance
-- <= 10 km : Close Distance
-- <= 15 km : Moderate Distance
-- > 15 km  : Far Distance
-- Display churn status breakdown for each category.
-- ============================================================

SELECT
    CASE
        WHEN WarehouseToHome <= 5
            THEN 'Very Close Distance'
        WHEN WarehouseToHome <= 10
            THEN 'Close Distance'
        WHEN WarehouseToHome <= 15
            THEN 'Moderate Distance'
        ELSE 'Far Distance'
    END AS Distance_Category,

    ChurnStatus,
    COUNT(*) AS Customer_Count

FROM customer_churn

GROUP BY
    Distance_Category,
    ChurnStatus

ORDER BY
    CASE Distance_Category
        WHEN 'Very Close Distance' THEN 1
        WHEN 'Close Distance' THEN 2
        WHEN 'Moderate Distance' THEN 3
        WHEN 'Far Distance' THEN 4
    END,
    ChurnStatus;


-- ============================================================
-- QUESTION 17:
-- List customer order details for customers who are married,
-- live in City Tier 1, and have order counts greater than
-- the average order count of all customers.
-- ============================================================

SELECT
    *
FROM customer_churn
WHERE MaritalStatus = 'Married'
  AND CityTier = 1
  AND OrderCount > (
      SELECT AVG(OrderCount)
      FROM customer_churn
  );


-- ============================================================
-- QUESTION 18(a):
-- Create customer_returns table in the ecomm database
-- and insert the given eight return records.
-- ============================================================

CREATE TABLE customer_returns (
    ReturnID INT PRIMARY KEY,
    CustomerID INT,
    ReturnDate DATE,
    RefundAmount INT
);


-- Insert return records

INSERT INTO customer_returns
    (ReturnID, CustomerID, ReturnDate, RefundAmount)
VALUES
    (1001, 50022, '2023-01-01', 2130),
    (1002, 50316, '2023-01-23', 2000),
    (1003, 51099, '2023-02-14', 2290),
    (1004, 52321, '2023-03-08', 2510),
    (1005, 52928, '2023-03-20', 3000),
    (1006, 53749, '2023-04-17', 1740),
    (1007, 54206, '2023-04-21', 3250),
    (1008, 54838, '2023-04-30', 1990);


-- Verify the inserted return records

SELECT *
FROM customer_returns;


-- ============================================================
-- QUESTION 18(b):
-- Display return details along with customer details
-- for customers who have churned and made complaints.
-- ============================================================

SELECT
    cr.ReturnID,
    cr.CustomerID,
    cr.ReturnDate,
    cr.RefundAmount,
    cc.*
FROM customer_returns AS cr

INNER JOIN customer_churn AS cc
    ON cr.CustomerID = cc.CustomerID

WHERE cc.ChurnStatus = 'Churned'
  AND cc.ComplaintReceived = 'Yes';

