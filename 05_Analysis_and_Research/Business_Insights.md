# B2B SaaS Analytics --- Business Insights

## 1. Executive summary

The project analyses a B2B SaaS dataset covering organisations, users,
subscriptions, invoices and product usage. The SQL audit and Power BI
analysis provide visibility into billing outcomes, subscription patterns
and product activity.

The observations below describe the available project data. They should
be interpreted as analytical findings rather than causal explanations.

## 2. Revenue and billing observations

The recorded invoice amounts by status were:

  Invoice status         Amount
  ---------------- ------------
  Paid               30,079,838
  Failed              2,438,455
  Refunded              938,330
  Open                  704,585

Paid invoices represent the largest recorded amount category. Failed and
refunded amounts are also material enough to warrant separate monitoring
rather than being combined with successful collections.

**Business implication:** SaaS finance teams can monitor invoice
outcomes by status and investigate failed payments, refunds and ageing
open invoices as distinct operational workflows.

## 3. Subscription and seat observations

The project contains 4,200 subscriptions. Of these, 2,010 have no
recorded end date in the analysed data. The reported total seat count is
56,768, with an average of 13.52 seats per subscription.

Revenue contribution by plan included:

  Plan           Share of recorded revenue
  ------------ ---------------------------
  Enterprise                        40.60%
  Business                          36.65%

Enterprise and Business together account for the majority of the
reported plan-level revenue contribution.

**Business implication:** Plan-level revenue and seat metrics can help
commercial teams understand where revenue is concentrated and support
plan-specific account reviews. A missing end date should not
automatically be interpreted as proof that a subscription is currently
active unless the underlying status rules confirm it.

## 4. Product usage observations

The usage-event dataset includes activity categories such as:

-   `alert_fired`
-   `api_call`
-   `dashboard_view`
-   `export`
-   `integration_sync`
-   `invite_sent`
-   `report_run`

These event types provide different views of product interaction. For
example, dashboard views and report runs represent different forms of
consumption, while API calls and integration synchronisations indicate
platform or integration activity.

**Business implication:** Product teams can track usage categories over
time and across customer segments to identify adoption patterns. Event
volume alone should not be treated as a complete measure of customer
value or satisfaction.

## 5. Data-quality considerations

The SQL audit recorded: - Zero duplicates in the audited datasets. -
Zero orphan references in the audited relationship checks. - 528 missing
acquisition-channel values. - 22,437 missing user deactivation dates. -
2,010 missing subscription end dates and cancellation reasons. - 5,514
missing invoice payment dates. - 25,221 usage events with no user ID. -
Two users with deactivation dates earlier than join dates. -
Twenty-three subscriptions with end dates earlier than start dates. -
8,430 zero-amount invoices.

These observations matter when interpreting acquisition, churn, payment
and product-engagement metrics. In particular, missing deactivation or
subscription end dates may reflect ongoing records, incomplete capture
or other business conditions; they should not be assigned a single
meaning without a validated rule.

## 6. Recommended areas for business monitoring

1.  **Collections:** Track failed, refunded and open invoice amounts
    separately from paid amounts.
2.  **Subscription health:** Monitor subscription lifecycle status and
    investigate inconsistent date sequences.
3.  **Plan performance:** Compare revenue and seat distribution across
    plans.
4.  **Product adoption:** Monitor usage-event categories over time and
    across organisations.
5.  **Data completeness:** Track missing acquisition, payment, lifecycle
    and user-linkage fields so that reporting limitations remain
    visible.

## 7. Interpretation notes

-   Revenue amounts are presented in the dataset's recorded units.
    Confirm the source currency before adding a currency symbol to
    public-facing materials.
-   Revenue contribution percentages are the reported project outputs
    and may vary if report filters or calculation definitions change.
-   A missing end date is not, by itself, a confirmed
    active-subscription indicator.
-   Usage-event counts are not equivalent to unique active users.
-   Churn, retention and forecasting conclusions should be interpreted
    using the precise definitions, observation windows and assumptions
    implemented in the project.

## 8. Conclusion

The project brings together billing, subscription and product-usage data
into a structured analytical workflow. Its principal business value is
to provide a consistent view of SaaS revenue outcomes, subscription
patterns and product activity while making data-quality limitations
explicit.
