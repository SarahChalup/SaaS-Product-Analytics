-- ==============================
-- Volume
-- ==============================
SELECT COUNT(*) FROM raw.accounts;
SELECT COUNT(*) FROM raw.users;
SELECT COUNT(*) FROM raw.sessions;
SELECT COUNT(*) FROM raw.events;

-- ==============================
-- Completeness
-- ==============================
SELECT
  COUNT(*) FILTER (WHERE account_id IS NULL) AS missing_account_id,
  COUNT(*) FILTER (WHERE created_at IS NULL) AS missing_created_at 
FROM raw.accounts;

SELECT
  COUNT(*) FILTER (WHERE user_id IS NULL) AS missing_user_id,
  COUNT(*) FILTER (WHERE account_id IS NULL) AS missing_account_id,
  COUNT(*) FILTER (WHERE created_at IS NULL) AS missing_created_at 
FROM raw.users;

SELECT
  COUNT(*) FILTER (WHERE session_id IS NULL) AS missing_session_id,
  COUNT(*) FILTER (WHERE user_id IS NULL) AS missing_user_id,
  COUNT(*) FILTER (WHERE account_id IS NULL) AS missing_account_id,
  COUNT(*) FILTER (WHERE session_start_at IS NULL) AS missing_session_start_at 
FROM raw.sessions;

SELECT
  COUNT(*) FILTER (WHERE event_id IS NULL) AS missing_event_id,
  COUNT(*) FILTER (WHERE session_id IS NULL) AS missing_session_id,
  COUNT(*) FILTER (WHERE user_id IS NULL) AS missing_user_id,
  COUNT(*) FILTER (WHERE account_id IS NULL) AS missing_account_id,
  COUNT(*) FILTER (WHERE event_timestamp IS NULL) AS missing_event_timestamp
FROM raw.events;

-- ==============================
-- Uniqueness
-- ==============================
SELECT
  COUNT(*) AS total_rows,
  COUNT(DISTINCT account_id) AS distinct_accounts,
  COUNT(*) - COUNT(DISTINCT account_id) AS duplicate_accounts
FROM raw.accounts;

SELECT
  COUNT(*) AS total_rows,
  COUNT(DISTINCT user_id) AS distinct_users,
  COUNT(*) - COUNT(DISTINCT user_id) AS duplicate_users
FROM raw.users;

SELECT
  COUNT(*) AS total_rows,
  COUNT(DISTINCT session_id) AS distinct_sessions,
  COUNT(*) - COUNT(DISTINCT session_id) AS duplicate_sesions
FROM raw.sessions;

SELECT
  COUNT(*) AS total_rows,
  COUNT(DISTINCT event_id) AS distinct_events,
  COUNT(*) - COUNT(DISTINCT event_id) AS duplicate_events
FROM raw.events;


-- ==============================
-- Plausability
-- ==============================
-- Accounts
SELECT DISTINCT account_status FROM raw.accounts;

SELECT DISTINCT plan_name FROM raw.accounts;

SELECT DISTINCT billing_cycle FROM raw.accounts;

-- Users
SELECT DISTINCT country FROM raw.users;

SELECT DISTINCT role FROM raw.users;

SELECT DISTINCT user_status FROM raw.users;

-- Sessions
SELECT DISTINCT platform FROM raw.sessions;

-- Events
SELECT DISTINCT event_name FROM raw.events;

SELECT DISTINCT source FROM raw.events;

-- Min and Max Dates
SELECT
  MIN(created_at),
  MAX(created_at)
FROM raw.accounts;

SELECT
  MIN(created_at),
  MAX(created_at)
FROM raw.users;

SELECT
  MIN(session_start_at),
  MAX(session_start_at)
FROM raw.sessions;

SELECT
  MIN(event_timestamp),
  MAX(event_timestamp)
FROM raw.events;

-- Validate Foreign Key Relationships
SELECT COUNT(*)
FROM raw.accounts a
LEFT JOIN raw.users u
  ON a.account_id = u.account_id
WHERE u.account_id IS NULL;

SELECT COUNT(*)
FROM raw.accounts a
LEFT JOIN raw.sessions s
  ON a.account_id = s.account_id
WHERE s.account_id IS NULL;

SELECT COUNT(*)
FROM raw.accounts a
LEFT JOIN raw.events e
  ON a.account_id = e.account_id
WHERE e.account_id IS NULL;

SELECT COUNT(*)
FROM raw.users u
LEFT JOIN raw.sessions s
  ON u.user_id = s.user_id
WHERE s.user_id IS NULL;

SELECT COUNT(*)
FROM raw.users u
LEFT JOIN raw.events e
  ON u.user_id = e.user_id
WHERE e.user_id IS NULL;

SELECT COUNT(*)
FROM raw.sessions s
LEFT JOIN raw.events e
  ON s.session_id = e.session_id
WHERE e.session_id IS NULL;


