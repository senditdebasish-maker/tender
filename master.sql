-- TenderDesk database upgrade / master SQL
-- Run this in phpMyAdmin against the same database selected in config.php.
-- Safe to run more than once: each column is added only when it is missing.
USE tenderdesk;

SET @db_name = DATABASE();

-- Create the financial bids table when this installation has not created it yet.
CREATE TABLE IF NOT EXISTS tender_financial_bids (
  notice_id INT UNSIGNED NOT NULL,
  work_id INT UNSIGNED NOT NULL,
  agency_id INT UNSIGNED NOT NULL,
  quoted_amount DECIMAL(15,2) NOT NULL,
  quoted_percentage DECIMAL(8,3) NULL,
  quote_sign CHAR(1) NOT NULL DEFAULT '-',
  bid_file VARCHAR(255) NOT NULL DEFAULT '',
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (notice_id, work_id, agency_id),
  CONSTRAINT fk_tfb_work FOREIGN KEY (notice_id, work_id) REFERENCES tender_notice_works(notice_id, work_id) ON DELETE CASCADE,
  CONSTRAINT fk_tfb_agency FOREIGN KEY (agency_id) REFERENCES agencies(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

-- Per-work technical and financial status/document fields
SET @sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db_name AND TABLE_NAME='tender_notice_works' AND COLUMN_NAME='site_details')=0, 'ALTER TABLE tender_notice_works ADD COLUMN site_details TEXT NULL', 'SELECT 1'); PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db_name AND TABLE_NAME='tender_notice_works' AND COLUMN_NAME='source_of_fund')=0, "ALTER TABLE tender_notice_works ADD COLUMN source_of_fund VARCHAR(255) NOT NULL DEFAULT ''", 'SELECT 1'); PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db_name AND TABLE_NAME='tender_notice_works' AND COLUMN_NAME='tendered_amount')=0, "ALTER TABLE tender_notice_works ADD COLUMN tendered_amount VARCHAR(100) NOT NULL DEFAULT ''", 'SELECT 1'); PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db_name AND TABLE_NAME='tender_notice_works' AND COLUMN_NAME='earnest_money')=0, "ALTER TABLE tender_notice_works ADD COLUMN earnest_money VARCHAR(100) NOT NULL DEFAULT ''", 'SELECT 1'); PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db_name AND TABLE_NAME='tender_notice_works' AND COLUMN_NAME='required_credential')=0, 'ALTER TABLE tender_notice_works ADD COLUMN required_credential TEXT NULL', 'SELECT 1'); PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db_name AND TABLE_NAME='tender_notice_works' AND COLUMN_NAME='completion_period')=0, "ALTER TABLE tender_notice_works ADD COLUMN completion_period VARCHAR(100) NOT NULL DEFAULT ''", 'SELECT 1'); PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db_name AND TABLE_NAME='tender_notice_works' AND COLUMN_NAME='technical_status')=0, "ALTER TABLE tender_notice_works ADD COLUMN technical_status VARCHAR(20) NOT NULL DEFAULT 'Pending'", 'SELECT 1'); PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db_name AND TABLE_NAME='tender_notice_works' AND COLUMN_NAME='technical_doc_file')=0, "ALTER TABLE tender_notice_works ADD COLUMN technical_doc_file VARCHAR(255) NOT NULL DEFAULT ''", 'SELECT 1'); PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db_name AND TABLE_NAME='tender_notice_works' AND COLUMN_NAME='financial_status')=0, "ALTER TABLE tender_notice_works ADD COLUMN financial_status VARCHAR(20) NOT NULL DEFAULT 'Pending'", 'SELECT 1'); PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db_name AND TABLE_NAME='tender_notice_works' AND COLUMN_NAME='financial_doc_file')=0, "ALTER TABLE tender_notice_works ADD COLUMN financial_doc_file VARCHAR(255) NOT NULL DEFAULT ''", 'SELECT 1'); PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- AOC generation status and saved award document
SET @sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db_name AND TABLE_NAME='tender_notice_works' AND COLUMN_NAME='aoc_status')=0, "ALTER TABLE tender_notice_works ADD COLUMN aoc_status VARCHAR(20) NOT NULL DEFAULT 'Pending'", 'SELECT 1'); PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db_name AND TABLE_NAME='tender_notice_works' AND COLUMN_NAME='aoc_doc_file')=0, "ALTER TABLE tender_notice_works ADD COLUMN aoc_doc_file VARCHAR(255) NOT NULL DEFAULT ''", 'SELECT 1'); PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- Tender ID and participant screening fields for the technical opening workflow
SET @sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db_name AND TABLE_NAME='tender_notice_works' AND COLUMN_NAME='tender_id')=0, "ALTER TABLE tender_notice_works ADD COLUMN tender_id VARCHAR(100) NULL DEFAULT NULL", 'SELECT 1'); PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
-- Empty IDs must be NULL so the global unique key permits many unassigned works.
ALTER TABLE tender_notice_works MODIFY COLUMN tender_id VARCHAR(100) NULL DEFAULT NULL;
UPDATE tender_notice_works SET tender_id=NULL WHERE TRIM(COALESCE(tender_id,''))='';
SELECT tender_id,COUNT(*) AS duplicate_count FROM tender_notice_works WHERE tender_id IS NOT NULL GROUP BY tender_id HAVING COUNT(*)>1;
SET @dupe_count=(SELECT COUNT(*) FROM (SELECT tender_id FROM tender_notice_works WHERE tender_id IS NOT NULL GROUP BY tender_id HAVING COUNT(*)>1) AS dupes);
SET @index_count=(SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=@db_name AND TABLE_NAME='tender_notice_works' AND INDEX_NAME='uq_tender_id_global');
SET @sql=IF(@index_count=0 AND @dupe_count=0,'ALTER TABLE tender_notice_works ADD UNIQUE KEY uq_tender_id_global (tender_id)','SELECT ''Skipped unique Tender ID index: resolve the duplicate IDs listed above, then rerun master.sql.'' AS notice'); PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SET @sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db_name AND TABLE_NAME='tender_notice_participants' AND COLUMN_NAME='decision_status')=0, "ALTER TABLE tender_notice_participants ADD COLUMN decision_status VARCHAR(20) NOT NULL DEFAULT 'Pending'", 'SELECT 1'); PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db_name AND TABLE_NAME='tender_notice_participants' AND COLUMN_NAME='rejection_reason')=0, 'ALTER TABLE tender_notice_participants ADD COLUMN rejection_reason TEXT NULL', 'SELECT 1'); PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db_name AND TABLE_NAME='tender_notice_participants' AND COLUMN_NAME='document_file')=0, "ALTER TABLE tender_notice_participants ADD COLUMN document_file VARCHAR(255) NOT NULL DEFAULT ''", 'SELECT 1'); PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

