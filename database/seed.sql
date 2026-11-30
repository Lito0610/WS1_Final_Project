-- Seed data for GCAMS (PostgreSQL / Supabase)
-- Run AFTER supabase_schema.sql in the Supabase SQL Editor.
-- All demo accounts use password: password123

-- users (password_hash = bcrypt of 'password123')
INSERT INTO users (user_id, email, password_hash, status, role, name, faculty_id) VALUES
  (1, 'maria.santos@gcams.edu',   '$2b$10$zEiB686ZufTcTYg7C3S9gOu6zRny/NrrJmsWWN6JCEdQfWsG6bV42', 'active', 'counselor', 'Maria Santos',   NULL),
  (2, 'jose.rizal@gcams.edu',     '$2b$10$zEiB686ZufTcTYg7C3S9gOu6zRny/NrrJmsWWN6JCEdQfWsG6bV42', 'active', 'faculty',   'Jose Rizal',     'F-1001'),
  (3, 'ana.reyes@gcams.edu',      '$2b$10$zEiB686ZufTcTYg7C3S9gOu6zRny/NrrJmsWWN6JCEdQfWsG6bV42', 'active', 'faculty',   'Ana Reyes',      'F-1002'),
  (4,  'juan.dela.cruz@gcams.edu','$2b$10$zEiB686ZufTcTYg7C3S9gOu6zRny/NrrJmsWWN6JCEdQfWsG6bV42', 'active', 'student',   'Juan Dela Cruz', NULL),
  (5,  'maria.clara.gomez@gcams.edu','$2b$10$zEiB686ZufTcTYg7C3S9gOu6zRny/NrrJmsWWN6JCEdQfWsG6bV42','active','student',  'Maria Clara Gomez', NULL),
  (6,  'pedro.santos@gcams.edu',  '$2b$10$zEiB686ZufTcTYg7C3S9gOu6zRny/NrrJmsWWN6JCEdQfWsG6bV42', 'active', 'student',   'Pedro Santos',   NULL),
  (7,  'ana.patricia.lim@gcams.edu','$2b$10$zEiB686ZufTcTYg7C3S9gOu6zRny/NrrJmsWWN6JCEdQfWsG6bV42','active','student',  'Ana Patricia Lim', NULL),
  (8,  'miguel.torres@gcams.edu', '$2b$10$zEiB686ZufTcTYg7C3S9gOu6zRny/NrrJmsWWN6JCEdQfWsG6bV42', 'active', 'student',   'Miguel Torres',  NULL),
  (9,  'sophia.bautista@gcams.edu','$2b$10$zEiB686ZufTcTYg7C3S9gOu6zRny/NrrJmsWWN6JCEdQfWsG6bV42', 'active','student', 'Sophia Bautista', NULL)
ON CONFLICT (user_id) DO NOTHING;

-- students
INSERT INTO students (student_id, user_id, student_number, course, year_level, section, contact_number) VALUES
  (1, 4, '2021-00123', 'BS Information Technology',      3, 'BSIT-3A', '09171234567'),
  (2, 5, '2022-00456', 'BS Business Administration',     2, 'BSBA-2B', '09179876543'),
  (3, 6, '2020-00234', 'BS Computer Engineering',        4, 'BSCE-4A', '09175556677'),
  (4, 7, '2023-00567', 'BS Psychology',                  1, 'BSP-1C',  '09170001122'),
  (5, 8, '2021-00678', 'BS Accountancy',                 3, 'BSA-3B',  '09173334455'),
  (6, 9, '2022-00789', 'BS Hospitality Management',      2, 'BSHM-2A', '09176667788')
ON CONFLICT (student_id) DO NOTHING;

-- appointments
INSERT INTO appointments (appointment_id, student_id, counselor_id, concern_type, student_message, status, appointment_date, start_time, follow_up_date, date_requested) VALUES
  (1, 1, 1, 'academic',    'Nahirapan ako sa Calculus II at Ethicals. Pwede ba magpa-advice?', 'completed', '2025-10-15', '09:00', '2025-10-22', '2025-10-10 08:30:00'),
  (2, 2, 1, 'personal',    'May problema ako sa pamilya ko na nakakaapekto sa studies ko.',   'scheduled', '2025-11-05', '10:30', NULL,         '2025-10-28 14:10:00'),
  (3, 3, 1, 'career',      'Kailangan ko ng career guidance para sa specialization ko.',       'requested', NULL,         NULL,   NULL,         '2025-11-01 09:00:00'),
  (4, 4, 1, 'mental health','Nakakaranas ako ng anxiety at hirap magpokus sa klase.',          'scheduled', '2025-11-03', '13:00', '2025-11-10', '2025-10-30 16:45:00'),
  (5, 5, 1, 'financial',   'Nahihirapan akong magbayad ng tuition at aasahan ko ang scholarship application.', 'completed', '2025-10-20', '11:00', NULL, '2025-10-15 10:20:00'),
  (6, 6, 1, 'other',       'Nais kong magtanong tungkol sa club activities sa campus.',           'cancelled', '2025-11-02', '08:00', NULL,         '2025-10-25 11:15:00'),
  (7, 1, 1, 'academic',    'Follow-up sa previous appointment tungkol sa study habits.',        'no-show',   '2025-10-29', '14:00', NULL,         '2025-10-24 09:40:00'),
  (8, 2, 1, 'mental health','Need someone to talk to about stress from part-time job.',         'requested', NULL,         NULL,   NULL,         '2025-11-02 15:05:00')
