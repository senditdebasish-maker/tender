ALTER TABLE tender_financial_bids
  ADD COLUMN financial_decision VARCHAR(20) NOT NULL DEFAULT 'Pending',
  ADD COLUMN financial_rejection_reason TEXT NULL;
