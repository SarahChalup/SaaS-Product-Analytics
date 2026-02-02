-- =========================================
-- STAGING LAYER TABLES
-- Cleaned & typed data
-- =========================================

CREATE TABLE IF NOT EXISTS stg.accounts (
    account_id TEXT NOT NULL,
    account_name TEXT,
    created_at TIMESTAMPTZ NOT NULL,
    account_status TEXT,
    plan_name TEXT,
    seats_purchased INTEGER,
    billing_cycle TEXT,
    latest_period_start DATE,
    latest_period_end DATE
);

CREATE TABLE IF NOT EXISTS stg.users (
    user_id TEXT NOT NULL,
    account_id TEXT NOT NULL,
    full_name TEXT,
    email TEXT,
    country TEXT,
    role TEXT,
    user_status TEXT,
    created_at TIMESTAMPTZ NOT NULL
);

CREATE TABLE IF NOT EXISTS stg.sessions (
    session_id TEXT NOT NULL,
    user_id TEXT NOT NULL,
    account_id TEXT,
    session_start_at TIMESTAMPTZ NOT NULL,
    session_end_at TIMESTAMPTZ,
    platform TEXT
);

CREATE TABLE IF NOT EXISTS stg.events (
    event_id TEXT NOT NULL,
    user_id TEXT,
    account_id TEXT,
    session_id TEXT,
    event_name TEXT NOT NULL,
    event_timestamp TIMESTAMPTZ NOT NULL,
    event_date DATE NOT NULL,
    event_properties JSONB,
    source TEXT,
    ingested_at TIMESTAMPTZ,

    -- data quality flags
    is_late_event BOOLEAN,
    has_session BOOLEAN,
    is_valid_event BOOLEAN
);