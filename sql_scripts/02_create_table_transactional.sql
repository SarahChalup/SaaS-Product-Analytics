CREATE TABLE accounts (
    account_id TEXT PRIMARY KEY, -- e.g. acc_1001
    account_name TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    account_status TEXT NOT NULL,
    plan_name TEXT NOT NULL,
    seats_purchased INTEGER NOT NULL CHECK (seats_purchased >= 0),
    billing_cycle TEXT NOT NULL,
    latest_period_start DATE,
    latest_period_end DATE
);

CREATE TABLE users (
    user_id TEXT PRIMARY KEY, -- e.g. usr_4509
    account_id TEXT NOT NULL REFERENCES accounts(account_id),
    full_name TEXT NOT NULL,
    email TEXT NOT NULL,
    country TEXT,
    role TEXT,
    user_status TEXT NOT NULL,
    created_at TIMESTAMPTZ NOT NULL DEFAULT now(),
    UNIQUE (email)
);

CREATE TABLE sessions (
    session_id TEXT PRIMARY KEY, -- e.g. sess_9021
    user_id TEXT NOT NULL REFERENCES users(user_id),
    account_id TEXT NOT NULL REFERENCES accounts(account_id),
    session_start_at TIMESTAMPTZ NOT NULL,
    session_end_at TIMESTAMPTZ,
    platform TEXT
);

CREATE TABLE events (
    event_id TEXT PRIMARY KEY, -- e.g. evt_77801
    user_id TEXT NOT NULL REFERENCES users(user_id),
    account_id TEXT NOT NULL REFERENCES accounts(account_id),
    session_id TEXT REFERENCES sessions(session_id),
    event_name TEXT NOT NULL,
    event_timestamp TIMESTAMPTZ NOT NULL,
    event_properties JSONB,
    source TEXT,
    ingested_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

ALTER TABLE users
ADD CONSTRAINT fk_users_account
FOREIGN KEY (account_id)
REFERENCES accounts(account_id);

ALTER TABLE sessions
ADD CONSTRAINT fk_sessions_account
FOREIGN KEY (account_id)
REFERENCES accounts(account_id);

ALTER TABLE sessions
ADD CONSTRAINT fk_sessions_user
FOREIGN KEY (user_id)
REFERENCES users(user_id);

ALTER TABLE events
ADD CONSTRAINT fk_events_account
FOREIGN KEY (account_id)
REFERENCES accounts(account_id);

ALTER TABLE events
ADD CONSTRAINT fk_events_user
FOREIGN KEY (user_id)
REFERENCES users(user_id);

ALTER TABLE events
ADD CONSTRAINT fk_events_session
FOREIGN KEY (session_id)
REFERENCES sessions(session_id);

