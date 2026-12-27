/*
=========================================================
PROJECT 03: B2B SAAS ANALYTICS
SCRIPT: 05_Data_Cleaning.sql
PHASE: DATA CLEANING
=========================================================

OBJECTIVE:
Prepare clean analytical datasets from staging tables
while preserving the original source records.

CLEANING PRINCIPLES:

1. Never modify or delete staging records.
2. Flag invalid date sequences.
3. Preserve legitimate NULL values.
4. Retain zero-value invoices belonging to the Free plan.
5. Preserve all source records unless a documented
   business rule justifies exclusion.
6. Maintain traceability between staging and cleaned data.

IDENTIFIED DATA QUALITY FINDINGS:

- 2 users have deactivated_on earlier than joined_on.
- 23 subscriptions have ended_on earlier than started_on.
- 8,430 zero-value invoices belong to the Free plan.
- 528 organizations have missing acquisition channels.
- 22,437 users have NULL deactivation dates.
- 2,010 subscriptions have NULL end dates.
- 25,221 usage events have NULL user IDs.

RAW STAGING TABLES:
stg.plans
stg.organizations
stg.users
stg.subscriptions
stg.invoices
stg.usage_events

=========================================================
*/


/* =====================================================
   STEP 1: CREATE CLEAN SCHEMA
   ===================================================== */

IF SCHEMA_ID('clean') IS NULL
BEGIN
    EXEC('CREATE SCHEMA clean');
END;


/* =====================================================
   STEP 2: CREATE CLEAN USERS TABLE
   ===================================================== */

SELECT
    user_id,
    organization_id,
    email,
    role,
    joined_on,
    deactivated_on,

    CASE
        WHEN deactivated_on IS NULL
          OR deactivated_on >= joined_on
        THEN 1
        ELSE 0
    END AS Is_Date_Sequence_Valid

INTO clean.users

FROM stg.users;

----------------------------------------------

/* =====================================================
   STEP 3: CREATE CLEAN SUBSCRIPTIONS TABLE
   ===================================================== */

SELECT
    subscription_id,
    organization_id,
    plan_id,
    started_on,
    ended_on,
    seats,
    cancel_reason,

    CASE
        WHEN ended_on IS NULL
          OR ended_on >= started_on
        THEN 1
        ELSE 0
    END AS Is_Date_Sequence_Valid

INTO clean.subscriptions

FROM stg.subscriptions;
--------------------------------------------------------------------

/* =====================================================
   STEP 4: CREATE CLEAN INVOICES TABLE
   ===================================================== */

SELECT
    invoice_id,
    subscription_id,
    issued_on,
    period_start,
    period_end,
    amount,
    status,
    paid_on,

    CASE
        WHEN amount >= 0 THEN 1
        ELSE 0
    END AS Is_Amount_Valid,

    CASE
        WHEN period_end >= period_start
         AND issued_on >= period_start
        THEN 1
        ELSE 0
    END AS Is_Invoice_Date_Valid

INTO clean.invoices

FROM stg.invoices;

--------------------------------------

/* =====================================================
   STEP 5: CREATE CLEAN ORGANIZATIONS TABLE
   ===================================================== */

SELECT
    organization_id,
    org_name,
    industry,
    country,
    employee_band,
    signed_up_on,
    acquisition_channel,

    CASE
        WHEN acquisition_channel IS NOT NULL THEN 1
        ELSE 0
    END AS Is_Acquisition_Channel_Known

INTO clean.organizations

FROM stg.organizations;

--------------------------------------------

/* =====================================================
   STEP 6: CREATE CLEAN PLANS TABLE
   ===================================================== */

SELECT
    plan_id,
    plan_name,
    tier,
    monthly_price,
    seat_price,
    billing_interval,
    is_active,

    CASE
        WHEN monthly_price >= 0
         AND seat_price >= 0
        THEN 1
        ELSE 0
    END AS Is_Pricing_Valid

INTO clean.plans

FROM stg.plans;

-------------------------------------------------

/* =====================================================
   STEP 7: CREATE CLEAN USAGE EVENTS TABLE
   ===================================================== */

SELECT
    event_id,
    organization_id,
    user_id,
    occurred_at,
    event_type,
    quantity,

    CASE
        WHEN user_id IS NOT NULL THEN 1
        ELSE 0
    END AS Is_User_Associated

INTO clean.usage_events

FROM stg.usage_events;

-------------------------------------------------------

/* =====================================================
   STEP 8: CLEAN TABLE ROW COUNT VALIDATION
   ===================================================== */

SELECT 'clean.plans' AS Table_Name, COUNT(*) AS Total_Rows
FROM clean.plans

UNION ALL

SELECT 'clean.organizations', COUNT(*)
FROM clean.organizations

UNION ALL

SELECT 'clean.users', COUNT(*)
FROM clean.users

UNION ALL

SELECT 'clean.subscriptions', COUNT(*)
FROM clean.subscriptions

UNION ALL

SELECT 'clean.invoices', COUNT(*)
FROM clean.invoices

UNION ALL

SELECT 'clean.usage_events', COUNT(*)
FROM clean.usage_events;

========================================================================

