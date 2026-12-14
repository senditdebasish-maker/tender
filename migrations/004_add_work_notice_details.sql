-- Run once after migration 003 to store per-work Annexure-A notice details.
ALTER TABLE tender_notice_works
  ADD COLUMN site_details TEXT NULL AFTER work_id,
  ADD COLUMN source_of_fund VARCHAR(255) NOT NULL DEFAULT '' AFTER site_details,
  ADD COLUMN tendered_amount VARCHAR(100) NOT NULL DEFAULT '' AFTER source_of_fund,
  ADD COLUMN earnest_money VARCHAR(100) NOT NULL DEFAULT '' AFTER tendered_amount,
  ADD COLUMN required_credential TEXT NULL AFTER earnest_money,
  ADD COLUMN completion_period VARCHAR(100) NOT NULL DEFAULT '' AFTER required_credential;
