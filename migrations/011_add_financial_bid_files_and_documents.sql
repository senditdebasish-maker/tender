ALTER TABLE tender_financial_bids
  ADD COLUMN bid_file VARCHAR(255) NOT NULL DEFAULT '';

ALTER TABLE tender_notice_works
  ADD COLUMN financial_status VARCHAR(20) NOT NULL DEFAULT 'Pending',
  ADD COLUMN financial_doc_file VARCHAR(255) NOT NULL DEFAULT '';
