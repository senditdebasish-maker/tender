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
 work_name TEXT NULL,
 site_details TEXT,
 source_of_fund VARCHAR(255) NOT NULL DEFAULT '',
 tendered_amount VARCHAR(100) NOT NULL DEFAULT '',
 earnest_money VARCHAR(100) NOT NULL DEFAULT '',
 required_credential TEXT,
 completion_period VARCHAR(100) NOT NULL DEFAULT '',
 technical_status VARCHAR(20) NOT NULL DEFAULT 'Pending',
 technical_doc_file VARCHAR(255) NOT NULL DEFAULT '',
 financial_status VARCHAR(20) NOT NULL DEFAULT 'Pending',
 financial_doc_file VARCHAR(255) NOT NULL DEFAULT '',
 aoc_status VARCHAR(20) NOT NULL DEFAULT 'Pending',
 aoc_doc_file VARCHAR(255) NOT NULL DEFAULT '',
 tender_id VARCHAR(100) NULL DEFAULT NULL,
 PRIMARY KEY (notice_id, work_id),
 UNIQUE KEY uq_tender_id_global (tender_id),
 FOREIGN KEY (notice_id) REFERENCES tender_notices(id) ON DELETE CASCADE,
 FOREIGN KEY (work_id) REFERENCES master_works(id) ON DELETE CASCADE
);
CREATE TABLE IF NOT EXISTS agencies (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 agency_name VARCHAR(255) NOT NULL,
 proprietor_name VARCHAR(255) NOT NULL DEFAULT '',
 mobile_no VARCHAR(40) NOT NULL DEFAULT '',
 village VARCHAR(150) NOT NULL DEFAULT '',
 post_office VARCHAR(150) NOT NULL DEFAULT '',
 police_station VARCHAR(150) NOT NULL DEFAULT '',
 district VARCHAR(150) NOT NULL DEFAULT '',
 pin_code VARCHAR(20) NOT NULL DEFAULT '',
 pan_no VARCHAR(30) NOT NULL DEFAULT '',
 gst_no VARCHAR(30) NOT NULL DEFAULT '',
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
);
CREATE TABLE IF NOT EXISTS tender_notice_participants (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 notice_id INT UNSIGNED NOT NULL,
 work_id INT UNSIGNED NOT NULL,
 agency_id INT UNSIGNED NULL,
 participant_name VARCHAR(255) NOT NULL DEFAULT '',
 decision_status VARCHAR(20) NOT NULL DEFAULT 'Pending',
 rejection_reason TEXT NULL,
 document_file VARCHAR(255) NOT NULL DEFAULT '',
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 INDEX idx_notice_work (notice_id, work_id),
 FOREIGN KEY (notice_id) REFERENCES tender_notices(id) ON DELETE CASCADE,
 FOREIGN KEY (notice_id, work_id) REFERENCES tender_notice_works(notice_id, work_id) ON DELETE CASCADE
);
CREATE TABLE IF NOT EXISTS tender_financial_bids (
 notice_id INT UNSIGNED NOT NULL,
 work_id INT UNSIGNED NOT NULL,
 agency_id INT UNSIGNED NOT NULL,
 quoted_amount DECIMAL(15,2) NOT NULL,
 quoted_percentage DECIMAL(8,3) NULL,
 quote_sign CHAR(1) NOT NULL DEFAULT '-',
 bid_file VARCHAR(255) NOT NULL DEFAULT '',
 financial_decision VARCHAR(20) NOT NULL DEFAULT 'Pending',
 financial_rejection_reason TEXT NULL,
 updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
 PRIMARY KEY (notice_id, work_id, agency_id),
 FOREIGN KEY (notice_id, work_id) REFERENCES tender_notice_works(notice_id, work_id) ON DELETE CASCADE,
 FOREIGN KEY (agency_id) REFERENCES agencies(id) ON DELETE CASCADE
);
INSERT IGNORE INTO users(name,email,password_hash) VALUES ('Arjun Mukherjee','demo@tenderdesk.in','$2b$12$VzPcyE01hw9Y.IC76aZPQepTIiNlDE4JbzR0oqzV.uMv0vLOGRmx.');

CREATE TABLE IF NOT EXISTS tender_notice_work_documents (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 notice_id INT UNSIGNED NOT NULL,
 work_id INT UNSIGNED NOT NULL,
 slot_no TINYINT UNSIGNED NOT NULL,
 document_type VARCHAR(40) NOT NULL,
 custom_name VARCHAR(120) NOT NULL,
 original_name VARCHAR(255) NOT NULL,
 stored_name VARCHAR(255) NOT NULL,
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 UNIQUE KEY uq_notice_work_doc_slot (notice_id, work_id, slot_no),
 FOREIGN KEY (notice_id) REFERENCES tender_notices(id) ON DELETE CASCADE,
 FOREIGN KEY (work_id) REFERENCES master_works(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
