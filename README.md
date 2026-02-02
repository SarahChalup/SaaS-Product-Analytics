# SaaS Product Analytics

End-to-end analytics project simulating a B2B SaaS product usage environment, from data generation and modeling to KPI definition and executive-level BI reporting.

Project Scope

Product usage analytics for a subscription-based SaaS

Focus on engagement, retention, and productivity

Financial metrics intentionally excluded

Designed for leadership and product decision-making

Data Model

Entities: Accounts, Users, Sessions, Events

Event-level fact table with dimensional model (star schema)

Monthly analytical grain

Architecture

Raw: CSV ingestion, no transformations

Staging: Type casting, validation, deduplication

Core: Dimensional model optimized for analytics

Semantic Layer: Curated views for BI consumption

Key Metrics

Monthly Active Users (MAU)

Average Sessions per User

Account Retention Rate (Monthly)

Seats Utilization Rate

Average Session Duration

Feature Adoption Rate

BI & Visualization

Executive-level Power BI dashboard

Scorecards with month-over-month comparisons

Designed for leadership, product, and solutions teams

Assumptions & Limitations

Synthetic data generated with realistic distributions

Business logic handled upstream in SQL

Metrics reflect activity-based behavior, not contractual status

Tech Stack

* PostgreSQL

* Python (data generation & ingestion)

* SQL (transformations & modeling)

* Power BI (visualization)