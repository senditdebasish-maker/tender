ALTER TABLE tender_financial_bids
  ADD COLUMN quoted_percentage DECIMAL(8,3) NULL,
  ADD COLUMN quote_sign CHAR(1) NOT NULL DEFAULT '-';
