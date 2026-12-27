# Testing and Validation

## 1. Purpose

This document summarises the data-quality checks and validation activities performed during the B2B SaaS Analytics project.

The objective was to assess source data integrity, verify relationships, identify anomalies and confirm that the prepared clean-layer tables retained the expected records.

## 2. Source Data Validation

Six datasets were included in the validation process.

| Dataset | Recorded Rows |
|---|---:|
| Plans | 8 |
| Organizations | 3,000 |
| Users | 26,000 |
| Subscriptions | 4,200 |
| Invoices | 46,000 |
| Usage Events | 180,000 |

Source and staging record counts were checked for consistency.

## 3. Data Quality Checks

The following checks were performed:

- Duplicate record identification.
- Missing-value assessment.
- Orphan relationship identification.
- Date sequence anomaly checks.
- Zero-value invoice identification.
- Source, staging and clean-layer row-count comparison.

## 4. Validation Results

### 4.1 Duplicate Records

No duplicate records were identified in the audited datasets.

### 4.2 Missing Values

The audit identified missing values in the following fields:

| Dataset | Field | Missing Records |
|---|---|---:|
| Organizations | Acquisition Channel | 528 |
| Users | Deactivated On | 22,437 |
| Subscriptions | Ended On | 2,010 |
| Subscriptions | Cancel Reason | 2,010 |
| Invoices | Paid On | 5,514 |
| Usage Events | User ID | 25,221 |

Missing values were retained or interpreted according to their field meaning rather than automatically treated as errors.

### 4.3 Orphan Relationships

No orphan references were identified in the relationship checks performed.

### 4.4 Date Anomalies

The audit identified:

- 2 users whose deactivation dates occurred before their joining dates.
- 23 subscriptions whose end dates occurred before their start dates.

These records were flagged as potential anomalies requiring business-rule interpretation.

### 4.5 Zero-Value Invoices

A total of 8,430 invoices had zero invoice amounts.

These records were identified during the audit and were not automatically treated as invalid transactions.

## 5. Clean-Layer Validation

The prepared clean-layer tables retained the corresponding source and staging record counts.

This confirmed row-count consistency across the preparation stages.

| Dataset | Clean-Layer Rows |
|---|---:|
| Plans | 8 |
| Organizations | 3,000 |
| Users | 26,000 |
| Subscriptions | 4,200 |
| Invoices | 46,000 |
| Usage Events | 180,000 |

## 6. Invoice Status Validation

The recorded invoice status distribution was:

| Invoice Status | Records |
|---|---:|
| Paid | 40,486 |
| Failed | 3,210 |
| Refunded | 1,360 |
| Open | 944 |
| **Total** | **46,000** |

The status counts reconcile with the recorded invoice dataset size.

## 7. Validation Summary

The validation process established the following:

- No duplicate records were identified in the audited datasets.
- No orphan relationships were found in the checks performed.
- Missing values and date anomalies were documented.
- Zero-value invoices were identified for further business interpretation.
- Clean-layer record counts matched the corresponding source and staging counts.
- Invoice status counts reconciled with the total invoice records.

## 8. Limitations

These results represent the checks performed within this project. They do not establish that every business rule, relationship or possible data-quality issue has been tested.

Missing values, date anomalies and zero-value invoices require business context before any corrective action is taken.

---

**Project:** B2B SaaS Analytics  
**Database Platform:** Microsoft SQL Server  
**Validation Environment:** SQL Server Management Studio  
**Reporting Platform:** Power BI
