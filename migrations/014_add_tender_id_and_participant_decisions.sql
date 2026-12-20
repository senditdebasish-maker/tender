ALTER TABLE tender_notice_works
  ADD COLUMN tender_id VARCHAR(100) NOT NULL DEFAULT '';

ALTER TABLE tender_notice_participants
  ADD COLUMN decision_status VARCHAR(20) NOT NULL DEFAULT 'Pending',
  ADD COLUMN rejection_reason TEXT NULL,
  ADD COLUMN document_file VARCHAR(255) NOT NULL DEFAULT '';
