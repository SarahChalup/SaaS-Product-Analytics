INSERT INTO core.dim_date (
    date_id,
    date,
    year,
    month,
    day,
    week,
    is_weekend
)
SELECT
    (EXTRACT(YEAR FROM d)::INT * 10000
     + EXTRACT(MONTH FROM d)::INT * 100
     + EXTRACT(DAY FROM d)::INT) AS date_id,
    d AS date,
    EXTRACT(YEAR FROM d)::INT,
    EXTRACT(MONTH FROM d)::INT,
    EXTRACT(DAY FROM d)::INT,
    EXTRACT(WEEK FROM d)::INT,
    CASE
        WHEN EXTRACT(ISODOW FROM d) IN (6,7)
        THEN TRUE
        ELSE FALSE
    END
FROM generate_series(
    (SELECT MIN(event_timestamp)::DATE FROM core.fact_events),
    (SELECT MAX(event_timestamp)::DATE FROM core.fact_events),
    INTERVAL '1 day'
) d
ON CONFLICT (date_id) DO NOTHING;



INSERT INTO core.dim_account (
    account_id,
    account_status,
    plan_name,
    seats_purchased,
    billing_cycle,
    created_at
)
SELECT DISTINCT
    account_id,
    account_status,
    plan_name,
    seats_purchased,
    billing_cycle,
    created_at
FROM stg.accounts
WHERE account_id IS NOT NULL;



INSERT INTO core.dim_user (
    user_id,
    account_id,
    country,
    role,
    user_status,
    created_at
)
SELECT DISTINCT
    u.user_id,
    u.account_id,
    u.country,
    u.role,
    u.user_status,
    u.created_at
FROM stg.users u
JOIN core.dim_account a
  ON u.account_id = a.account_id
WHERE u.user_id IS NOT NULL;



INSERT INTO core.dim_session (
    session_id,
    user_id,
    account_id,
    platform,
    session_start_at,
    session_end_at,
    session_duration_sec
)
SELECT DISTINCT
    session_id,
    user_id,
    account_id,
    platform,
    session_start_at,
    session_end_at,
    CASE
        WHEN session_end_at IS NOT NULL
        THEN EXTRACT(EPOCH FROM (session_end_at - session_start_at))::INT
        ELSE NULL
    END AS session_duration_sec
FROM stg.sessions
WHERE session_id IS NOT NULL;



WITH dedup_events AS (
    SELECT
        e.*,
        ROW_NUMBER() OVER (
            PARTITION BY event_id
            ORDER BY ingested_at ASC
        ) AS rn
    FROM stg.events e
)
INSERT INTO core.fact_events (
    event_id,
    event_timestamp,
    date_id,
    user_id,
    account_id,
    session_id,
    event_name,
    source,
    has_session,
    is_late_event
)
SELECT
    event_id,
    event_timestamp,
    (EXTRACT(YEAR FROM event_timestamp)::INT * 10000
     + EXTRACT(MONTH FROM event_timestamp)::INT * 100
     + EXTRACT(DAY FROM event_timestamp)::INT) AS date_id,
    user_id,
    account_id,
    session_id,
    event_name,
    source,
    has_session,
    is_late_event
FROM dedup_events
WHERE rn = 1;