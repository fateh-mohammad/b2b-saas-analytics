USE SaaS_Analytics;
GO

SELECT 'plans' AS Table_Name,
       COUNT(*) - COUNT(DISTINCT plan_id) AS Duplicate_IDs
FROM stg.plans

UNION ALL

SELECT 'organizations',
       COUNT(*) - COUNT(DISTINCT organization_id)
FROM stg.organizations

UNION ALL

SELECT 'users',
       COUNT(*) - COUNT(DISTINCT user_id)
FROM stg.users

UNION ALL

SELECT 'subscriptions',
       COUNT(*) - COUNT(DISTINCT subscription_id)
FROM stg.subscriptions

UNION ALL

SELECT 'invoices',
       COUNT(*) - COUNT(DISTINCT invoice_id)
FROM stg.invoices

UNION ALL

SELECT 'usage_events',
       COUNT(*) - COUNT(DISTINCT event_id)
FROM stg.usage_events;
GO

-------------------------------------------------------
USE SaaS_Analytics;
GO

-- NULL VALUE AUDIT

SELECT 'plans' AS Table_Name,
       'plan_name' AS Column_Name,
       COUNT(*) AS Missing_Values
FROM stg.plans
WHERE plan_name IS NULL

UNION ALL
SELECT 'plans', 'tier', COUNT(*)
FROM stg.plans
WHERE tier IS NULL

UNION ALL
SELECT 'organizations', 'acquisition_channel', COUNT(*)
FROM stg.organizations
WHERE acquisition_channel IS NULL

UNION ALL
SELECT 'users', 'deactivated_on', COUNT(*)
FROM stg.users
WHERE deactivated_on IS NULL

UNION ALL
SELECT 'subscriptions', 'ended_on', COUNT(*)
FROM stg.subscriptions
WHERE ended_on IS NULL

UNION ALL
SELECT 'subscriptions', 'cancel_reason', COUNT(*)
FROM stg.subscriptions
WHERE cancel_reason IS NULL

UNION ALL
SELECT 'invoices', 'paid_on', COUNT(*)
FROM stg.invoices
WHERE paid_on IS NULL

UNION ALL
SELECT 'usage_events', 'user_id', COUNT(*)
FROM stg.usage_events
WHERE user_id IS NULL;
GO
---------------------------------------------------------

-- INVOICE PAYMENT STATUS AUDIT

SELECT
    status,
    COUNT(*) AS Total_Invoices,
    SUM(CASE
        WHEN paid_on IS NULL THEN 1
        ELSE 0
    END) AS Missing_Payment_Date,
    SUM(CASE
        WHEN paid_on IS NOT NULL THEN 1
        ELSE 0
    END) AS Recorded_Payment_Date
FROM stg.invoices
GROUP BY status
ORDER BY Total_Invoices DESC;
GO

--------------------------------------------------

-- SUBSCRIPTION STATUS AUDIT

SELECT
    COUNT(*) AS Total_Subscriptions,

    SUM(CASE
        WHEN ended_on IS NULL THEN 1
        ELSE 0
    END) AS No_End_Date,

    SUM(CASE
        WHEN cancel_reason IS NULL THEN 1
        ELSE 0
    END) AS No_Cancel_Reason,

    SUM(CASE
        WHEN ended_on IS NOT NULL
         AND cancel_reason IS NOT NULL THEN 1
        ELSE 0
    END) AS Ended_With_Cancel_Reason,

    SUM(CASE
        WHEN ended_on IS NULL
         AND cancel_reason IS NOT NULL THEN 1
        ELSE 0
    END) AS No_End_Date_With_Cancel_Reason

FROM stg.subscriptions;
GO

-----------------------------------------------

-- FOREIGN KEY INTEGRITY AUDIT

SELECT
    'users -> organizations' AS Relationship,
    COUNT(*) AS Orphan_Records
FROM stg.users u
LEFT JOIN stg.organizations o
    ON u.organization_id = o.organization_id
WHERE o.organization_id IS NULL

UNION ALL

SELECT
    'subscriptions -> organizations',
    COUNT(*)
FROM stg.subscriptions s
LEFT JOIN stg.organizations o
    ON s.organization_id = o.organization_id
WHERE o.organization_id IS NULL

