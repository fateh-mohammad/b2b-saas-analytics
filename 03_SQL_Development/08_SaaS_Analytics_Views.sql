/* =====================================================
   VIEW 1: ORGANIZATION OVERVIEW
   Grain: One row per organization
   ===================================================== */

CREATE OR ALTER VIEW analytics.vw_Organization_Overview
AS
SELECT
    organization_id,
    org_name,
    industry,
    country,
    employee_band,
    acquisition_channel,
    signed_up_on,
    Total_Users,
    Total_Subscriptions,
    Total_Invoices,
    Paid_Revenue,
    Failed_Invoice_Amount,
    Refunded_Invoice_Amount,
    Open_Invoice_Amount,
    Subscriptions_Without_End_Date,
    Total_Usage_Events,
    Total_Usage_Quantity,
    Usage_Active_Users,
    Unique_Event_Types,
    First_Usage_Date,
    Last_Usage_Date
FROM analytics.organization_360;
GO

/* =====================================================
   VIEW 2: SUBSCRIPTION REVENUE
   Grain: One row per subscription
   ===================================================== */

CREATE OR ALTER VIEW analytics.vw_Subscription_Revenue
AS
SELECT
    subscription_id,
    organization_id,
    org_name,
    industry,
    country,
    plan_name,
    tier,
    billing_interval,
    started_on,
    ended_on,
    seats,
    Total_Invoices,
    Paid_Invoice_Amount,
    Failed_Invoice_Amount,
    Refunded_Invoice_Amount,
    Open_Invoice_Amount
FROM analytics.subscription_master;
GO

/* =====================================================
   VIEW 3: ORGANIZATION PRODUCT USAGE
   Grain: One row per organization
   ===================================================== */

CREATE OR ALTER VIEW analytics.vw_Organization_Product_Usage
AS
SELECT
    op.organization_id,
    op.org_name,
    op.industry,
    op.country,
    op.employee_band,
    op.acquisition_channel,
    ou.Total_Usage_Events,
    ou.Total_Usage_Quantity,
    ou.Active_Users,
    ou.Unique_Event_Types,
    ou.First_Usage_Date,
    ou.Last_Usage_Date
FROM analytics.organization_profile op
LEFT JOIN analytics.organization_usage ou
    ON op.organization_id = ou.organization_id;
GO


/* =====================================================
   VIEW 4: SUBSCRIPTION CANCELLATION ANALYSIS
   Grain: One row per subscription
   ===================================================== */

CREATE OR ALTER VIEW analytics.vw_Subscription_Cancellations
AS
SELECT
    subscription_id,
    organization_id,
    org_name,
    industry,
    plan_name,
    tier,
    started_on,
    ended_on,
    cancel_reason,
    seats,
    Paid_Invoice_Amount,
    CASE
        WHEN ended_on IS NOT NULL THEN 'Ended'
        ELSE 'No End Date'
    END AS Subscription_Status
FROM analytics.subscription_master;
GO

/* =====================================================
   VIEW 5: MONTHLY PAID REVENUE
   Grain: One row per invoice month
   ===================================================== */

CREATE OR ALTER VIEW analytics.vw_Monthly_Revenue
AS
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
    MONTH(issued_on);
GO

------------------------------------------

/* =====================================================
   VIEW 6: MONTHLY ORGANIZATION ACQUISITION
   Grain: One row per acquisition month
   ===================================================== */

CREATE OR ALTER VIEW analytics.vw_Monthly_Acquisition
AS
SELECT
    YEAR(signed_up_on) AS Acquisition_Year,
    MONTH(signed_up_on) AS Acquisition_Month,

    DATEFROMPARTS(
        YEAR(signed_up_on),
        MONTH(signed_up_on),
        1
    ) AS Acquisition_Month_Date,

    COUNT(*) AS New_Organizations

FROM clean.organizations
WHERE signed_up_on IS NOT NULL
GROUP BY
    YEAR(signed_up_on),
    MONTH(signed_up_on);
GO

/* =====================================================
   VIEW 7: ACQUISITION CHANNEL PERFORMANCE
   Grain: One row per organization
   ===================================================== */

CREATE OR ALTER VIEW analytics.vw_Acquisition_Channel_Performance
AS
SELECT
    op.organization_id,
    op.org_name,
    COALESCE(op.acquisition_channel, 'Unknown') AS Acquisition_Channel,
    op.industry,
    op.country,
    op.signed_up_on,
    COUNT(sm.subscription_id) AS Total_Subscriptions,
    SUM(sm.Paid_Invoice_Amount) AS Paid_Revenue
FROM analytics.organization_profile op
LEFT JOIN analytics.subscription_master sm
    ON op.organization_id = sm.organization_id
GROUP BY
    op.organization_id,
    op.org_name,
    op.acquisition_channel,
    op.industry,
    op.country,
    op.signed_up_on;
