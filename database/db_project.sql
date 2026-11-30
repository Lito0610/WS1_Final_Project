-- MySQL dump of database `gcams`
-- Structure + seed data. Generated to mirror `mysqldump --routines=false --triggers=false`.

CREATE DATABASE IF NOT EXISTS gcams CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE gcams;

--
-- Table structure for table `users`
--

DROP TABLE IF EXISTS `users`;
CREATE TABLE `users` (
  `user_id` int NOT NULL AUTO_INCREMENT,
  `email` varchar(255) NOT NULL,
  `password_hash` varchar(255) NOT NULL,
  `status` enum('active','pending','deactivated') NOT NULL DEFAULT 'pending',
  `role` enum('counselor','faculty','student') NOT NULL,
  `name` varchar(150) NOT NULL,
  `faculty_id` varchar(50) DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  `counselor_guard` tinyint GENERATED ALWAYS AS (if((`role` = 'counselor'),1,NULL)) STORED,
  PRIMARY KEY (`user_id`),
  UNIQUE KEY `email` (`email`),
  UNIQUE KEY `faculty_id` (`faculty_id`),
  UNIQUE KEY `uq_one_counselor` (`counselor_guard`),
  CONSTRAINT `ck_users_bcrypt` CHECK (`password_hash` regexp '^\\$2[aby]\\$[0-9]{2}\\$[./A-Za-z0-9]{53}$')
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

--
-- Dumping data for table `users`
--

INSERT INTO `users` (`user_id`, `email`, `password_hash`, `status`, `role`, `name`, `faculty_id`, `created_at`) VALUES
(1,'maria.santos@gcams.edu','$2b$10$zEiB686ZufTcTYg7C3S9gOu6zRny/NrrJmsWWN6JCEdQfWsG6bV42','active','counselor','Maria Santos',NULL,'2025-09-01 08:00:00'),
(2,'jose.rizal@gcams.edu','$2b$10$zEiB686ZufTcTYg7C3S9gOu6zRny/NrrJmsWWN6JCEdQfWsG6bV42','active','faculty','Jose Rizal','F-1001','2025-09-01 08:05:00'),
(3,'ana.reyes@gcams.edu','$2b$10$zEiB686ZufTcTYg7C3S9gOu6zRny/NrrJmsWWN6JCEdQfWsG6bV42','active','faculty','Ana Reyes','F-1002','2025-09-01 08:10:00'),
(4,'juan.dela.cruz@gcams.edu','$2b$10$zEiB686ZufTcTYg7C3S9gOu6zRny/NrrJmsWWN6JCEdQfWsG6bV42','active','student','Juan Dela Cruz',NULL,'2025-09-05 09:00:00'),
(5,'maria.clara.gomez@gcams.edu','$2b$10$zEiB686ZufTcTYg7C3S9gOu6zRny/NrrJmsWWN6JCEdQfWsG6bV42','active','student','Maria Clara Gomez',NULL,'2025-09-05 09:05:00'),
(6,'pedro.santos@gcams.edu','$2b$10$zEiB686ZufTcTYg7C3S9gOu6zRny/NrrJmsWWN6JCEdQfWsG6bV42','active','student','Pedro Santos',NULL,'2025-09-06 10:00:00'),
(7,'ana.patricia.lim@gcams.edu','$2b$10$zEiB686ZufTcTYg7C3S9gOu6zRny/NrrJmsWWN6JCEdQfWsG6bV42','active','student','Ana Patricia Lim',NULL,'2025-09-06 10:10:00'),
(8,'miguel.torres@gcams.edu','$2b$10$zEiB686ZufTcTYg7C3S9gOu6zRny/NrrJmsWWN6JCEdQfWsG6bV42','active','student','Miguel Torres',NULL,'2025-09-07 11:00:00'),
(9,'sophia.bautista@gcams.edu','$2b$10$zEiB686ZufTcTYg7C3S9gOu6zRny/NrrJmsWWN6JCEdQfWsG6bV42','active','student','Sophia Bautista',NULL,'2025-09-07 11:15:00');

--
-- Table structure for table `students`
--

DROP TABLE IF EXISTS `students`;
CREATE TABLE `students` (
  `student_id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `student_number` varchar(50) NOT NULL,
  `course` varchar(120) NOT NULL,
  `year_level` tinyint unsigned NOT NULL,
  `section` varchar(30) NOT NULL,
  `contact_number` varchar(30) DEFAULT NULL,
  PRIMARY KEY (`student_id`),
  UNIQUE KEY `user_id` (`user_id`),
  UNIQUE KEY `student_number` (`student_number`),
  CONSTRAINT `students_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `students` (`student_id`, `user_id`, `student_number`, `course`, `year_level`, `section`, `contact_number`) VALUES
(1,4,'2021-00123','BS Information Technology',3,'BSIT-3A','09171234567'),
(2,5,'2022-00456','BS Business Administration',2,'BSBA-2B','09179876543'),
(3,6,'2020-00234','BS Computer Engineering',4,'BSCE-4A','09175556677'),
(4,7,'2023-00567','BS Psychology',1,'BSP-1C','09170001122'),
(5,8,'2021-00678','BS Accountancy',3,'BSA-3B','09173334455'),
(6,9,'2022-00789','BS Hospitality Management',2,'BSHM-2A','09176667788');

--
-- Table structure for table `appointments`
--

DROP TABLE IF EXISTS `appointments`;
CREATE TABLE `appointments` (
  `appointment_id` int NOT NULL AUTO_INCREMENT,
  `student_id` int NOT NULL,
  `counselor_id` int DEFAULT NULL,
  `concern_type` enum('academic','personal','career','financial','mental health','other') NOT NULL,
  `student_message` varchar(500) DEFAULT NULL,
  `status` enum('requested','scheduled','completed','cancelled','no-show') NOT NULL DEFAULT 'requested',
  `appointment_date` date DEFAULT NULL,
  `start_time` time DEFAULT NULL,
  `follow_up_date` date DEFAULT NULL,
  `date_requested` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`appointment_id`),
  KEY `idx_appt_status_date` (`status`,`appointment_date`),
  KEY `idx_appt_student_status` (`student_id`,`status`),
  CONSTRAINT `appointments_ibfk_1` FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`) ON DELETE CASCADE,
  CONSTRAINT `appointments_ibfk_2` FOREIGN KEY (`counselor_id`) REFERENCES `users` (`user_id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `appointments` (`appointment_id`, `student_id`, `counselor_id`, `concern_type`, `student_message`, `status`, `appointment_date`, `start_time`, `follow_up_date`, `date_requested`) VALUES
(1,1,1,'academic','Nahirapan ako sa Calculus II at Ethicals. Pwede ba magpa-advice?','completed','2025-10-15','09:00:00','2025-10-22','2025-10-10 08:30:00'),
(2,2,1,'personal','May problema ako sa pamilya ko na nakakaapekto sa studies ko.','scheduled','2025-11-05','10:30:00',NULL,'2025-10-28 14:10:00'),
(3,3,1,'career','Kailangan ko ng career guidance para sa specialization ko.','requested',NULL,NULL,NULL,'2025-11-01 09:00:00'),
(4,4,1,'mental health','Nakakaranas ako ng anxiety at hirap magpokus sa klase.','scheduled','2025-11-03','13:00:00','2025-11-10','2025-10-30 16:45:00'),
(5,5,1,'financial','Nahihirapan akong magbayad ng tuition at aasahan ko ang scholarship application.','completed','2025-10-20','11:00:00',NULL,'2025-10-15 10:20:00'),
(6,6,1,'other','Nais kong magtanong tungkol sa club activities sa campus.','cancelled','2025-11-02','08:00:00',NULL,'2025-10-25 11:15:00'),
(7,1,1,'academic','Follow-up sa previous appointment tungkol sa study habits.','no-show','2025-10-29','14:00:00',NULL,'2025-10-24 09:40:00'),
(8,2,1,'mental health','Need someone to talk to about stress from part-time job.','requested',NULL,NULL,NULL,'2025-11-02 15:05:00');

--
-- Table structure for table `session_notes`
--

DROP TABLE IF EXISTS `session_notes`;
CREATE TABLE `session_notes` (
  `note_id` int NOT NULL AUTO_INCREMENT,
  `appointment_id` int NOT NULL,
  `notes` text NOT NULL,
  `concern_level` enum('stable','monitoring','serious') NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`note_id`),
  UNIQUE KEY `appointment_id` (`appointment_id`),
  CONSTRAINT `session_notes_ibfk_1` FOREIGN KEY (`appointment_id`) REFERENCES `appointments` (`appointment_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `session_notes` (`note_id`, `appointment_id`, `notes`, `concern_level`, `created_at`) VALUES
(1,1,'Dr. Santos discussed time management strategies and recommended tutoring for Calculus II. Student agreed to weekly check-ins.','stable','2025-10-15 09:45:00'),
(2,4,'Student expressed persistent anxiety symptoms. Encouraged to seek continued counseling and notified guardian per protocol.','monitoring','2025-11-03 13:40:00'),
(3,5,'Reviewed scholarship requirements and financial aid options. Student will submit documents by end of month.','stable','2025-10-20 11:30:00');

--
-- Table structure for table `referrals`
--

DROP TABLE IF EXISTS `referrals`;
CREATE TABLE `referrals` (
  `referral_id` int NOT NULL AUTO_INCREMENT,
  `student_id` int NOT NULL,
  `faculty_id` int NOT NULL,
  `reasons` text NOT NULL,
  `urgency` enum('routine','urgent') NOT NULL DEFAULT 'routine',
  `comment` text,
  `status` enum('pending','acknowledged','closed') NOT NULL DEFAULT 'pending',
  `school_year` char(9) NOT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`referral_id`),
  KEY `idx_ref_student_sy_status` (`student_id`,`school_year`,`status`),
  KEY `idx_ref_faculty` (`faculty_id`),
  CONSTRAINT `referrals_ibfk_1` FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`) ON DELETE CASCADE,
  CONSTRAINT `referrals_ibfk_2` FOREIGN KEY (`faculty_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `referrals` (`referral_id`, `student_id`, `faculty_id`, `reasons`, `urgency`, `comment`, `status`, `school_year`, `created_at`) VALUES
(1,1,2,'Consistent academic difficulty in major subjects; requested faculty monitoring.','routine','Please coordinate with subject instructors.','acknowledged','2025-2026','2025-10-16 09:00:00'),
(2,4,3,'Student showed signs of distress; referred for academic accommodation review.','urgent','Needs prompt attention before midterms.','pending','2025-2026','2025-11-04 10:00:00'),
(3,3,2,'Career exploration; referred to guidance office for specialization advising.','routine',NULL,'closed','2025-2026','2025-09-20 13:30:00');

--
-- Table structure for table `concern_reports`
--

DROP TABLE IF EXISTS `concern_reports`;
CREATE TABLE `concern_reports` (
  `report_id` int NOT NULL AUTO_INCREMENT,
  `concern_type` enum('bullying','harassment','mental health','academic pressure','safety','other') NOT NULL,
  `description` text NOT NULL,
  `subject_student_id` int DEFAULT NULL,
  `is_confirmed` tinyint(1) NOT NULL DEFAULT 0,
  `status` enum('new','reviewed','resolved') NOT NULL DEFAULT 'new',
  `date_submitted` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`report_id`),
  KEY `idx_report_student_confirmed` (`subject_student_id`,`is_confirmed`),
  KEY `idx_report_status` (`status`),
  CONSTRAINT `concern_reports_ibfk_1` FOREIGN KEY (`subject_student_id`) REFERENCES `students` (`student_id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `concern_reports` (`report_id`, `concern_type`, `description`, `subject_student_id`, `is_confirmed`, `status`, `date_submitted`) VALUES
(1,'bullying','May nakakita na paulit-ulit na pakikibully kay Student 4 sa locker area.',4,1,'reviewed','2025-10-05 07:30:00'),
(2,'academic pressure','Isang study group leader na nagre-report ng sobrang stress ng member nila sa finals.',NULL,0,'new','2025-11-01 14:00:00'),
(3,'mental health','Anonymous report about a student who often isolates themselves.',6,0,'new','2025-10-28 08:15:00');

--
-- Table structure for table `risk_rules`
--

DROP TABLE IF EXISTS `risk_rules`;
CREATE TABLE `risk_rules` (
  `rule_id` int NOT NULL AUTO_INCREMENT,
  `indicator_name` varchar(50) NOT NULL,
  `points` tinyint unsigned NOT NULL,
  PRIMARY KEY (`rule_id`),
  UNIQUE KEY `indicator_name` (`indicator_name`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `risk_rules` (`rule_id`, `indicator_name`, `points`) VALUES
(1,'referral',5),(2,'multipleReferral',15),(3,'urgent',5),(4,'missed',15),
(5,'concern',10),(6,'monitoring',5),(7,'serious',15);

--
-- Table structure for table `risk_scores`
--

DROP TABLE IF EXISTS `risk_scores`;
CREATE TABLE `risk_scores` (
  `score_id` int NOT NULL AUTO_INCREMENT,
  `student_id` int NOT NULL,
  `school_year` char(9) NOT NULL,
  `total_score` tinyint unsigned NOT NULL,
  `risk_level` enum('green','yellow','red') NOT NULL,
  `risk_indicators` text NOT NULL,
  `date_computed` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`score_id`),
  UNIQUE KEY `student_school_year` (`student_id`,`school_year`),
  CONSTRAINT `risk_scores_ibfk_1` FOREIGN KEY (`student_id`) REFERENCES `students` (`student_id`) ON DELETE CASCADE,
  CONSTRAINT `ck_risk_level_matches_score` CHECK ((((`risk_level` = 'green') and (`total_score` < 30)) or ((`risk_level` = 'yellow') and (`total_score` >= 30) and (`total_score` < 60)) or ((`risk_level` = 'red') and (`total_score` >= 60))))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `risk_scores` (`score_id`, `student_id`, `school_year`, `total_score`, `risk_level`, `risk_indicators`, `date_computed`) VALUES
(1,1,'2025-2026',10,'green','referral(5),monitoring(5)','2025-11-15 06:00:00'),
(2,4,'2025-2026',35,'yellow','concern(10),monitoring(5),urgent(5),missed(15)','2025-11-15 06:00:00'),
(3,6,'2025-2026',65,'red','concern(10),urgent(5),missed(15),serious(15),multipleReferral(15)','2025-11-15 06:00:00');

--
-- Table structure for table `notifications`
--

DROP TABLE IF EXISTS `notifications`;
CREATE TABLE `notifications` (
  `notification_id` int NOT NULL AUTO_INCREMENT,
  `user_id` int NOT NULL,
  `message` varchar(500) NOT NULL,
  `is_read` tinyint(1) NOT NULL DEFAULT 0,
  `email_sent` tinyint(1) NOT NULL DEFAULT 0,
  `email_sent_at` timestamp NULL DEFAULT NULL,
  `created_at` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`notification_id`),
  KEY `idx_notif_user_read` (`user_id`,`is_read`),
  CONSTRAINT `notifications_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `notifications` (`notification_id`, `user_id`, `message`, `is_read`, `email_sent`, `email_sent_at`, `created_at`) VALUES
(1,1,'New appointment request from Juan Dela Cruz (academic).',0,1,'2025-11-01 09:01:00','2025-11-01 09:00:00'),
(2,1,'New referral from Ana Reyes requires your review.',0,0,NULL,'2025-11-04 10:01:00'),
(3,4,'Your appointment on Nov 3 has been scheduled. See you then!',1,1,'2025-10-30 16:46:00','2025-10-30 16:45:00');

--
-- Table structure for table `audit_logs`
--

DROP TABLE IF EXISTS `audit_logs`;
CREATE TABLE `audit_logs` (
  `log_id` int NOT NULL AUTO_INCREMENT,
  `user_id` int DEFAULT NULL,
  `action` varchar(150) NOT NULL,
  `record_id` varchar(50) DEFAULT NULL,
  `timestamp` timestamp NOT NULL DEFAULT CURRENT_TIMESTAMP,
  PRIMARY KEY (`log_id`),
  KEY `user_id` (`user_id`),
  CONSTRAINT `audit_logs_ibfk_1` FOREIGN KEY (`user_id`) REFERENCES `users` (`user_id`) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

INSERT INTO `audit_logs` (`log_id`, `user_id`, `action`, `record_id`, `timestamp`) VALUES
(1,1,'CREATE appointment','1','2025-10-10 08:35:00'),
(2,1,'UPDATE appointment status','1','2025-10-15 09:00:00'),
(3,2,'CREATE referral','1','2025-10-16 09:05:00'),
(4,NULL,'LOGIN',NULL,'2025-11-01 08:00:00');