UNION ALL

SELECT
    'subscriptions -> plans',
    COUNT(*)
FROM stg.subscriptions s
LEFT JOIN stg.plans p
    ON s.plan_id = p.plan_id
WHERE p.plan_id IS NULL

UNION ALL

SELECT
    'invoices -> subscriptions',
    COUNT(*)
FROM stg.invoices i
LEFT JOIN stg.subscriptions s
    ON i.subscription_id = s.subscription_id
WHERE s.subscription_id IS NULL

UNION ALL

SELECT
    'usage_events -> organizations',
    COUNT(*)
FROM stg.usage_events e
LEFT JOIN stg.organizations o
    ON e.organization_id = o.organization_id
WHERE o.organization_id IS NULL

UNION ALL

SELECT
    'usage_events -> users',
    COUNT(*)
FROM stg.usage_events e
LEFT JOIN stg.users u
    ON e.user_id = u.user_id
WHERE e.user_id IS NOT NULL
  AND u.user_id IS NULL;
GO

----------------------------------------------------------------

-- DATE ANOMALY AUDIT

SELECT
    'users: deactivated before joined' AS Check_Name,
    COUNT(*) AS Anomaly_Count
FROM stg.users
WHERE deactivated_on < joined_on

UNION ALL

SELECT
    'subscriptions: ended before started',
    COUNT(*)
FROM stg.subscriptions
WHERE ended_on < started_on

UNION ALL

SELECT
    'invoices: period end before period start',
    COUNT(*)
FROM stg.invoices
WHERE period_end < period_start

UNION ALL

SELECT
    'invoices: issued before period start',
    COUNT(*)
FROM stg.invoices
WHERE issued_on < period_start

UNION ALL

SELECT
    'invoices: paid before issued',
    COUNT(*)
FROM stg.invoices
WHERE paid_on < issued_on

UNION ALL

SELECT
    'usage events: negative quantity',
    COUNT(*)
FROM stg.usage_events
WHERE quantity < 0;
GO

-------------------------------------------------

-- USERS WITH INVALID DEACTIVATION DATES

SELECT
    user_id,
    organization_id,
    role,
    joined_on,
    deactivated_on
FROM stg.users
WHERE deactivated_on < joined_on;
GO

-- SUBSCRIPTIONS WITH INVALID DATE SEQUENCES

SELECT
    subscription_id,
    organization_id,
    plan_id,
    started_on,
    ended_on,
    seats,
    cancel_reason
FROM stg.subscriptions
WHERE ended_on < started_on
ORDER BY started_on;
GO

---------------------------------------------

-- INVESTIGATE SUBSCRIPTION DATE PATTERN

SELECT
    ended_on,
    COUNT(*) AS Total_Subscriptions,
    MIN(started_on) AS Earliest_Start,
    MAX(started_on) AS Latest_Start
FROM stg.subscriptions
WHERE ended_on IS NOT NULL
GROUP BY ended_on
HAVING COUNT(*) > 1
ORDER BY Total_Subscriptions DESC;
GO

-- INVESTIGATE USER DATE PATTERN

SELECT
    joined_on,
    deactivated_on,
    COUNT(*) AS Total_Users
FROM stg.users
WHERE deactivated_on IS NOT NULL
GROUP BY joined_on, deactivated_on
ORDER BY Total_Users DESC;
GO

-- CHECK OVERALL DATE COVERAGE

SELECT
    'Users Joined' AS Date_Category,
    MIN(joined_on) AS Earliest_Date,
    MAX(joined_on) AS Latest_Date
FROM stg.users

UNION ALL

SELECT
    'Subscriptions Started',
    MIN(started_on),
    MAX(started_on)
FROM stg.subscriptions

UNION ALL

SELECT
    'Subscriptions Ended',
    MIN(ended_on),
    MAX(ended_on)
FROM stg.subscriptions;
GO

---------------------------------------------

SELECT
    ended_on,
    COUNT(*) AS Total_Subscriptions,
    MIN(started_on) AS Earliest_Start,
    MAX(started_on) AS Latest_Start
FROM stg.subscriptions
WHERE ended_on IS NOT NULL
GROUP BY ended_on
HAVING COUNT(*) > 1
ORDER BY Total_Subscriptions DESC;

