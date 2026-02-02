SET TIME ZONE 'UTC';

select * from stg.events;

INSERT INTO stg.events (
    event_id,
    user_id,
    account_id,
    session_id,
    event_name,
    event_timestamp,
    event_date,
    event_properties,
    source,
    ingested_at,
    is_late_event,
    has_session,
    is_valid_event
)
SELECT
    event_id,
    user_id,
    account_id,
    session_id,
    event_name,

    CAST(event_timestamp AS TIMESTAMPTZ) AS event_timestamp,

    CAST(event_timestamp AS TIMESTAMPTZ)::DATE AS event_date,

    CASE
        WHEN event_properties IS NOT NULL AND event_properties <> ''
        THEN event_properties::jsonb
        ELSE NULL
    END AS event_properties,

    source,

    CAST(ingested_at AS TIMESTAMPTZ) AS ingested_at,

    CASE
        WHEN ingested_at IS NOT NULL
         AND event_timestamp IS NOT NULL
         AND CAST(event_timestamp AS TIMESTAMPTZ)
             < CAST(ingested_at AS TIMESTAMPTZ)
        THEN TRUE
        ELSE FALSE
    END AS is_late_event,

  CASE
        WHEN session_id IS NOT NULL THEN TRUE
        ELSE FALSE
    END AS has_session,

    CASE
        WHEN event_id IS NOT NULL
         AND event_name IS NOT NULL
         AND event_timestamp IS NOT NULL
        THEN TRUE
        ELSE FALSE
    END AS is_valid_event
	
FROM raw.events
WHERE event_timestamp IS NOT NULL;


INSERT INTO stg.sessions (
    session_id,
    user_id,
    account_id,
    session_start_at,
    session_end_at,
    platform
)
SELECT
    session_id,
    user_id,
    account_id,

    CAST(session_start_at AS TIMESTAMPTZ) AS session_start_at,

    CASE
        WHEN session_end_at IS NOT NULL
        THEN CAST(session_end_at AS TIMESTAMPTZ)
        ELSE NULL
    END AS session_end_at,

    platform
FROM raw.sessions;


INSERT INTO stg.users (
    user_id,
    account_id,
    full_name,
    email,
    country,
    role,
    user_status,
    created_at
)
SELECT
    user_id,
    account_id,
    full_name,
    email,
    country,
    role,
    user_status,
    CAST(created_at AS TIMESTAMPTZ) AS created_at
FROM raw.users;


INSERT INTO stg.accounts (
    account_id,
    account_name,
    created_at,
    account_status,
    plan_name,
    seats_purchased,
    billing_cycle,
    latest_period_start,
    latest_period_end
)
SELECT
    account_id,
    account_name,
    CAST(created_at AS TIMESTAMPTZ) AS created_at,
    account_status,
    plan_name,

    CASE
        WHEN seats_purchased::TEXT ~ '^[0-9]+$'
        THEN seats_purchased::INTEGER
        ELSE NULL
    END AS seats_purchased,

    billing_cycle,

    CAST(latest_period_start AS DATE) AS latest_period_start,
    CAST(latest_period_end AS DATE) AS latest_period_end

FROM raw.accounts;
