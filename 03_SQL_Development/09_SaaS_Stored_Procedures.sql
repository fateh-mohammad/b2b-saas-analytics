/* =====================================================
   PROCEDURE 1: EXECUTIVE KPI SUMMARY
   Purpose: Generate overall SaaS business KPIs
   ===================================================== */

CREATE OR ALTER PROCEDURE analytics.usp_SaaS_KPI_Summary
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        COUNT(DISTINCT organization_id) AS Total_Organizations,

        COUNT(*) AS Total_Subscriptions,

        SUM(CASE
            WHEN ended_on IS NULL THEN 1
            ELSE 0
        END) AS Subscriptions_Without_End_Date,

        SUM(Paid_Invoice_Amount) AS Total_Paid_Revenue,

        SUM(Failed_Invoice_Amount) AS Failed_Invoice_Amount,

        SUM(Refunded_Invoice_Amount) AS Refunded_Amount,

        SUM(Open_Invoice_Amount) AS Open_Invoice_Amount,

        SUM(seats) AS Total_Seats,

        CAST(
            AVG(CAST(seats AS DECIMAL(18,2)))
            AS DECIMAL(18,2)
        ) AS Average_Seats_Per_Subscription

    FROM analytics.subscription_master;
END;
GO

EXEC analytics.usp_SaaS_KPI_Summary;

-----------------------------------------------------------

/* =====================================================
   PROCEDURE 2: REVENUE BY PLAN TIER
   Purpose: Analyse subscription revenue by tier
   ===================================================== */

CREATE OR ALTER PROCEDURE analytics.usp_Revenue_By_Plan_Tier
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        tier,
        COUNT(*) AS Total_Subscriptions,

        SUM(CASE
            WHEN ended_on IS NULL THEN 1
            ELSE 0
        END) AS Subscriptions_Without_End_Date,

        SUM(Paid_Invoice_Amount) AS Paid_Revenue,

        CAST(
            100.0 * SUM(Paid_Invoice_Amount) /
            NULLIF(SUM(SUM(Paid_Invoice_Amount)) OVER (), 0)
            AS DECIMAL(10,2)
        ) AS Revenue_Contribution_Percentage

    FROM analytics.subscription_master
    GROUP BY tier
    ORDER BY Paid_Revenue DESC;
END;
GO

EXEC analytics.usp_Revenue_By_Plan_Tier;

------------------------------------------------------------------------

/* =====================================================
   PROCEDURE 3: MONTHLY REVENUE TREND
   Purpose: Analyse monthly paid invoice revenue
   ===================================================== */

CREATE OR ALTER PROCEDURE analytics.usp_Monthly_Revenue_Trend
AS
BEGIN
    SET NOCOUNT ON;

    SELECT
        YEAR(issued_on) AS Revenue_Year,

        MONTH(issued_on) AS Revenue_Month,

        DATEFROMPARTS(
            YEAR(issued_on),
            MONTH(issued_on),
            1
        ) AS Revenue_Month_Date,

        COUNT(*) AS Paid_Invoice_Count,

        SUM(amount) AS Paid_Revenue

    FROM clean.invoices

    WHERE status = 'paid'

    GROUP BY
        YEAR(issued_on),
        MONTH(issued_on)

    ORDER BY
        Revenue_Year,
        Revenue_Month;
END;
GO

EXEC analytics.usp_Monthly_Revenue_Trend;