SELECT 'Users Joined' AS Date_Category,
       MIN(joined_on) AS Earliest_Date,
       MAX(joined_on) AS Latest_Date
FROM stg.users

UNION ALL

SELECT 'Subscriptions Started',
       MIN(started_on),
       MAX(started_on)
FROM stg.subscriptions

UNION ALL

SELECT 'Subscriptions Ended',
       MIN(ended_on),
       MAX(ended_on)
FROM stg.subscriptions;

----------------------------------------------------------

/* =====================================================
   AUDIT 7: FINANCIAL AND NUMERIC INTEGRITY
   ===================================================== */

-- 1. Invoice amounts
SELECT
    'Invoice Amount' AS Audit_Category,
    COUNT(*) AS Total_Records,
    SUM(CASE WHEN amount < 0 THEN 1 ELSE 0 END) AS Negative_Values,
    SUM(CASE WHEN amount = 0 THEN 1 ELSE 0 END) AS Zero_Values,
    SUM(CASE WHEN amount IS NULL THEN 1 ELSE 0 END) AS Null_Values
FROM stg.invoices

UNION ALL

-- 2. Subscription seats
SELECT
    'Subscription Seats',
    COUNT(*),
    SUM(CASE WHEN seats < 0 THEN 1 ELSE 0 END),
    SUM(CASE WHEN seats = 0 THEN 1 ELSE 0 END),
    SUM(CASE WHEN seats IS NULL THEN 1 ELSE 0 END)
FROM stg.subscriptions

UNION ALL

-- 3. Plan monthly prices
SELECT
    'Monthly Plan Price',
    COUNT(*),
    SUM(CASE WHEN monthly_price < 0 THEN 1 ELSE 0 END),
    SUM(CASE WHEN monthly_price = 0 THEN 1 ELSE 0 END),
    SUM(CASE WHEN monthly_price IS NULL THEN 1 ELSE 0 END)
FROM stg.plans

UNION ALL

-- 4. Plan seat prices
SELECT
    'Seat Price',
    COUNT(*),
    SUM(CASE WHEN seat_price < 0 THEN 1 ELSE 0 END),
    SUM(CASE WHEN seat_price = 0 THEN 1 ELSE 0 END),
    SUM(CASE WHEN seat_price IS NULL THEN 1 ELSE 0 END)
FROM stg.plans

UNION ALL

-- 5. Usage quantities
SELECT
    'Usage Quantity',
    COUNT(*),
    SUM(CASE WHEN quantity < 0 THEN 1 ELSE 0 END),
    SUM(CASE WHEN quantity = 0 THEN 1 ELSE 0 END),
    SUM(CASE WHEN quantity IS NULL THEN 1 ELSE 0 END)
FROM stg.usage_events;


---------------------------------------------------

/* =====================================================
   AUDIT 8: ZERO-VALUE INVOICE INVESTIGATION
   ===================================================== */

SELECT
    status,
    COUNT(*) AS Total_Invoices,
    SUM(amount) AS Total_Amount,
    MIN(amount) AS Minimum_Amount,
    MAX(amount) AS Maximum_Amount
FROM stg.invoices
WHERE amount = 0
GROUP BY status
ORDER BY Total_Invoices DESC;

SELECT
    p.plan_id,
    p.plan_name,
    p.tier,
    p.monthly_price,
    p.seat_price,
    p.billing_interval,
    p.is_active
FROM stg.plans p
WHERE p.monthly_price = 0
   OR p.seat_price = 0;

   ------------------------------------------------

/* =====================================================
   AUDIT 9: ZERO-VALUE INVOICE PLAN ANALYSIS
   ===================================================== */

SELECT
    p.plan_name,
    p.tier,
    i.status,
    COUNT(*) AS Invoice_Count,
    SUM(i.amount) AS Total_Invoice_Amount
FROM stg.invoices i
INNER JOIN stg.subscriptions s
    ON i.subscription_id = s.subscription_id
INNER JOIN stg.plans p
    ON s.plan_id = p.plan_id
WHERE i.amount = 0
GROUP BY
    p.plan_name,
    p.tier,
    i.status
ORDER BY
    p.plan_name,
    i.status;

==========================================================================================