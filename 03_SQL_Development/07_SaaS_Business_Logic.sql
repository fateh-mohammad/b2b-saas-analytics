/* =====================================================
   PROJECT 03: B2B SAAS BUSINESS LOGIC
   STEP 1: CORE KPI CALCULATIONS
   ===================================================== */

SELECT
    COUNT(DISTINCT organization_id) AS Total_Organizations,

    COUNT(*) AS Total_Subscriptions,

    SUM(CASE
        WHEN ended_on IS NULL THEN 1
        ELSE 0
    END) AS Active_Subscriptions,

    SUM(Paid_Invoice_Amount) AS Paid_Revenue,

    SUM(Failed_Invoice_Amount) AS Failed_Invoice_Amount,

    SUM(Refunded_Invoice_Amount) AS Refunded_Amount,

    SUM(Open_Invoice_Amount) AS Open_Invoice_Amount,

    SUM(seats) AS Total_Seats,

    CAST(
        SUM(Paid_Invoice_Amount) /
        NULLIF(COUNT(DISTINCT organization_id), 0)
        AS DECIMAL(18,2)
    ) AS Revenue_Per_Organization,

    CAST(
        AVG(CAST(seats AS DECIMAL(18,2)))
        AS DECIMAL(18,2)
    ) AS Average_Seats_Per_Subscription

FROM analytics.subscription_master;

-----------------------------------------------------

/* =====================================================
   STEP 2: SUBSCRIPTION AND REVENUE BY PLAN
   ===================================================== */

SELECT
    plan_name,
    tier,

    COUNT(*) AS Total_Subscriptions,

    SUM(CASE
        WHEN ended_on IS NULL THEN 1
        ELSE 0
    END) AS Active_Subscriptions,

    SUM(Paid_Invoice_Amount) AS Paid_Revenue,

    SUM(seats) AS Total_Seats

FROM analytics.subscription_master

GROUP BY
    plan_name,
    tier

ORDER BY Paid_Revenue DESC;

---------------------------------------------

/* =====================================================
   STEP 3: REVENUE CONTRIBUTION BY TIER
   ===================================================== */

SELECT
    tier,

    COUNT(*) AS Total_Subscriptions,

    SUM(Paid_Invoice_Amount) AS Paid_Revenue,

    CAST(
        100.0 * SUM(Paid_Invoice_Amount)
        / NULLIF(
            SUM(SUM(Paid_Invoice_Amount)) OVER (),
            0
        )
        AS DECIMAL(10,2)
    ) AS Revenue_Contribution_Percentage

FROM analytics.subscription_master

GROUP BY tier

ORDER BY Paid_Revenue DESC;

----------------------------------------------------
/* =====================================================
   STEP 4: MONTHLY PAID REVENUE TREND
   ===================================================== */

SELECT
    YEAR(issued_on) AS Revenue_Year,

    MONTH(issued_on) AS Revenue_Month,

    DATEFROMPARTS(
        YEAR(issued_on),
        MONTH(issued_on),
        1
    ) AS Revenue_Period,

    COUNT(*) AS Total_Invoices,

    SUM(amount) AS Paid_Revenue

FROM clean.invoices

WHERE status = 'paid'

GROUP BY
    YEAR(issued_on),
    MONTH(issued_on)

ORDER BY Revenue_Period;

----------------------------------------------------

/* =====================================================
   STEP 5: MONTHLY ORGANIZATION ACQUISITION
   ===================================================== */

SELECT
    YEAR(signed_up_on) AS Signup_Year,

    MONTH(signed_up_on) AS Signup_Month,

    DATEFROMPARTS(
        YEAR(signed_up_on),
        MONTH(signed_up_on),
        1
    ) AS Signup_Period,

    COUNT(*) AS New_Organizations

FROM clean.organizations

GROUP BY
    YEAR(signed_up_on),
    MONTH(signed_up_on)

ORDER BY Signup_Period;

-------------------------------------------------
-/* =====================================================
   STEP 6: REVENUE BY ACQUISITION CHANNEL
   ===================================================== */

