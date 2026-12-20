-- Repair legacy databases that are missing the technical status column.
-- The runtime endpoint also checks and adds this column automatically.
ALTER TABLE tender_notice_works
  ADD COLUMN technical_status VARCHAR(20) NOT NULL DEFAULT 'Pending';
