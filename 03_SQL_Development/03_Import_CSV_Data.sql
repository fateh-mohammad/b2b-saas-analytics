USE SaaS_Analytics;
GO

SELECT COUNT(*) AS Total_Rows
FROM dbo.plans_import_test;

SELECT TOP 10 *
FROM dbo.plans_import_test;
GO
-------------------------------------------
USE SaaS_Analytics;
GO

INSERT INTO stg.plans
(
    plan_id,
    plan_name,
    tier,
    monthly_price,
    seat_price,
    billing_interval,
    is_active
)
SELECT
    plan_id,
    plan_name,
    tier,
    monthly_price,
    seat_price,
    billing_interval,
    is_active
FROM dbo.plans_import_test;
GO

SELECT COUNT(*) AS Staging_Plans
FROM stg.plans;
GO

-----------------------------------------

USE SaaS_Analytics;
GO

SELECT COUNT(*) AS Imported_Organizations
FROM dbo.organizations_import_test;

SELECT TOP 10 *
FROM dbo.organizations_import_test;
GO

USE SaaS_Analytics;
GO

INSERT INTO stg.organizations
(
    organization_id,
    org_name,
    industry,
    country,
    employee_band,
    signed_up_on,
    acquisition_channel
)
SELECT
    organization_id,
    org_name,
    industry,
    country,
    employee_band,
    signed_up_on,
    acquisition_channel
FROM dbo.organizations_import_test;
GO

SELECT COUNT(*) AS Staging_Organizations
FROM stg.organizations;
GO

DROP TABLE dbo.organizations_import_test;
GO

DROP TABLE dbo.plans_import_test;
GO

-----------------------------------------
USE SaaS_Analytics;
GO

SELECT COUNT(*) AS Imported_Users
FROM dbo.users_import_test;

SELECT TOP 10 *
FROM dbo.users_import_test;
GO

USE SaaS_Analytics;
GO

INSERT INTO stg.users
(
    user_id,
    organization_id,
    email,
    role,
    joined_on,
    deactivated_on
)
SELECT
    user_id,
    organization_id,
    email,
    role,
    joined_on,
    deactivated_on
FROM dbo.users_import_test;
GO

SELECT COUNT(*) AS Staging_Users
FROM stg.users;
GO


DROP TABLE dbo.users_import_test;
GO

----------------------------------------------
USE SaaS_Analytics;
GO

SELECT COUNT(*) AS Imported_Subscriptions
FROM dbo.subscriptions_import_test;

SELECT TOP 10 *
FROM dbo.subscriptions_import_test;
GO

USE SaaS_Analytics;
GO

INSERT INTO stg.subscriptions
(
    subscription_id,
    organization_id,
    plan_id,
    started_on,
    ended_on,
    seats,
    cancel_reason
)
SELECT
    subscription_id,
    organization_id,
    plan_id,
    started_on,
    ended_on,
    seats,
    cancel_reason
FROM dbo.subscriptions_import_test;
GO

SELECT COUNT(*) AS Staging_Subscriptions
FROM stg.subscriptions;
GO

DROP TABLE dbo.subscriptions_import_test;
GO

-----------------------------------------------------------

USE SaaS_Analytics;
GO

SELECT COUNT(*) AS Imported_Invoices
FROM dbo.invoices_import_test;

SELECT TOP 10 *
FROM dbo.invoices_import_test;
GO

USE SaaS_Analytics;
GO

INSERT INTO stg.invoices
(
    invoice_id,
    subscription_id,
    issued_on,
    period_start,
    period_end,
    amount,
    status,
    paid_on
)
SELECT
    invoice_id,
    subscription_id,
    issued_on,
    period_start,
    period_end,
    amount,
    status,
    paid_on
FROM dbo.invoices_import_test;
GO

SELECT COUNT(*) AS Staging_Invoices
FROM stg.invoices;
GO

DROP TABLE dbo.invoices_import_test;
GO


----------------------------------------------------------
USE SaaS_Analytics;
GO

SELECT COUNT(*) AS Imported_Usage_Events
FROM dbo.usage_events_import_test;

SELECT TOP 10 *
FROM dbo.usage_events_import_test;
GO

USE SaaS_Analytics;
GO

INSERT INTO stg.usage_events
(
    event_id,
    organization_id,
    user_id,
    occurred_at,
    event_type,
    quantity
)
SELECT
    event_id,
    organization_id,
    user_id,
    occurred_at,
    event_type,
    quantity
FROM dbo.usage_events_import_test;
GO

SELECT COUNT(*) AS Staging_Usage_Events
FROM stg.usage_events;
GO

DROP TABLE dbo.usage_events_import_test;
GO

--------------------------------------------------

USE SaaS_Analytics;
GO

SELECT 'plans' AS Table_Name, COUNT(*) AS Total_Rows FROM stg.plans
UNION ALL
SELECT 'organizations', COUNT(*) FROM stg.organizations
UNION ALL
SELECT 'users', COUNT(*) FROM stg.users
UNION ALL
SELECT 'subscriptions', COUNT(*) FROM stg.subscriptions
UNION ALL
SELECT 'invoices', COUNT(*) FROM stg.invoices
UNION ALL
SELECT 'usage_events', COUNT(*) FROM stg.usage_events;
GO

------------------------------------------------------------------