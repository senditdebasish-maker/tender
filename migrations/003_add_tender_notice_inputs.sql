-- Run once against an existing TenderDesk database to add the red-highlighted notice fields.
ALTER TABLE tender_notices
  ADD COLUMN nit_number VARCHAR(80) NOT NULL DEFAULT '' AFTER scope,
  ADD COLUMN nit_date DATE NULL AFTER nit_number,
  ADD COLUMN sale_start_date DATE NULL AFTER nit_date,
  ADD COLUMN sale_start_time TIME NULL AFTER sale_start_date,
  ADD COLUMN drop_deadline DATE NULL AFTER sale_start_time,
  ADD COLUMN drop_deadline_time TIME NULL AFTER drop_deadline,
  ADD COLUMN opening_date DATE NULL AFTER drop_deadline_time,
  ADD COLUMN opening_time TIME NULL AFTER opening_date,
  ADD COLUMN memo_number VARCHAR(80) NOT NULL DEFAULT '' AFTER opening_time,
  ADD COLUMN memo_date DATE NULL AFTER memo_number;
