/*
=========================================================
PROJECT 03: B2B SAAS ANALYTICS
SCRIPT: 06_Data_Transformation.sql
PHASE: DATA TRANSFORMATION

OBJECTIVE:
Create a unified analytical dataset by joining
organizations, subscriptions, plans, users and invoices.

SOURCE:
clean schema

TARGET:
analytics schema
=========================================================
*/

-- STEP 1: CREATE ANALYTICS SCHEMA

IF SCHEMA_ID('analytics') IS NULL
BEGIN
    EXEC('CREATE SCHEMA analytics');
END;

---------------------------------------

/* =====================================================
   STEP 2: CREATE SUBSCRIPTION-LEVEL DATASET
   ===================================================== */

SELECT
    s.subscription_id,
    s.organization_id,
    o.org_name,
    o.industry,
    o.country,
    o.employee_band,
    o.acquisition_channel,

    s.plan_id,
    p.plan_name,
    p.tier,
    p.monthly_price,
    p.seat_price,
    p.billing_interval,

    s.started_on,
    s.ended_on,
    s.seats,
    s.cancel_reason,

    COUNT(i.invoice_id) AS Total_Invoices,

    SUM(CASE
        WHEN i.status = 'paid' THEN i.amount
        ELSE 0
    END) AS Paid_Invoice_Amount,

    SUM(CASE
        WHEN i.status = 'failed' THEN i.amount
        ELSE 0
    END) AS Failed_Invoice_Amount,

    SUM(CASE
        WHEN i.status = 'refunded' THEN i.amount
        ELSE 0
    END) AS Refunded_Invoice_Amount,

    SUM(CASE
        WHEN i.status = 'open' THEN i.amount
        ELSE 0
    END) AS Open_Invoice_Amount

INTO analytics.subscription_master

FROM clean.subscriptions s

LEFT JOIN clean.organizations o
    ON s.organization_id = o.organization_id

LEFT JOIN clean.plans p
    ON s.plan_id = p.plan_id

LEFT JOIN clean.invoices i
    ON s.subscription_id = i.subscription_id

GROUP BY
    s.subscription_id,
    s.organization_id,
    o.org_name,
    o.industry,
    o.country,
    o.employee_band,
    o.acquisition_channel,
    s.plan_id,
    p.plan_name,
    p.tier,
    p.monthly_price,
    p.seat_price,
    p.billing_interval,
    s.started_on,
    s.ended_on,
    s.seats,
    s.cancel_reason;

    ---------------------------------------------------------

    /* =====================================================
   STEP 3: CREATE ORGANIZATION USAGE SUMMARY
   ===================================================== */

SELECT
    organization_id,

    COUNT(*) AS Total_Usage_Events,

    SUM(quantity) AS Total_Usage_Quantity,

    COUNT(DISTINCT user_id) AS Active_Users,

    COUNT(DISTINCT event_type) AS Unique_Event_Types,

    MIN(occurred_at) AS First_Usage_Date,

    MAX(occurred_at) AS Last_Usage_Date

INTO analytics.organization_usage

FROM clean.usage_events

GROUP BY organization_id;

-----------------------------------------------------

/* =====================================================
   STEP 4: CREATE ORGANIZATION CUSTOMER PROFILE
   ===================================================== */

SELECT
    o.organization_id,
    o.org_name,
    o.industry,
    o.country,
    o.employee_band,
    o.acquisition_channel,
    o.signed_up_on,

    COUNT(DISTINCT u.user_id) AS Total_Users,

    COUNT(DISTINCT s.subscription_id) AS Total_Subscriptions

INTO analytics.organization_profile

FROM clean.organizations o

LEFT JOIN clean.users u
    ON o.organization_id = u.organization_id

LEFT JOIN clean.subscriptions s
    ON o.organization_id = s.organization_id

GROUP BY
    o.organization_id,
    o.org_name,
    o.industry,
    o.country,
    o.employee_band,
    o.acquisition_channel,
    o.signed_up_on;

    ----------------------------------------------

    /* =====================================================
   STEP 5: CREATE ORGANIZATION 360 VIEW
   Grain: One row per organization
   ===================================================== */

GO

CREATE OR ALTER VIEW analytics.organization_360
AS

SELECT
    op.organization_id,
    op.org_name,
    op.industry,
    op.country,
    op.employee_band,
    op.acquisition_channel,
    op.signed_up_on,

    op.Total_Users,
    op.Total_Subscriptions,

    COALESCE(s.Total_Invoices, 0) AS Total_Invoices,
    COALESCE(s.Paid_Invoice_Amount, 0) AS Paid_Revenue,
    COALESCE(s.Failed_Invoice_Amount, 0) AS Failed_Invoice_Amount,
    COALESCE(s.Refunded_Invoice_Amount, 0) AS Refunded_Invoice_Amount,
    COALESCE(s.Open_Invoice_Amount, 0) AS Open_Invoice_Amount,

    COALESCE(s.Subscriptions_Without_End_Date, 0)
        AS Subscriptions_Without_End_Date,

    COALESCE(u.Total_Usage_Events, 0) AS Total_Usage_Events,
    COALESCE(u.Total_Usage_Quantity, 0) AS Total_Usage_Quantity,
    COALESCE(u.Active_Users, 0) AS Usage_Active_Users,
    COALESCE(u.Unique_Event_Types, 0) AS Unique_Event_Types,

    u.First_Usage_Date,
    u.Last_Usage_Date

FROM analytics.organization_profile op

LEFT JOIN
(
    SELECT
        organization_id,
        SUM(Total_Invoices) AS Total_Invoices,
        SUM(Paid_Invoice_Amount) AS Paid_Invoice_Amount,
        SUM(Failed_Invoice_Amount) AS Failed_Invoice_Amount,
        SUM(Refunded_Invoice_Amount) AS Refunded_Invoice_Amount,
        SUM(Open_Invoice_Amount) AS Open_Invoice_Amount,
        SUM(CASE WHEN ended_on IS NULL THEN 1 ELSE 0 END)
            AS Subscriptions_Without_End_Date

    FROM analytics.subscription_master
    GROUP BY organization_id
) s
    ON op.organization_id = s.organization_id

LEFT JOIN analytics.organization_usage u
    ON op.organization_id = u.organization_id;