# B2B SaaS Analytics — Data Dictionary

## 1. Source and Scope

This data dictionary is based on the supplied `saas_subscriptions.schema.sql` file.

It documents six tables covering subscription plans, organisations, users, subscriptions, invoices and product usage events.

The dictionary describes the declared columns, data types, nullability and relationships.

## 2. Entity Relationship Overview

The schema defines the following relationships:

- One organisation can have many users.
- One organisation can have many subscriptions.
- One plan can be associated with many subscriptions.
- One subscription can have many invoices.
- One organisation can have many usage events.
- One user can be associated with many usage events.

### Primary Keys

| Table | Primary Key |
|---|---|
| plans | plan_id |
| organizations | organization_id |
| users | user_id |
| subscriptions | subscription_id |
| invoices | invoice_id |
| usage_events | event_id |

## 3. Plans Table

Stores subscription plan information and pricing attributes.

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| plan_id | INTEGER | No | Unique identifier for each plan. |
| plan_name | VARCHAR | No | Name of the subscription plan. |
| tier | VARCHAR | No | Plan tier or category. |
| monthly_price | DECIMAL(12,2) | No | Monthly subscription price. |
| seat_price | DECIMAL(12,2) | No | Price associated with an individual seat. |
| billing_interval | VARCHAR | No | Billing interval for the plan. |
| is_active | BOOLEAN | No | Indicates whether the plan is active. |

## 4. Organizations Table

Stores customer organisation information and acquisition details.

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| organization_id | INTEGER | No | Unique identifier for each organisation. |
| org_name | VARCHAR | No | Organisation name. |
| industry | VARCHAR | No | Industry associated with the organisation. |
| country | VARCHAR | No | Country associated with the organisation. |
| employee_band | VARCHAR | No | Employee-size category. |
| signed_up_on | DATE | No | Date the organisation registered. |
| acquisition_channel | VARCHAR | Yes | Channel through which the organisation was acquired. |

## 5. Users Table

Stores individual user information and organisation associations.

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| user_id | INTEGER | No | Unique identifier for each user. |
| organization_id | INTEGER | No | Organisation associated with the user. |
| email | VARCHAR | No | User email address. |
| role | VARCHAR | No | User's assigned role. |
| joined_on | DATE | No | Date the user joined. |
| deactivated_on | DATE | Yes | Date the user was deactivated, if recorded. |

**Relationship:** `organization_id` references `organizations.organization_id`.

## 6. Subscriptions Table

Stores subscription records, selected plans, lifecycle dates and seat information.

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| subscription_id | INTEGER | No | Unique identifier for each subscription. |
| organization_id | INTEGER | No | Organisation associated with the subscription. |
| plan_id | INTEGER | No | Subscription plan assigned. |
| started_on | DATE | No | Subscription start date. |
| ended_on | DATE | Yes | Subscription end date, if recorded. |
| seats | INTEGER | No | Number of seats associated with the subscription. |
| cancel_reason | VARCHAR | Yes | Recorded cancellation reason, if available. |

**Relationships:**
- `organization_id` references `organizations.organization_id`.
- `plan_id` references `plans.plan_id`.

## 7. Invoices Table

Stores billing records and invoice payment information.

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| invoice_id | INTEGER | No | Unique identifier for each invoice. |
| subscription_id | INTEGER | No | Subscription associated with the invoice. |
| issued_on | DATE | No | Date the invoice was issued. |
| period_start | DATE | No | Beginning of the billing period. |
| period_end | DATE | No | End of the billing period. |
| amount | DECIMAL(12,2) | No | Invoice amount. |
| status | VARCHAR | No | Invoice payment or processing status. |
| paid_on | DATE | Yes | Date payment was recorded, if available. |

**Relationship:** `subscription_id` references `subscriptions.subscription_id`.

## 8. Usage Events Table

Stores product activity and usage events associated with organisations and users.

| Column | Data Type | Nullable | Description |
|---|---|---|---|
| event_id | INTEGER | No | Unique identifier for each usage event. |
| organization_id | INTEGER | No | Organisation associated with the event. |
| user_id | INTEGER | Yes | User associated with the event, if recorded. |
| occurred_at | TIMESTAMP | No | Date and time the event occurred. |
| event_type | VARCHAR | No | Category of product usage activity. |
| quantity | INTEGER | No | Quantity recorded for the event. |

**Relationships:**
- `organization_id` references `organizations.organization_id`.
- `user_id` references `users.user_id`.

## 9. Relationship Summary

| Parent Table | Parent Key | Child Table | Foreign Key | Relationship |
|---|---|---|---|---|
| organizations | organization_id | users | organization_id | One-to-many |
| organizations | organization_id | subscriptions | organization_id | One-to-many |
| plans | plan_id | subscriptions | plan_id | One-to-many |
| subscriptions | subscription_id | invoices | subscription_id | One-to-many |
| organizations | organization_id | usage_events | organization_id | One-to-many |
| users | user_id | usage_events | user_id | One-to-many |

## 10. Data Interpretation Notes

1. VARCHAR columns contain text-based information.
2. DECIMAL(12,2) fields store numeric values with two decimal places.
3. BOOLEAN fields represent true/false values.
4. Nullable columns allow records where the relevant value is not available.
5. A missing subscription end date does not automatically establish that a subscription is active.
6. A missing user deactivation date does not automatically establish current user activity.
7. Usage events with no recorded user ID can still be associated with an organisation.
8. The schema does not define every possible business rule or permitted value for fields such as status, role, tier and event_type.

## 11. Conclusion

The six-table structure provides the foundation for analysing the B2B SaaS business across organisations, users, plans, subscriptions, invoices and product usage.

Understanding these tables and their relationships supports accurate SQL development, data modelling and Power BI reporting.