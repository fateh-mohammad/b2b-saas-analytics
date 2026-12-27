USE SaaS_Analytics;
GO

/* =====================================================
   PROJECT 03: SAAS ANALYTICS
   PERFORMANCE OPTIMIZATION
   STEP 1: QUERY PERFORMANCE BASELINE
   ===================================================== */

SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

-- Test 1: Subscription revenue by tier
SELECT
    tier,
    COUNT(*) AS Total_Subscriptions,
    SUM(Paid_Invoice_Amount) AS Paid_Revenue
FROM analytics.subscription_master
GROUP BY tier;
GO

-- Test 2: Monthly paid revenue
SELECT
    YEAR(issued_on) AS Revenue_Year,
    MONTH(issued_on) AS Revenue_Month,
    SUM(amount) AS Paid_Revenue
FROM clean.invoices
WHERE status = 'paid'
GROUP BY YEAR(issued_on), MONTH(issued_on);
GO

-- Test 3: Organization usage by industry
SELECT
    industry,
    SUM(Total_Usage_Events) AS Total_Usage_Events,
    SUM(Total_Usage_Quantity) AS Total_Usage_Quantity
FROM analytics.vw_Organization_Product_Usage
GROUP BY industry;
GO

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO

================================================================

/*
PERFORMANCE BASELINE — 18 DECEMBER 2026

Query 1: Revenue by Tier
Logical Reads: 149
Elapsed Time: 3 ms

Query 2: Monthly Revenue
Logical Reads: 340
Elapsed Time: 19 ms

Query 3: Usage by Industry
Logical Reads: 60
Elapsed Time: 4 ms

Observation:
Monthly revenue has the highest logical reads.
All three queries executed successfully.
Physical reads were zero.

Next step:
Evaluate appropriate indexing opportunities.
*/
-----------------------------------------------------------

SELECT
    i.name AS Index_Name,
    i.type_desc AS Index_Type,
    i.is_primary_key,
    i.is_unique
FROM sys.indexes i
WHERE i.object_id = OBJECT_ID('clean.invoices');
-----------------------------------------------------------------

/* =====================================================
   OPTIMIZATION 1: MONTHLY REVENUE INDEX
   ===================================================== */

CREATE NONCLUSTERED INDEX IX_Invoices_Status_IssuedOn
ON clean.invoices (status, issued_on)
INCLUDE (amount);
GO

------------------------------------------------------------------

SET STATISTICS IO ON;
SET STATISTICS TIME ON;
GO

SELECT
    YEAR(issued_on) AS Revenue_Year,
    MONTH(issued_on) AS Revenue_Month,
    SUM(amount) AS Paid_Revenue
FROM clean.invoices
WHERE status = 'paid'
GROUP BY YEAR(issued_on), MONTH(issued_on);
GO

SET STATISTICS IO OFF;
SET STATISTICS TIME OFF;
GO

----------------------------------------------------------

/*
OPTIMIZATION 1: MONTHLY REVENUE

Index:
IX_Invoices_Status_IssuedOn

BEFORE:
Logical Reads: 340
Elapsed Time: 19 ms

AFTER:
Logical Reads: 193
Elapsed Time: 22 ms

Logical Read Reduction: 43.2%

Observation:
The index reduced logical reads significantly.
However, elapsed time increased slightly.
Further testing on larger datasets may be needed
to establish a consistent execution-time benefit.
*/