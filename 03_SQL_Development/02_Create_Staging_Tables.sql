/*
PROJECT 03: B2B SaaS ANALYTICS
STAGE: STAGING TABLE CREATION
SOURCE: SQL Shed SaaS Subscriptions Dataset

Purpose:
Create six staging tables in the SaaS_Analytics database.

Source records: 259,208
*/

USE SaaS_Analytics;
GO

CREATE SCHEMA stg AUTHORIZATION dbo;
GO

-- ============================================
-- 1. PLANS
-- ============================================

CREATE TABLE stg.plans
(
    plan_id INT NOT NULL,
    plan_name NVARCHAR(50) NOT NULL,
    tier NVARCHAR(30) NOT NULL,
    monthly_price DECIMAL(12,2) NOT NULL,
    seat_price DECIMAL(12,2) NOT NULL,
    billing_interval NVARCHAR(20) NOT NULL,
    is_active BIT NOT NULL
);
GO


-- ============================================
-- 2. ORGANIZATIONS
-- ============================================

CREATE TABLE stg.organizations
(
    organization_id INT NOT NULL,
    org_name NVARCHAR(100) NOT NULL,
    industry NVARCHAR(50) NOT NULL,
    country NVARCHAR(10) NOT NULL,
    employee_band NVARCHAR(30) NOT NULL,
    signed_up_on DATE NOT NULL,
    acquisition_channel NVARCHAR(50) NULL
);
GO


-- ============================================
-- 3. USERS
-- ============================================

CREATE TABLE stg.users
(
    user_id INT NOT NULL,
    organization_id INT NOT NULL,
    email NVARCHAR(100) NOT NULL,
    role NVARCHAR(30) NOT NULL,
    joined_on DATE NOT NULL,
    deactivated_on DATE NULL
);
GO


-- ============================================
-- 4. SUBSCRIPTIONS
-- ============================================

CREATE TABLE stg.subscriptions
(
    subscription_id INT NOT NULL,
    organization_id INT NOT NULL,
    plan_id INT NOT NULL,
    started_on DATE NOT NULL,
    ended_on DATE NULL,
    seats INT NOT NULL,
    cancel_reason NVARCHAR(50) NULL
);
GO


-- ============================================
-- 5. INVOICES
-- ============================================

CREATE TABLE stg.invoices
(
    invoice_id INT NOT NULL,
    subscription_id INT NOT NULL,
    issued_on DATE NOT NULL,
    period_start DATE NOT NULL,
    period_end DATE NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    status NVARCHAR(30) NOT NULL,
    paid_on DATE NULL
);
GO


-- ============================================
-- 6. USAGE EVENTS
-- ============================================

CREATE TABLE stg.usage_events
(
    event_id INT NOT NULL,
    organization_id INT NOT NULL,
    user_id INT NULL,
    occurred_at DATETIME2(6) NOT NULL,
    event_type NVARCHAR(50) NOT NULL,
    quantity INT NOT NULL
);
GO


-- ============================================
-- VERIFY TABLE CREATION
-- ============================================

SELECT
    TABLE_SCHEMA,
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'stg'
ORDER BY TABLE_NAME;
GO

