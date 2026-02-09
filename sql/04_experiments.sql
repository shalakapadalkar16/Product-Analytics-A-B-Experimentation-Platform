-- ----------------------------
-- Experiments metadata
-- ----------------------------
CREATE TABLE IF NOT EXISTS experiments (
  experiment_id SERIAL PRIMARY KEY,
  name TEXT NOT NULL,
  start_date DATE NOT NULL,
  end_date DATE NOT NULL,
  description TEXT
);

-- ----------------------------
-- Assignments: 1 row per user per experiment
-- Deterministic split so reruns are stable
-- ----------------------------
CREATE TABLE IF NOT EXISTS experiment_assignments (
  experiment_id INT NOT NULL REFERENCES experiments(experiment_id),
  user_pk BIGINT NOT NULL REFERENCES users(user_pk),
  variant TEXT NOT NULL CHECK (variant IN ('control','treatment')),
  assigned_at TIMESTAMP NOT NULL DEFAULT NOW(),
  PRIMARY KEY (experiment_id, user_pk)
);

CREATE INDEX IF NOT EXISTS idx_exp_assignments_exp ON experiment_assignments(experiment_id);
CREATE INDEX IF NOT EXISTS idx_exp_assignments_variant ON experiment_assignments(experiment_id, variant);