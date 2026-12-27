\# SQL Methodology



\## 1. Purpose



This document describes the SQL development approach used in the B2B SaaS Analytics project. Microsoft SQL Server is used to organise source data, assess data quality, prepare clean analytical tables and develop business-facing outputs for reporting.



\## 2. Database Environment



\- \*\*Database:\*\* `SaaS\_Analytics`

\- \*\*SQL Server Instance:\*\* `SQLEXPRESS`

\- \*\*Database Management:\*\* SQL Server Management Studio (SSMS)

\- \*\*Preparation Layers:\*\* Staging (`stg`) and Clean (`clean`)



The staging layer provides a controlled landing area for imported source records. The clean layer contains prepared data for subsequent analysis and reporting.



\## 3. Source Data



Six interconnected datasets are included:



\- Plans

\- Organizations

\- Users

\- Subscriptions

\- Invoices

\- Usage Events



The project includes CSV datasets, supporting Parquet files and a SQL schema definition.



\## 4. SQL Development Workflow



\### 4.1 Database Setup

Create and configure the project database and establish the required schemas and database objects.



\### 4.2 Staging Tables

Create staging structures aligned with the source datasets so imported records can be retained and examined before cleaning.



\### 4.3 Data Import

Load the source CSV datasets into SQL Server and check that imported row counts and structures are consistent with the expected inputs.



\### 4.4 Data Quality Assessment



Assess duplicate records, missing values, orphan references, unusual date sequences and other potential data-quality issues.



The recorded audit identified:



\- No duplicate records in the audited datasets.

\- No orphan relationships in the audited relationship checks.

\- Missing values in selected fields, including acquisition channel, user deactivation date, subscription end date and cancellation reason, invoice payment date, and usage-event user ID.

\- Two users with deactivation dates earlier than their join dates.

\- Twenty-three subscriptions with end dates earlier than their start dates.

\- 8,430 invoices with zero invoice amounts.



These findings are documented as audit observations and should not be interpreted as proof that every missing or unusual value is erroneous.



\### 4.5 Data Cleaning

Prepare clean-layer tables while retaining the source record counts. Cleaning decisions should preserve valid business meaning and avoid inventing missing values.



\### 4.6 Data Transformation

Apply the transformations required to make source data suitable for analysis, including consistent data types and business-ready fields.



\### 4.7 Business Logic and Analytical Views

Develop reusable SQL logic and analytical views to support revenue, subscription, organization and product-usage analysis.



\### 4.8 Stored Procedures

Use stored procedures where repeatable database operations or processing steps are required by the project.



\### 4.9 Performance Optimization

Review query structures and database objects for efficient and maintainable analytical processing.



\## 5. Validation Observations



The clean-layer row counts were reported as matching the corresponding source and staging counts.



The recorded audit identified zero duplicates and zero orphan references in the checks performed.



The invoice status distribution was:



| Invoice Status | Records |

|---|---:|

| Paid | 40,486 |

| Failed | 3,210 |

| Refunded | 1,360 |

| Open | 944 |



These counts describe the audited invoice data and should be reconciled with any later filtered report visuals before publication.



\## 6. Handoff to Power BI



The prepared SQL outputs support the Power BI data model and report.



Power BI is used for report-level measures, interactive filtering and visual analysis. The SQL layer provides the structured and reusable data-preparation foundation.



\## 7. Methodology Limitations



\- Missing values are not automatically treated as errors; their treatment depends on field meaning.

\- Date anomalies require business-rule interpretation before exclusion or correction.

\- Zero-value invoices may be valid records and should not be removed without a documented rule.

\- Analytical outputs depend on the definitions and filters used in the SQL and Power BI layers.

\- Supporting Parquet files are included in the project, but their specific processing role is documented separately from the SQL Server workflow.



\---



\*\*Project:\*\* B2B SaaS Analytics  

\*\*Database Platform:\*\* Microsoft SQL Server  

\*\*Development Environment:\*\* SQL Server Management Studio  

\*\*Reporting Platform:\*\* Power BI