ON CONFLICT (appointment_id) DO NOTHING;

-- session notes (one per completed/scheduled appointment)
INSERT INTO session_notes (note_id, appointment_id, notes, concern_level, created_at) VALUES
  (1, 1, 'Dr. Santos discussed time management strategies and recommended tutoring for Calculus II. Student agreed to weekly check-ins.', 'stable',     '2025-10-15 09:45:00'),
  (2, 4, 'Student expressed persistent anxiety symptoms. Encouraged to seek continued counseling and notified guardian per protocol.',  'monitoring', '2025-11-03 13:40:00'),
  (3, 5, 'Reviewed scholarship requirements and financial aid options. Student will submit documents by end of month.',               'stable',     '2025-10-20 11:30:00')
ON CONFLICT (note_id) DO NOTHING;

-- referrals
INSERT INTO referrals (referral_id, student_id, faculty_id, reasons, urgency, comment, status, school_year, created_at) VALUES
  (1, 1, 2, 'Consistent academic difficulty in major subjects; requested faculty monitoring.', 'routine', 'Please coordinate with subject instructors.', 'acknowledged', '2025-2026', '2025-10-16 09:00:00'),
  (2, 4, 3, 'Student showed signs of distress; referred for academic accommodation review.',   'urgent',   'Needs prompt attention before midterms.',        'pending',     '2025-2026', '2025-11-04 10:00:00'),
  (3, 3, 2, 'Career exploration; referred to guidance office for specialization advising.',   'routine',  NULL,                                           'closed',      '2025-2026', '2025-09-20 13:30:00')
ON CONFLICT (referral_id) DO NOTHING;

-- concern reports
INSERT INTO concern_reports (report_id, concern_type, description, subject_student_id, is_confirmed, status, date_submitted) VALUES
  (1, 'bullying',       'May nakakita na paulit-ulit na pakikibully kay Student 4 sa locker area.', 4,  TRUE,  'reviewed', '2025-10-05 07:30:00'),
  (2, 'academic pressure','Isang study group leader na nagre-report ng sobrang stress ng member nila sa finals.', NULL, FALSE, 'new',     '2025-11-01 14:00:00'),
  (3, 'mental health',  'Anonymous report about a student who often isolates themselves.',        6,  FALSE, 'new',     '2025-10-28 08:15:00')
ON CONFLICT (report_id) DO NOTHING;

-- risk scores (school_year '2025-2026')
INSERT INTO risk_scores (score_id, student_id, school_year, total_score, risk_level, risk_indicators, date_computed) VALUES
  (1, 1, '2025-2026', 10, 'green',  'referral(5),monitoring(5)',          '2025-11-15 06:00:00'),
  (2, 4, '2025-2026', 35, 'yellow', 'concern(10),monitoring(5),urgent(5),missed(15)', '2025-11-15 06:00:00'),
  (3, 6, '2025-2026', 65, 'red',    'concern(10),urgent(5),missed(15),serious(15),multipleReferral(15)', '2025-11-15 06:00:00')
ON CONFLICT (score_id) DO NOTHING;

-- notifications
INSERT INTO notifications (notification_id, user_id, message, is_read, email_sent, email_sent_at, created_at) VALUES
  (1, 1, 'New appointment request from Juan Dela Cruz (academic).',          FALSE, TRUE,  '2025-11-01 09:01:00', '2025-11-01 09:00:00'),
  (2, 1, 'New referral from Ana Reyes requires your review.',                FALSE, FALSE, NULL,                  '2025-11-04 10:01:00', '2025-11-04 10:00:00'),
  (3, 4, 'Your appointment on Nov 3 has been scheduled. See you then!',     TRUE,  TRUE,  '2025-10-30 16:46:00', '2025-10-30 16:45:00')
ON CONFLICT (notification_id) DO NOTHING;

-- audit logs
INSERT INTO audit_logs (log_id, user_id, action, record_id, "timestamp") VALUES
  (1, 1, 'CREATE appointment', '1', '2025-10-10 08:35:00'),
  (2, 1, 'UPDATE appointment status', '1', '2025-10-15 09:00:00'),
  (3, 2, 'CREATE referral', '1', '2025-10-16 09:05:00'),
  (4, NULL, 'LOGIN', NULL, '2025-11-01 08:00:00')
ON CONFLICT (log_id) DO NOTHING;
