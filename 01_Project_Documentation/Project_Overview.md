# B2B SaaS Analytics

## Project overview

B2B SaaS Analytics is an end-to-end business intelligence project
examining subscription revenue, billing outcomes, subscription lifecycle
patterns, customer organisations and product usage.

The solution uses Microsoft SQL Server for database development,
data-quality assessment, cleaning, transformation and analytical
business logic. Power BI is used to model the prepared data, calculate
analytical measures and present the findings through an interactive
four-page report.

## Business objectives

-   Monitor subscription and invoice revenue performance.
-   Understand invoice payment outcomes, including paid, failed,
    refunded and open invoices.
-   Examine subscription lifecycle patterns and plan distribution.
-   Understand organisation-level subscription and seat patterns.
-   Explore product usage activity across event categories.
-   Provide business-facing insights that can support revenue, customer
    and product decisions.

## Technology stack

  -----------------------------------------------------------------------
  Technology                          Role in the project
  ----------------------------------- -----------------------------------
  Microsoft SQL Server                Relational database and SQL
                                      processing

  SQL Server Management Studio (SSMS) Database development and
                                      administration

  SQL                                 Staging, data-quality checks,
                                      cleaning, transformation, views and
                                      business logic

  Power BI Desktop                    Data modelling and interactive
                                      reporting

  Power Query                         Data preparation

  DAX                                 Measures and analytical
                                      calculations

  CSV                                 Structured source files

  Parquet                             Columnar source files
  -----------------------------------------------------------------------

## Source datasets

The project uses six datasets:

  Dataset           Approximate source records
  --------------- ----------------------------
  Plans                                      8
  Organizations                          3,000
  Users                                 26,000
  Subscriptions                          4,200
  Invoices                              46,000
  Usage events                         180,000

Record counts are approximate source counts and should be interpreted
alongside the SQL import and validation results.

## SQL development workflow

The SQL work is organised into the following stages:

1.  Database setup.
2.  Staging table creation.
3.  Data import.
4.  Data-quality audit.
5.  Data cleaning.
6.  Transformation.
7.  Business logic and analytical views.
8.  Stored procedures.
9.  Performance optimisation.

## Power BI report structure

The report contains four analytical pages:

### Executive Intelligence

An executive-level view of the SaaS business, bringing together headline
performance indicators and key business signals.

### Revenue Intelligence

An examination of invoice revenue and billing outcomes, including paid,
failed, refunded and open invoice amounts.

### Subscription Intelligence

An analysis of subscription volume, subscription lifecycle status,
plan-related patterns and seat allocation.

### Product Intelligence

An exploration of product usage events and activity categories,
including API calls, dashboard views, exports, report runs, integration
synchronisations, invitations and alerts.

A separate Key Takeaways view presents the main business conclusions.

## Intended business value

The project demonstrates how operational SaaS data can be prepared and
analysed to help decision-makers monitor billing performance, understand
subscription patterns and investigate product engagement.

## Scope and interpretation

The analysis is based on the fields and records available in the
supplied datasets. Observed patterns are descriptive and should not
automatically be interpreted as causal explanations or predictions. Any
forecasting or churn-related conclusions should be read with the
assumptions and limitations documented in the relevant analysis
materials.
