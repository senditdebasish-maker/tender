CREATE TABLE IF NOT EXISTS tender_financial_bids (
  notice_id INT UNSIGNED NOT NULL,
  work_id INT UNSIGNED NOT NULL,
  agency_id INT UNSIGNED NOT NULL,
  quoted_amount DECIMAL(15,2) NOT NULL,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
  PRIMARY KEY (notice_id, work_id, agency_id),
  CONSTRAINT fk_tfb_work FOREIGN KEY (notice_id, work_id) REFERENCES tender_notice_works(notice_id, work_id) ON DELETE CASCADE,
  CONSTRAINT fk_tfb_agency FOREIGN KEY (agency_id) REFERENCES agencies(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
