-- Users dimension
CREATE TABLE IF NOT EXISTS users (
  user_pk         BIGINT PRIMARY KEY,
  user_id         BIGINT NOT NULL,
  first_seen_ts   TIMESTAMP NOT NULL,
  last_seen_ts    TIMESTAMP NOT NULL,
  total_sessions  BIGINT NOT NULL,
  total_events    BIGINT NOT NULL
);

-- Sessions dimension
CREATE TABLE IF NOT EXISTS sessions (
  session_pk        BIGINT PRIMARY KEY,
  user_id           BIGINT NOT NULL,
  session_id        TEXT NOT NULL,
  session_start_ts  TIMESTAMP NOT NULL,
  session_end_ts    TIMESTAMP NOT NULL,
  events_in_session BIGINT NOT NULL
);

-- Events fact
CREATE TABLE IF NOT EXISTS events (
  event_id    BIGINT PRIMARY KEY,
  user_pk     BIGINT NOT NULL,
  session_pk  BIGINT NOT NULL,
  event_ts    TIMESTAMP NOT NULL,
  event_name  TEXT NOT NULL,
  product_id  TEXT
);

-- Purchases fact
CREATE TABLE IF NOT EXISTS purchases (
  purchase_id BIGINT PRIMARY KEY,
  event_id    BIGINT NOT NULL,
  user_pk     BIGINT NOT NULL,
  session_pk  BIGINT NOT NULL,
  product_id  TEXT,
  amount_usd  DOUBLE PRECISION,
  event_ts    TIMESTAMP NOT NULL
);

-- Helpful indexes
CREATE INDEX IF NOT EXISTS idx_events_event_ts ON events(event_ts);
CREATE INDEX IF NOT EXISTS idx_events_event_name ON events(event_name);
CREATE INDEX IF NOT EXISTS idx_events_user_pk ON events(user_pk);
CREATE INDEX IF NOT EXISTS idx_events_session_pk ON events(session_pk);

CREATE INDEX IF NOT EXISTS idx_purchases_event_ts ON purchases(event_ts);
CREATE INDEX IF NOT EXISTS idx_purchases_user_pk ON purchases(user_pk);