SELECT
    COALESCE(op.acquisition_channel, 'Unknown')
        AS Acquisition_Channel,

    COUNT(DISTINCT op.organization_id)
        AS Total_Organizations,

    SUM(sm.Paid_Invoice_Amount)
        AS Paid_Revenue,

    CAST(
        SUM(sm.Paid_Invoice_Amount) /
        NULLIF(COUNT(DISTINCT op.organization_id), 0)
        AS DECIMAL(18,2)
    ) AS Revenue_Per_Organization

FROM analytics.organization_profile op

LEFT JOIN analytics.subscription_master sm
    ON op.organization_id = sm.organization_id

GROUP BY op.acquisition_channel

ORDER BY Paid_Revenue DESC;

---------------------------------------------------------

/* =====================================================
   STEP 7: PRODUCT ENGAGEMENT BY INDUSTRY
   ===================================================== */

SELECT
    op.industry,

    COUNT(DISTINCT op.organization_id)
        AS Total_Organizations,

    SUM(u.Total_Usage_Events)
        AS Total_Usage_Events,

    SUM(u.Total_Usage_Quantity)
        AS Total_Usage_Quantity,

    SUM(u.Active_Users)
        AS Total_Active_Users,

    CAST(
        SUM(u.Total_Usage_Events) * 1.0 /
        NULLIF(COUNT(DISTINCT op.organization_id), 0)
        AS DECIMAL(18,2)
    ) AS Average_Events_Per_Organization

FROM analytics.organization_profile op

LEFT JOIN analytics.organization_usage u
    ON op.organization_id = u.organization_id

GROUP BY op.industry

ORDER BY Total_Usage_Events DESC;

---------------------------------------------------

/* =====================================================
   STEP 8: SUBSCRIPTION CANCELLATION ANALYSIS
   ===================================================== */

SELECT
    COALESCE(cancel_reason, 'No Cancellation Reason')
        AS Cancellation_Reason,

    COUNT(*) AS Total_Subscriptions,

    SUM(seats) AS Total_Seats,

    SUM(Paid_Invoice_Amount) AS Historical_Paid_Revenue

FROM analytics.subscription_master

GROUP BY cancel_reason

ORDER BY Total_Subscriptions DESC;
--------------------------------------------------

/* =====================================================
   STEP 9: CANCELLATION RATE BY PLAN TIER
   ===================================================== */

SELECT
    tier,

    COUNT(*) AS Total_Subscriptions,

    SUM(CASE
        WHEN ended_on IS NOT NULL THEN 1
        ELSE 0
    END) AS Ended_Subscriptions,

    SUM(CASE
        WHEN ended_on IS NULL THEN 1
        ELSE 0
    END) AS Subscriptions_Without_End_Date,

    CAST(
        100.0 * SUM(CASE
            WHEN ended_on IS NOT NULL THEN 1
            ELSE 0
        END) / COUNT(*)
        AS DECIMAL(10,2)
    ) AS Ended_Subscription_Percentage

FROM analytics.subscription_master

GROUP BY tier

ORDER BY Ended_Subscription_Percentage DESC;
----------------------------------------------------------
-
/*
=========================================================
BUSINESS LOGIC FINDINGS — PROJECT 03
=========================================================

1. Total organizations: 3,000
2. Total subscriptions: 4,200
3. Subscriptions without end dates: 2,010
4. Historical paid invoice revenue: 30,079,838

REVENUE:
- Enterprise contributes 40.60% of paid revenue.
- Business contributes 36.65%.
- Enterprise + Business contribute 77.25%.

ACQUISITION:
- Organic generates the highest total revenue.
- Partner channel has the highest revenue per organization.

PRODUCT ENGAGEMENT:
- Software has the highest total usage events.
- Media has the highest average events per organization.
- Retail has relatively low average engagement.

CANCELLATIONS:
- Price is the most common recorded cancellation reason.
- Missing features is the second most common.
- Free tier has the highest ended-subscription percentage.
- Enterprise has the lowest.

IMPORTANT DEFINITIONS:
- Ended subscription percentage is not time-adjusted churn.
- Paid invoice amount is not necessarily cash collected in
  the month of invoice issuance.
- Historical paid revenue is not future revenue lost.
- Dataset is synthetic and used for portfolio analysis.

=========================================================
*/