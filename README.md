# SaaS Product Analytics

End-to-end analytics project simulating a B2B SaaS product usage 
environment, covering data generation, dimensional modeling, 
KPI definition, and executive BI reporting.

## Scope

Product usage analytics for a subscription-based SaaS focused on 
engagement, retention, and productivity metrics — designed for 
leadership and product decision-making. Financial metrics are 
intentionally excluded.

## Data Architecture

A four-layer pipeline built entirely in SQL:

- **Raw**: CSV ingestion, no transformations
- **Staging**: type casting, validation, and deduplication
- **Core**: star schema with an event-level fact table 
  (Accounts, Users, Sessions, Events) at monthly grain
- **Semantic layer**: curated views for BI consumption

## Key Metrics

MAU, average sessions per user, account retention rate, 
seats utilization, average session duration, and feature adoption rate.

## Dashboard

Executive-level Power BI dashboard with scorecards and 
month-over-month comparisons, designed for leadership, 
product, and solutions teams.

## Notes

Data is synthetically generated using a custom Python script that 
simulates realistic distributions, variable trends, and intentional 
human errors — designed to be caught and corrected in the staging layer.
Business logic is handled upstream in SQL; metrics reflect 
activity-based behavior, not contractual status.

## Tech

PostgreSQL · Python · SQL · Power BI
