CREATE OR REPLACE VIEW core.v_engagement_monthly AS
WITH monthly_activity AS (
    SELECT
        d.year,
        d.month,
        f.user_id,
        COUNT(DISTINCT f.session_id) AS sessions_per_user
    FROM core.fact_events f
    JOIN core.dim_date d
      ON f.date_id = d.date_id
    GROUP BY d.year, d.month, f.user_id
)
SELECT
    year,
    month,
    COUNT(DISTINCT user_id) AS mau,
    ROUND(AVG(sessions_per_user), 2) AS avg_sessions_per_user
FROM monthly_activity
GROUP BY year, month
ORDER BY year, month;



-- feature adoption
CREATE OR REPLACE VIEW core.v_feature_adoption AS
WITH active_users AS (
    SELECT DISTINCT
        d.year,
        d.month,
        f.user_id
    FROM core.fact_events f
    JOIN core.dim_date d
      ON f.date_id = d.date_id
),
feature_users AS (
    SELECT DISTINCT
        d.year,
        d.month,
        f.user_id
    FROM core.fact_events f
    JOIN core.dim_date d
      ON f.date_id = d.date_id
    WHERE f.event_name = 'feature_used'
)
SELECT
    a.year,
    a.month,
    COUNT(DISTINCT f.user_id) AS users_using_feature,
    COUNT(DISTINCT a.user_id) AS active_users,
    ROUND(
        100.0 * COUNT(DISTINCT f.user_id)
        / NULLIF(COUNT(DISTINCT a.user_id), 0),
        2
    ) AS feature_adoption_rate
FROM active_users a
LEFT JOIN feature_users f
  ON a.year = f.year
 AND a.month = f.month
GROUP BY a.year, a.month
ORDER BY a.year, a.month;


-- retention

CREATE OR REPLACE VIEW core.v_account_retention AS
WITH monthly_accounts AS (
    SELECT DISTINCT
        d.year,
        d.month,
        f.account_id
    FROM core.fact_events f
    JOIN core.dim_date d
      ON f.date_id = d.date_id
),
retention_base AS (
    SELECT
        curr.year,
        curr.month,
        COUNT(DISTINCT curr.account_id) AS active_accounts,
        COUNT(DISTINCT prev.account_id) AS retained_accounts
    FROM monthly_accounts curr
    LEFT JOIN monthly_accounts prev
      ON curr.account_id = prev.account_id
     AND (curr.year * 12 + curr.month)
       = (prev.year * 12 + prev.month) + 1
    GROUP BY curr.year, curr.month
)
SELECT
    year,
    month,
    active_accounts,
    retained_accounts,
    ROUND(
        retained_accounts::NUMERIC
        / NULLIF(active_accounts, 0),
        4  
    ) AS account_retention_rate
FROM retention_base
ORDER BY year, month;



--seats utilization
CREATE OR REPLACE VIEW core.v_seats_utilization AS
WITH monthly_usage AS (
    SELECT DISTINCT
        d.year,
        d.month,
        f.account_id,
        f.user_id
    FROM core.fact_events f
    JOIN core.dim_date d
      ON f.date_id = d.date_id
)
SELECT
    m.year,
    m.month,
    m.account_id,
    COUNT(DISTINCT m.user_id) AS active_users,
    a.seats_purchased,
    ROUND(
        100.0 * COUNT(DISTINCT m.user_id)
        / NULLIF(a.seats_purchased, 0),
        2
    ) AS seats_utilization_rate
FROM monthly_usage m
JOIN core.dim_account a
  ON m.account_id = a.account_id
GROUP BY m.year, m.month, m.account_id, a.seats_purchased
ORDER BY m.year, m.month, m.account_id;


-- performance

CREATE OR REPLACE VIEW core.v_session_performance AS
SELECT
    d.year,
    d.month,
    ROUND(AVG(s.session_duration_sec), 2) AS avg_session_duration_sec
FROM core.dim_session s
JOIN core.fact_events f
  ON s.session_id = f.session_id
JOIN core.dim_date d
  ON f.date_id = d.date_id
GROUP BY d.year, d.month
ORDER BY d.year, d.month;



CREATE OR REPLACE VIEW core.v_seats_utilization_by_plan AS
WITH monthly_account_usage AS (
    SELECT
        d.year,
        d.month,
        f.account_id,
        a.plan_name,
        a.seats_purchased,
        COUNT(DISTINCT f.user_id) AS active_users
    FROM core.fact_events f
    JOIN core.dim_account a
      ON f.account_id = a.account_id
    JOIN core.dim_date d
      ON f.date_id = d.date_id
    GROUP BY
        d.year,
        d.month,
        f.account_id,
        a.plan_name,
        a.seats_purchased
)
SELECT
    year,
    month,
    plan_name,
    ROUND(AVG(seats_purchased), 1) AS avg_seats_purchased,
    ROUND(AVG(active_users), 1) AS avg_seats_used,
    ROUND(
        AVG(active_users)::NUMERIC / NULLIF(AVG(seats_purchased), 0),
        4
    ) AS seats_utilization_rate
FROM monthly_account_usage
GROUP BY year, month, plan_name
ORDER BY year, month, plan_name;