-- ============================================================
-- POLICE MDT — Full database install (ESX compatible)
-- Run this once in your MySQL database (HeidiSQL / phpMyAdmin)
-- ============================================================

-- ── CORE (existing) ─────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `mdt_reports` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `title` VARCHAR(150) NOT NULL DEFAULT 'Untitled Report',
    `report_type` VARCHAR(60) NOT NULL DEFAULT 'Incident Report',
    `officer` VARCHAR(100) NOT NULL,
    `subject` VARCHAR(100) NOT NULL DEFAULT 'N/A',
    `details` LONGTEXT NOT NULL,
    `involved_officers` TEXT NOT NULL DEFAULT '[]',
    `involved_citizens` TEXT NOT NULL DEFAULT '[]',
    `involved_vehicles` TEXT NOT NULL DEFAULT '[]',
    `involved_weapons` TEXT NOT NULL DEFAULT '[]',
    `evidence` TEXT NOT NULL DEFAULT '[]',
    `status` VARCHAR(20) NOT NULL DEFAULT 'OPEN',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `mdt_bolos` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `title` VARCHAR(150) NOT NULL DEFAULT '',
    `bolo_type` VARCHAR(20) NOT NULL DEFAULT 'person',
    `subject_name` VARCHAR(100) NOT NULL DEFAULT '',
    `citizen_id` VARCHAR(60) NOT NULL DEFAULT '',
    `description` TEXT NOT NULL,
    `last_seen` VARCHAR(200) NOT NULL DEFAULT '',
    `plate` VARCHAR(20) NOT NULL DEFAULT '',
    `image_url` VARCHAR(255) NOT NULL DEFAULT '',
    `priority` VARCHAR(20) NOT NULL DEFAULT 'Medium',
    `is_dangerous` TINYINT(1) NOT NULL DEFAULT 0,
    `is_armed` TINYINT(1) NOT NULL DEFAULT 0,
    `expire_at` DATETIME NULL DEFAULT NULL,
    `issued_by` VARCHAR(100) NOT NULL,
    `status` VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `mdt_warrants` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `subject_id` VARCHAR(60) NOT NULL,
    `subject_name` VARCHAR(100) NOT NULL,
    `charge` TEXT NOT NULL,
    `description` TEXT NOT NULL DEFAULT '',
    `priority` VARCHAR(20) NOT NULL DEFAULT 'Medium',
    `issued_by` VARCHAR(100) NOT NULL,
    `status` VARCHAR(20) NOT NULL DEFAULT 'ACTIVE',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `mdt_evidence` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `locker_number` INT NOT NULL,
    `title` VARCHAR(150) NOT NULL DEFAULT '',
    `evidence_type` VARCHAR(60) NOT NULL DEFAULT 'Physical Item',
    `location` VARCHAR(200) NOT NULL DEFAULT '',
    `status` VARCHAR(30) NOT NULL DEFAULT 'DEPOSITED',
    `perpetrator` VARCHAR(100) NOT NULL,
    `officer` VARCHAR(100) NOT NULL,
    `notes` TEXT NOT NULL DEFAULT '',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY `locker_number` (`locker_number`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `mdt_dispatch_calls` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `call_type` VARCHAR(50) NOT NULL,
    `location` VARCHAR(100) NOT NULL,
    `location_x` FLOAT NOT NULL DEFAULT 0,
    `location_y` FLOAT NOT NULL DEFAULT 0,
    `location_z` FLOAT NOT NULL DEFAULT 0,
    `priority` VARCHAR(20) NOT NULL DEFAULT 'Code 2',
    `status` VARCHAR(20) NOT NULL DEFAULT 'Pending',
    `assigned_unit` VARCHAR(100) DEFAULT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `mdt_officer_assignments` (
    `identifier` VARCHAR(60) NOT NULL PRIMARY KEY,
    `assignment` VARCHAR(50) NOT NULL DEFAULT 'Unassigned'
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `mdt_portraits` (
    `identifier` VARCHAR(60) NOT NULL PRIMARY KEY,
    `portrait_data` LONGTEXT NOT NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `mdt_citizen_notes` (
    `identifier` VARCHAR(60) NOT NULL PRIMARY KEY,
    `notes` TEXT NOT NULL DEFAULT '',
    `updated_by` VARCHAR(100) NOT NULL DEFAULT '',
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `mdt_cameras` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(60) NOT NULL DEFAULT 'Unnamed Camera',
    `pos_x` FLOAT NOT NULL,
    `pos_y` FLOAT NOT NULL,
    `pos_z` FLOAT NOT NULL,
    `heading` FLOAT NOT NULL DEFAULT 0,
    `placed_by` VARCHAR(100) NOT NULL DEFAULT 'Unknown',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── INCIDENTS ───────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `mdt_incidents` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `title` VARCHAR(200) NOT NULL,
    `description` LONGTEXT NOT NULL,
    `status` VARCHAR(20) NOT NULL DEFAULT 'OPEN',
    `tags` TEXT NOT NULL DEFAULT '[]',
    `expire_at` DATETIME NULL DEFAULT NULL,
    `author_identifier` VARCHAR(60) NOT NULL,
    `author_name` VARCHAR(100) NOT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `mdt_incident_citizens` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `incident_id` INT NOT NULL,
    `citizen_identifier` VARCHAR(60) NOT NULL,
    `citizen_name` VARCHAR(100) NOT NULL,
    INDEX `idx_incident` (`incident_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `mdt_incident_vehicles` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `incident_id` INT NOT NULL,
    `plate` VARCHAR(20) NOT NULL,
    INDEX `idx_incident` (`incident_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── CHARGES DATABASE ────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `mdt_charge_categories` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `name` VARCHAR(100) NOT NULL UNIQUE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `mdt_charges` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `category_id` INT NOT NULL,
    `title` VARCHAR(150) NOT NULL,
    `classification` VARCHAR(30) NOT NULL DEFAULT 'Misdemeanor',
    `fine_min` INT NOT NULL DEFAULT 0,
    `fine_max` INT NOT NULL DEFAULT 0,
    `sentence_min` INT NOT NULL DEFAULT 0,
    `sentence_max` INT NOT NULL DEFAULT 0,
    INDEX `idx_category` (`category_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── JUDGMENTS ───────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `mdt_judgments` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `note` TEXT NOT NULL DEFAULT '',
    `total_fine` INT NOT NULL DEFAULT 0,
    `total_sentence` INT NOT NULL DEFAULT 0,
    `issued_by` VARCHAR(100) NOT NULL,
    `issued_by_identifier` VARCHAR(60) NOT NULL DEFAULT '',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `mdt_judgment_citizens` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `judgment_id` INT NOT NULL,
    `citizen_identifier` VARCHAR(60) NOT NULL,
    `citizen_name` VARCHAR(100) NOT NULL,
    INDEX `idx_judgment` (`judgment_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `mdt_judgment_charges` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `judgment_id` INT NOT NULL,
    `charge_title` VARCHAR(150) NOT NULL,
    `fine` INT NOT NULL DEFAULT 0,
    `sentence` INT NOT NULL DEFAULT 0,
    INDEX `idx_judgment` (`judgment_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── DASHBOARD ───────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `mdt_bulletins` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `title` VARCHAR(150) NOT NULL,
    `content` TEXT NOT NULL,
    `author_name` VARCHAR(100) NOT NULL,
    `author_identifier` VARCHAR(60) NOT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `mdt_chat` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `author_identifier` VARCHAR(60) NOT NULL,
    `author_name` VARCHAR(100) NOT NULL,
    `message` TEXT NOT NULL,
    `image_url` VARCHAR(255) NOT NULL DEFAULT '',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── NOTES (citizens / vehicles) ─────────────────────────────
CREATE TABLE IF NOT EXISTS `mdt_notes` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `target_type` ENUM('citizen','vehicle') NOT NULL,
    `target_id` VARCHAR(60) NOT NULL,
    `title` VARCHAR(150) NOT NULL DEFAULT 'Note',
    `content` TEXT NOT NULL,
    `important` TINYINT(1) NOT NULL DEFAULT 0,
    `expire_at` DATETIME NULL DEFAULT NULL,
    `author_name` VARCHAR(100) NOT NULL,
    `author_identifier` VARCHAR(60) NOT NULL,
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP,
    INDEX `idx_target` (`target_type`, `target_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── OFFICER META / EMPLOYEES ────────────────────────────────
CREATE TABLE IF NOT EXISTS `mdt_officer_meta` (
    `identifier` VARCHAR(60) NOT NULL PRIMARY KEY,
    `callsign` VARCHAR(30) NOT NULL DEFAULT '',
    `status_code` VARCHAR(30) NOT NULL DEFAULT 'STATUS 1',
    `on_duty` TINYINT(1) NOT NULL DEFAULT 1,
    `modified_by` VARCHAR(100) NOT NULL DEFAULT '',
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── PERMISSIONS ─────────────────────────────────────────────
CREATE TABLE IF NOT EXISTS `mdt_permissions` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `job` VARCHAR(50) NOT NULL,
    `grade` INT NOT NULL DEFAULT 0,
    `grade_label` VARCHAR(60) NOT NULL DEFAULT '',
    `permissions` LONGTEXT NOT NULL,
    `modified_by` VARCHAR(100) NOT NULL DEFAULT '',
    `updated_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    UNIQUE KEY `job_grade` (`job`, `grade`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── POLICE GARAGE FLEET ─────────────────────────────────────
CREATE TABLE IF NOT EXISTS `mdt_garage_fleet` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `model` VARCHAR(60) NOT NULL,
    `label` VARCHAR(100) NOT NULL,
    `plate` VARCHAR(12) NOT NULL UNIQUE,
    `job` VARCHAR(50) NOT NULL DEFAULT 'police',
    `min_grade` INT NOT NULL DEFAULT 0,
    `fuel` INT NOT NULL DEFAULT 100,
    `engine` INT NOT NULL DEFAULT 1000,
    `body` INT NOT NULL DEFAULT 1000,
    `status` VARCHAR(30) NOT NULL DEFAULT 'IN_GARAGE',
    `stored` TINYINT(1) NOT NULL DEFAULT 1,
    `permissions` TEXT NOT NULL DEFAULT '[]',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── APPLICATIONS & LOGS ─────────────────────────────────────
CREATE TABLE IF NOT EXISTS `mdt_applications` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `applicant_identifier` VARCHAR(60) NOT NULL,
    `applicant_name` VARCHAR(100) NOT NULL,
    `content` TEXT NOT NULL,
    `status` VARCHAR(30) NOT NULL DEFAULT 'PENDING',
    `reviewed_by` VARCHAR(100) NOT NULL DEFAULT '',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `mdt_logs` (
    `id` INT AUTO_INCREMENT PRIMARY KEY,
    `action` VARCHAR(100) NOT NULL,
    `officer_name` VARCHAR(100) NOT NULL,
    `officer_identifier` VARCHAR(60) NOT NULL DEFAULT '',
    `details` TEXT NOT NULL DEFAULT '',
    `created_at` TIMESTAMP NOT NULL DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- ── DEFAULT CHARGE DATA (optional seed) ─────────────────────
INSERT IGNORE INTO `mdt_charge_categories` (`id`, `name`) VALUES
(1, 'Robberies'),
(2, 'Traffic'),
(3, 'Violent Crimes'),
(4, 'Drug Offenses');

INSERT IGNORE INTO `mdt_charges` (`category_id`, `title`, `classification`, `fine_min`, `fine_max`, `sentence_min`, `sentence_max`) VALUES
(1, 'Fleeca Robbery', 'Misdemeanor', 100, 10000, 10, 50),
(1, 'Bank Robbery', 'Felony', 5000, 50000, 30, 120),
(2, 'Speeding', 'Infraction', 100, 500, 0, 0),
(2, 'Reckless Driving', 'Misdemeanor', 500, 2000, 0, 10),
(3, 'Assault', 'Misdemeanor', 500, 5000, 5, 30),
(4, 'Possession of Marijuana', 'Misdemeanor', 200, 2000, 0, 15);
