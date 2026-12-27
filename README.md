# B2B SaaS Analytics

### Revenue Intelligence | Subscription Analytics | Customer Insights | Product Intelligence

An end-to-end Business Intelligence project analysing a simulated B2B SaaS business through SQL-based data analysis and interactive Power BI dashboards.

The project explores revenue performance, subscription lifecycle, organizational characteristics and product engagement to transform operational data into actionable business insights.

---

## 1. Project Overview

B2B SaaS companies generate large volumes of operational data across customers, subscriptions, billing and product usage.

This project brings these datasets together to provide a consolidated view of business performance and support data-driven decision-making.

### Business Objectives

- Analyse invoice and revenue performance.
- Understand subscription distribution and lifecycle patterns.
- Evaluate organizational and customer characteristics.
- Investigate product usage and engagement.
- Identify data quality issues.
- Develop interactive business intelligence dashboards.

---

## 2. Technology Stack

| Technology | Application |
|---|---|
| SQL | Data exploration, cleansing, transformation and business logic |
| Power BI | Data modelling, DAX and interactive reporting |
| CSV | Source datasets |
| Parquet | Supporting raw data format |

---

## 3. Dataset Overview

The project uses six interconnected datasets.

| Dataset | Approximate Records |
|---|---:|
| Organizations | 3,000 |
| Users | 26,000 |
| Subscriptions | 4,200 |
| Invoices | 46,000 |
| Usage Events | 180,000 |
| Plans | 8 |

---

## 4. Power BI Dashboard

The analytical report consists of four interconnected dashboard pages.

### Page 1 — Executive Intelligence

![Executive Intelligence](08_Dashboard_Screenshots/Executive_Intelligence.png)

### Page 2 — Revenue Intelligence

![Revenue Intelligence](08_Dashboard_Screenshots/Revenue_Intelligence.png)

### Page 3 — Subscription Intelligence

![Subscription Intelligence](08_Dashboard_Screenshots/Subscription_Intelligence.png)

### Page 4 — Product Intelligence

![Product Intelligence](08_Dashboard_Screenshots/Product_Intelligence.png)

### Key Business Takeaways

![Key Takeaways](08_Dashboard_Screenshots/Key_Takeaways_view.png)

---

## 5. Key Business Findings

| Metric | Result |
|---|---:|
| Organizations | 3,000 |
| Total Subscriptions | 4,200 |
| Total Seats | 56,768 |
| Average Seats per Subscription | 13.52 |
| Paid Invoice Revenue | 30,079,838 |
| Failed Invoice Amount | 2,438,455 |
| Refunded Invoice Amount | 938,330 |
| Open Invoice Amount | 704,585 |

### Revenue Intelligence
- Enterprise subscriptions contribute approximately 40.60% of total revenue.
- Business subscriptions contribute approximately 36.65%.
- Paid invoices account for the largest recorded invoice value.

### Subscription Intelligence
- The analysis covers 4,200 subscriptions.
- 2,010 subscriptions have no recorded end date.
- Subscription lifecycle analysis helps identify patterns in subscription continuity and termination.

### Product Intelligence
- Usage activity includes API calls, dashboard views, exports, report runs, integration synchronizations, invitations and alert activity.
- Event-level analysis provides insight into organizational product engagement.

---

## 6. SQL Development

The SQL development workflow includes:

1. Staging table creation.
2. CSV data import.
3. Data quality assessment.
4. Data cleansing.
5. Data transformation.
6. Business logic development.
7. Analytical view creation.
8. Stored procedure development.
9. Performance optimization.

The data quality assessment identified missing values and a limited number of date-related anomalies. No duplicate records or orphaned relationships were identified in the recorded audit.

---

## 7. Repository Structure

```text
B2B-SaaS-Analytics/
│
├── 01_Project_Documentation/
├── 02_Source_Data/
├── 03_SQL_Development/
├── 04_Power_BI/
├── 05_Analysis_and_Research/
├── 06_Testing_and_Validation/
├── 07_Deliverables/
├── 08_Dashboard_Screenshots/
│
└── README.md
```

---

## 8. Business Value

This project demonstrates how SQL-based data preparation and Power BI reporting can transform operational SaaS data into meaningful business intelligence.

The resulting dashboards provide stakeholders with visibility into revenue performance, subscription health and product engagement, supporting more informed business decisions.

---

## 9. Limitations

- The dataset represents a simulated SaaS business.
- Some records contain missing or incomplete lifecycle information.
- Revenue figures retain the original numeric units provided by the dataset; no currency is assumed.
- Findings are specific to the available dataset and should not be interpreted as universal industry benchmarks.

---

## 10. Project Information

**Project:** B2B SaaS Analytics  
**Category:** Business Intelligence & Data Analytics  
**Author:** Fateh Mohammad

**Core Focus:** SQL | Data Analysis | Power BI | Business Intelligence