GO

CREATE OR ALTER VIEW analytics.vw_Monthly_Subscriptions
AS
SELECT
    YEAR(started_on) AS Subscription_Year,
    MONTH(started_on) AS Subscription_Month,
    DATEFROMPARTS(
        YEAR(started_on),
        MONTH(started_on),
        1
    ) AS Subscription_Month_Date,
    COUNT(subscription_id) AS New_Subscriptions
FROM clean.subscriptions
GROUP BY
    YEAR(started_on),
    MONTH(started_on);
GO

CREATE OR ALTER VIEW analytics.vw_Invoice_Status_Distribution
AS
SELECT
    status AS Invoice_Status,
    COUNT(invoice_id) AS Invoice_Count,
    SUM(amount) AS Invoice_Amount
FROM clean.invoices
GROUP BY status;
GO


CREATE OR ALTER VIEW analytics.vw_Subscription_Lifecycle_Factors
AS
SELECT
    s.subscription_id AS Subscription_ID,
    s.organization_id AS Organization_ID,
    CASE
        WHEN s.ended_on IS NULL THEN 'Without End Date'
        ELSE 'Ended'
    END AS Subscription_Status,
    p.tier AS Tier,
    p.plan_name AS Plan_Name,
    p.billing_interval AS Billing_Interval,
    o.industry AS Industry,
    o.country AS Country,
    s.seats AS Seats,
    s.started_on AS Start_Date,
    s.ended_on AS End_Date,
    s.cancel_reason AS Cancel_Reason
FROM clean.subscriptions s
LEFT JOIN clean.plans p
    ON s.plan_id = p.plan_id
LEFT JOIN clean.organizations o
    ON s.organization_id = o.organization_id;
GO

CREATE OR ALTER VIEW analytics.vw_Monthly_Subscriptions_Without_End_Date
AS
SELECT
    YEAR(started_on) AS Subscription_Year,
    MONTH(started_on) AS Subscription_Month,
    DATEFROMPARTS(
        YEAR(started_on),
        MONTH(started_on),
        1
    ) AS Subscription_Month_Date,
    COUNT(subscription_id) AS Subscriptions_Without_End_Date
FROM clean.subscriptions
WHERE ended_on IS NULL
GROUP BY
    YEAR(started_on),
    MONTH(started_on);
GO

CREATE OR ALTER VIEW analytics.vw_Product_Engagement_By_Industry
AS
SELECT
    o.industry AS Industry,
    u.event_type AS Event_Type,
    COUNT_BIG(*) AS Total_Usage_Events,
    SUM(u.quantity) AS Total_Usage_Quantity,
    COUNT(DISTINCT u.organization_id) AS Organizations_Using,
    COUNT(DISTINCT u.user_id) AS Unique_Users
FROM clean.usage_events u
INNER JOIN clean.organizations o
    ON u.organization_id = o.organization_id
GROUP BY
    o.industry,
    u.event_type;
GO

CREATE OR ALTER VIEW analytics.vw_Monthly_Industry_Usage
AS
SELECT
    DATEFROMPARTS(
        YEAR(u.occurred_at),
        MONTH(u.occurred_at),
        1
    ) AS Usage_Month_Date,
    o.industry AS Industry,
    SUM(u.quantity) AS Total_Usage_Quantity,
    COUNT_BIG(*) AS Total_Usage_Events,
    COUNT(DISTINCT u.organization_id) AS Organizations_Using
FROM clean.usage_events u
INNER JOIN clean.organizations o
    ON u.organization_id = o.organization_id
GROUP BY
    DATEFROMPARTS(
        YEAR(u.occurred_at),
        MONTH(u.occurred_at),
        1
    ),
    o.industry;
GO

SELECT DISTINCT event_type
FROM clean.usage_events
ORDER BY event_type;

SELECT
    DATEFROMPARTS(YEAR(issued_on), MONTH(issued_on), 1) AS Invoice_Month,
    SUM(CASE WHEN status = 'failed' THEN amount ELSE 0 END) AS Failed_Invoice_Value,
    SUM(CASE WHEN status = 'open' THEN amount ELSE 0 END) AS Open_Invoice_Value
FROM clean.invoices
GROUP BY
    YEAR(issued_on),
    MONTH(issued_on)
ORDER BY
    Invoice_Month;

    CREATE OR ALTER VIEW analytics.vw_Monthly_Invoice_Status_Values
AS
SELECT
    DATEFROMPARTS(YEAR(issued_on), MONTH(issued_on), 1) AS Invoice_Month,
    SUM(CASE WHEN status = 'failed' THEN amount ELSE 0 END) AS Failed_Invoice_Value,
    SUM(CASE WHEN status = 'open' THEN amount ELSE 0 END) AS Open_Invoice_Value
FROM clean.invoices
GROUP BY
    YEAR(issued_on),
    MONTH(issued_on);