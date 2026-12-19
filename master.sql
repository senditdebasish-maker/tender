-- TenderDesk database upgrade / master SQL
-- Run this in phpMyAdmin against the same database selected in config.php.
-- Safe to run more than once: each column is added only when it is missing.
USE tenderdesk;

SET @db_name = DATABASE();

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

-- Financial quote fields and bidder document attachment
SET @sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db_name AND TABLE_NAME='tender_financial_bids' AND COLUMN_NAME='quoted_percentage')=0, 'ALTER TABLE tender_financial_bids ADD COLUMN quoted_percentage DECIMAL(8,3) NULL', 'SELECT 1'); PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db_name AND TABLE_NAME='tender_financial_bids' AND COLUMN_NAME='quote_sign')=0, "ALTER TABLE tender_financial_bids ADD COLUMN quote_sign CHAR(1) NOT NULL DEFAULT '-'", 'SELECT 1'); PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;
SET @sql = IF((SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=@db_name AND TABLE_NAME='tender_financial_bids' AND COLUMN_NAME='bid_file')=0, "ALTER TABLE tender_financial_bids ADD COLUMN bid_file VARCHAR(255) NOT NULL DEFAULT ''", 'SELECT 1'); PREPARE stmt FROM @sql; EXECUTE stmt; DEALLOCATE PREPARE stmt;

SELECT 'TenderDesk master SQL upgrade completed.' AS result;
