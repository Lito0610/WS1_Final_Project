-- GCAMS database schema — PostgreSQL (Supabase) version
-- Converted from MySQL export database/db_project.sql
-- Run this in the Supabase SQL Editor (or psql) against your project.

CREATE TABLE IF NOT EXISTS users (
  user_id SERIAL PRIMARY KEY,
  email VARCHAR(255) NOT NULL UNIQUE,
  password_hash VARCHAR(255) NOT NULL,
  status VARCHAR(30) NOT NULL DEFAULT 'pending'
    CHECK (status IN ('active','pending','deactivated')),
  role VARCHAR(30) NOT NULL
    CHECK (role IN ('counselor','faculty','student')),
  name VARCHAR(150) NOT NULL,
  faculty_id VARCHAR(50) UNIQUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  counselor_guard SMALLINT GENERATED ALWAYS AS (
    CASE WHEN role = 'counselor' THEN 1 ELSE NULL END
  ) STORED,
  CONSTRAINT ck_users_bcrypt CHECK (
    password_hash ~ '^\$2[aby]\$[0-9]{2}\$[./A-Za-z0-9]{53}$'
  ),
  CONSTRAINT uq_one_counselor UNIQUE (counselor_guard)
);

CREATE TABLE IF NOT EXISTS students (
  student_id SERIAL PRIMARY KEY,
  user_id INTEGER NOT NULL UNIQUE,
  student_number VARCHAR(50) NOT NULL UNIQUE,
  course VARCHAR(120) NOT NULL,
  year_level SMALLINT NOT NULL CHECK (year_level BETWEEN 1 AND 6),
  section VARCHAR(30) NOT NULL,
  contact_number VARCHAR(30),
  FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS appointments (
  appointment_id SERIAL PRIMARY KEY,
  student_id INTEGER NOT NULL,
  counselor_id INTEGER NULL,
  concern_type VARCHAR(30) NOT NULL
    CHECK (concern_type IN ('academic','personal','career','financial','mental health','other')),
  student_message VARCHAR(500),
  status VARCHAR(30) NOT NULL DEFAULT 'requested'
    CHECK (status IN ('requested','scheduled','completed','cancelled','no-show')),
  appointment_date DATE,
  start_time TIME,
  follow_up_date DATE,
  date_requested TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP
);
CREATE INDEX IF NOT EXISTS idx_appt_status_date ON appointments (status, appointment_date);
CREATE INDEX IF NOT EXISTS idx_appt_student_status ON appointments (student_id, status);
ALTER TABLE appointments
  ADD CONSTRAINT fk_appt_student FOREIGN KEY (student_id)
    REFERENCES students(student_id) ON DELETE CASCADE,
  ADD CONSTRAINT fk_appt_counselor FOREIGN KEY (counselor_id)
    REFERENCES users(user_id) ON DELETE SET NULL;

CREATE TABLE IF NOT EXISTS session_notes (
  note_id SERIAL PRIMARY KEY,
  appointment_id INTEGER NOT NULL UNIQUE,
  notes TEXT NOT NULL,
  concern_level VARCHAR(30) NOT NULL
    CHECK (concern_level IN ('stable','monitoring','serious')),
  created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (appointment_id) REFERENCES appointments(appointment_id) ON DELETE CASCADE
);

CREATE TABLE IF NOT EXISTS referrals (
  referral_id SERIAL PRIMARY KEY,
  student_id INTEGER NOT NULL,
  faculty_id INTEGER NOT NULL,
  reasons TEXT NOT NULL,
  urgency VARCHAR(30) NOT NULL DEFAULT 'routine'
    CHECK (urgency IN ('routine','urgent')),
  comment TEXT,
  status VARCHAR(30) NOT NULL DEFAULT 'pending'
    CHECK (status IN ('pending','acknowledged','closed')),
  school_year CHAR(9) NOT NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE,
  FOREIGN KEY (faculty_id) REFERENCES users(user_id) ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS idx_ref_student_sy_status ON referrals (student_id, school_year, status);
CREATE INDEX IF NOT EXISTS idx_ref_faculty ON referrals (faculty_id);

CREATE TABLE IF NOT EXISTS concern_reports (
  report_id SERIAL PRIMARY KEY,
  concern_type VARCHAR(30) NOT NULL
    CHECK (concern_type IN ('bullying','harassment','mental health','academic pressure','safety','other')),
  description TEXT NOT NULL,
  subject_student_id INTEGER NULL,
  is_confirmed BOOLEAN NOT NULL DEFAULT FALSE,
  status VARCHAR(30) NOT NULL DEFAULT 'new'
    CHECK (status IN ('new','reviewed','resolved')),
  date_submitted TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (subject_student_id) REFERENCES students(student_id) ON DELETE SET NULL
);
CREATE INDEX IF NOT EXISTS idx_report_student_confirmed ON concern_reports (subject_student_id, is_confirmed);
CREATE INDEX IF NOT EXISTS idx_report_status ON concern_reports (status);

CREATE TABLE IF NOT EXISTS risk_rules (
  rule_id SERIAL PRIMARY KEY,
  indicator_name VARCHAR(50) NOT NULL UNIQUE,
  points SMALLINT NOT NULL CHECK (points >= 0)
);

INSERT INTO risk_rules (indicator_name, points) VALUES
  ('referral', 5), ('multipleReferral', 15), ('urgent', 5), ('missed', 15),
  ('concern', 10), ('monitoring', 5), ('serious', 15)
ON CONFLICT (indicator_name) DO UPDATE SET points = EXCLUDED.points;

CREATE TABLE IF NOT EXISTS risk_scores (
  score_id SERIAL PRIMARY KEY,
  student_id INTEGER NOT NULL,
  school_year CHAR(9) NOT NULL,
  total_score SMALLINT NOT NULL CHECK (total_score >= 0),
  risk_level VARCHAR(30) NOT NULL
    CHECK (risk_level IN ('green','yellow','red')),
  risk_indicators TEXT NOT NULL,
  date_computed TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE (student_id, school_year),
  FOREIGN KEY (student_id) REFERENCES students(student_id) ON DELETE CASCADE,
  CONSTRAINT ck_risk_level_matches_score CHECK (
    (risk_level = 'green'  AND total_score < 30)
    OR (risk_level = 'yellow' AND total_score >= 30 AND total_score < 60)
    OR (risk_level = 'red'    AND total_score >= 60)
  )
);

CREATE TABLE IF NOT EXISTS notifications (
  notification_id SERIAL PRIMARY KEY,
  user_id INTEGER NOT NULL,
  message VARCHAR(500) NOT NULL,
  is_read BOOLEAN NOT NULL DEFAULT FALSE,
  email_sent BOOLEAN NOT NULL DEFAULT FALSE,
  email_sent_at TIMESTAMPTZ NULL,
  created_at TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE CASCADE
);
CREATE INDEX IF NOT EXISTS idx_notif_user_read ON notifications (user_id, is_read);

CREATE TABLE IF NOT EXISTS audit_logs (
  log_id SERIAL PRIMARY KEY,
  user_id INTEGER NULL,
  action VARCHAR(150) NOT NULL,
  record_id VARCHAR(50),
  "timestamp" TIMESTAMPTZ NOT NULL DEFAULT CURRENT_TIMESTAMP,
  FOREIGN KEY (user_id) REFERENCES users(user_id) ON DELETE SET NULL
);

-- Lock the tables from Supabase's public Data API (PostgREST anon/auth keys);
-- the Express API connects as the postgres role and keeps full access.
-- With RLS enabled and no policies, public roles are denied all access.
ALTER TABLE users             ENABLE ROW LEVEL SECURITY;
ALTER TABLE students          ENABLE ROW LEVEL SECURITY;
ALTER TABLE appointments      ENABLE ROW LEVEL SECURITY;
ALTER TABLE session_notes     ENABLE ROW LEVEL SECURITY;
ALTER TABLE referrals         ENABLE ROW LEVEL SECURITY;
ALTER TABLE concern_reports   ENABLE ROW LEVEL SECURITY;
ALTER TABLE risk_rules        ENABLE ROW LEVEL SECURITY;
ALTER TABLE risk_scores       ENABLE ROW LEVEL SECURITY;
ALTER TABLE notifications     ENABLE ROW LEVEL SECURITY;
ALTER TABLE audit_logs        ENABLE ROW LEVEL SECURITY;
