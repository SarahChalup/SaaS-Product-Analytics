CREATE TABLE core.dim_date (
    date_id INTEGER PRIMARY KEY,        -- YYYYMMDD
    date DATE NOT NULL,
    year INTEGER NOT NULL,
    month INTEGER NOT NULL,
    day INTEGER NOT NULL,
    week INTEGER NOT NULL,
    is_weekend BOOLEAN NOT NULL
);

CREATE TABLE core.dim_account (
    account_id TEXT PRIMARY KEY,
    account_status TEXT NOT NULL,
    plan_name TEXT,
    seats_purchased INTEGER,
    billing_cycle TEXT,
    created_at TIMESTAMPTZ NOT NULL
);

CREATE TABLE core.dim_user (
    user_id TEXT PRIMARY KEY,
    account_id TEXT NOT NULL,
    country TEXT,
    role TEXT,
    user_status TEXT,
    created_at TIMESTAMPTZ NOT NULL,

    CONSTRAINT fk_user_account
        FOREIGN KEY (account_id)
        REFERENCES core.dim_account(account_id)
);

CREATE TABLE core.dim_session (
    session_id TEXT PRIMARY KEY,
    user_id TEXT NOT NULL,
    account_id TEXT NOT NULL,
    platform TEXT,
    session_start_at TIMESTAMPTZ NOT NULL,
    session_end_at TIMESTAMPTZ,
    session_duration_sec INTEGER,

    CONSTRAINT fk_session_user
        FOREIGN KEY (user_id)
        REFERENCES core.dim_user(user_id),

    CONSTRAINT fk_session_account
        FOREIGN KEY (account_id)
        REFERENCES core.dim_account(account_id)
);


CREATE TABLE core.fact_events (
    event_id TEXT PRIMARY KEY,

    event_timestamp TIMESTAMPTZ NOT NULL,
    date_id INTEGER NOT NULL,

    user_id TEXT NOT NULL,
    account_id TEXT NOT NULL,
    session_id TEXT,

    event_name TEXT NOT NULL,
    source TEXT,

    has_session BOOLEAN NOT NULL,
    is_late_event BOOLEAN NOT NULL,


    CONSTRAINT fk_event_date
        FOREIGN KEY (date_id)
        REFERENCES core.dim_date(date_id),

    CONSTRAINT fk_event_user
        FOREIGN KEY (user_id)
        REFERENCES core.dim_user(user_id),

    CONSTRAINT fk_event_account
        FOREIGN KEY (account_id)
        REFERENCES core.dim_account(account_id),

    CONSTRAINT fk_event_session
        FOREIGN KEY (session_id)
        REFERENCES core.dim_session(session_id)
);
