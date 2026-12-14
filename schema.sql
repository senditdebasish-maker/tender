CREATE DATABASE IF NOT EXISTS tenderdesk CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE tenderdesk;
CREATE TABLE IF NOT EXISTS users (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 name VARCHAR(120) NOT NULL,
 email VARCHAR(190) NOT NULL UNIQUE,
 password_hash VARCHAR(255) NOT NULL,
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS master_works (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 work_id VARCHAR(80) NOT NULL,
 description TEXT NOT NULL,
 client VARCHAR(190) NOT NULL DEFAULT '',
 contract_value VARCHAR(100) NOT NULL DEFAULT '',
 status VARCHAR(50) NOT NULL DEFAULT 'Completed',
 source_file VARCHAR(255) NOT NULL DEFAULT '',
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 INDEX(work_id)
);
CREATE TABLE IF NOT EXISTS pdf_imports (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 source_file VARCHAR(255) NOT NULL DEFAULT '',
 headers_json LONGTEXT NOT NULL,
 rows_json LONGTEXT NOT NULL,
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS tender_notices (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 work_id INT UNSIGNED NOT NULL,
 title VARCHAR(255) NOT NULL,
 authority VARCHAR(190) NOT NULL DEFAULT '',
 estimated_value VARCHAR(100) NOT NULL DEFAULT '',
 deadline DATE NULL,
 scope TEXT,
 nit_number VARCHAR(80) NOT NULL DEFAULT '',
 nit_date DATE NULL,
 sale_start_date DATE NULL,
 sale_start_time TIME NULL,
 drop_deadline DATE NULL,
 drop_deadline_time TIME NULL,
 opening_date DATE NULL,
 opening_time TIME NULL,
 memo_number VARCHAR(80) NOT NULL DEFAULT '',
 memo_date DATE NULL,
 status VARCHAR(40) NOT NULL DEFAULT 'Draft',
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 FOREIGN KEY (work_id) REFERENCES master_works(id) ON DELETE CASCADE
);
CREATE TABLE IF NOT EXISTS tender_notice_works (
 notice_id INT UNSIGNED NOT NULL,
 work_id INT UNSIGNED NOT NULL,
 site_details TEXT,
 source_of_fund VARCHAR(255) NOT NULL DEFAULT '',
 tendered_amount VARCHAR(100) NOT NULL DEFAULT '',
 earnest_money VARCHAR(100) NOT NULL DEFAULT '',
 required_credential TEXT,
 completion_period VARCHAR(100) NOT NULL DEFAULT '',
 PRIMARY KEY (notice_id, work_id),
 FOREIGN KEY (notice_id) REFERENCES tender_notices(id) ON DELETE CASCADE,
 FOREIGN KEY (work_id) REFERENCES master_works(id) ON DELETE CASCADE
);
CREATE TABLE IF NOT EXISTS tender_notice_participants (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 notice_id INT UNSIGNED NOT NULL,
 work_id INT UNSIGNED NOT NULL,
 participant_name VARCHAR(255) NOT NULL,
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 INDEX idx_notice_work (notice_id, work_id),
 FOREIGN KEY (notice_id) REFERENCES tender_notices(id) ON DELETE CASCADE,
 FOREIGN KEY (notice_id, work_id) REFERENCES tender_notice_works(notice_id, work_id) ON DELETE CASCADE
);
INSERT IGNORE INTO users(name,email,password_hash) VALUES ('Arjun Mukherjee','demo@tenderdesk.in','$2b$12$VzPcyE01hw9Y.IC76aZPQepTIiNlDE4JbzR0oqzV.uMv0vLOGRmx.');