-- Financial quote fields and bidder document attachment
SET @sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db_name AND TABLE_NAME='tender_financial_bids' AND COLUMN_NAME='quoted_percentage')=0, 'ALTER TABLE tender_financial_bids ADD COLUMN quoted_percentage DECIMAL(8,3) NULL', 'SELECT 1'); PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db_name AND TABLE_NAME='tender_financial_bids' AND COLUMN_NAME='quote_sign')=0, "ALTER TABLE tender_financial_bids ADD COLUMN quote_sign CHAR(1) NOT NULL DEFAULT '-'", 'SELECT 1'); PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db_name AND TABLE_NAME='tender_financial_bids' AND COLUMN_NAME='bid_file')=0, "ALTER TABLE tender_financial_bids ADD COLUMN bid_file VARCHAR(255) NOT NULL DEFAULT ''", 'SELECT 1'); PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db_name AND TABLE_NAME='tender_financial_bids' AND COLUMN_NAME='financial_decision')=0, "ALTER TABLE tender_financial_bids ADD COLUMN financial_decision VARCHAR(20) NOT NULL DEFAULT 'Pending'", 'SELECT 1'); PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db_name AND TABLE_NAME='tender_financial_bids' AND COLUMN_NAME='financial_rejection_reason')=0, 'ALTER TABLE tender_financial_bids ADD COLUMN financial_rejection_reason TEXT NULL', 'SELECT 1'); PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SELECT 'TenderDesk master SQL upgrade completed.' AS result;
