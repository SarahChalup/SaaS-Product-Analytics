-- =========================================
-- RAW LAYER TABLES
-- Data as ingested
-- =========================================

CREATE TABLE IF NOT EXISTS raw.accounts (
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

CREATE TABLE IF NOT EXISTS raw.users (
    user_id TEXT,
    account_id TEXT,
    full_name TEXT,
    email TEXT,
    country TEXT,
    role TEXT,
    user_status TEXT,
    created_at TEXT
);

CREATE TABLE IF NOT EXISTS raw.sessions (
    session_id TEXT,
    user_id TEXT,
    account_id TEXT,
    session_start_at TEXT,
    session_end_at TEXT,
    platform TEXT
);

CREATE TABLE IF NOT EXISTS raw.events (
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