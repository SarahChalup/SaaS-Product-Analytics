CREATE TABLE raw_accounts (
    account_id TEXT,
    account_name TEXT,
    created_at TEXT,
    account_status TEXT,
    plan_name TEXT,
    seats_purchased TEXT,
    billing_cycle TEXT,
    latest_period_start TEXT,
    latest_period_end TEXT
);
CREATE TABLE raw_users (
    user_id TEXT,
    account_id TEXT,
    full_name TEXT,
    email TEXT,
    country TEXT,
    role TEXT,
    user_status TEXT,
    created_at TEXT
);
CREATE TABLE raw_sessions (
    session_id TEXT,
    user_id TEXT,
    account_id TEXT,
    session_start_at TEXT,
    session_end_at TEXT,
    platform TEXT
);
CREATE TABLE raw_events (
    event_id TEXT,
    user_id TEXT,
    account_id TEXT,
    session_id TEXT,
    event_name TEXT,
    event_timestamp TEXT,
    event_properties TEXT,
    source TEXT,
    ingested_at TEXT
);
