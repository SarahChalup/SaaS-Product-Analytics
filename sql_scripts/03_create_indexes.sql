-- Accounts
CREATE INDEX idx_accounts_created_at ON accounts(created_at);

-- Users
CREATE INDEX idx_users_account_id ON users(account_id);

-- Sessions
CREATE INDEX idx_sessions_user_start ON sessions(user_id, session_start_at);
CREATE INDEX idx_sessions_account_start ON sessions(account_id, session_start_at);

-- Events
CREATE INDEX idx_events_account_time ON events(account_id, event_timestamp);
CREATE INDEX idx_events_user_time ON events(user_id, event_timestamp);
CREATE INDEX idx_events_name_time ON events(event_name, event_timestamp);

