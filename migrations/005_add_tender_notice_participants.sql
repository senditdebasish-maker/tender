CREATE TABLE IF NOT EXISTS tender_notice_participants (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  notice_id INT UNSIGNED NOT NULL,
  work_id INT UNSIGNED NOT NULL,
  participant_name VARCHAR(255) NOT NULL,
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  INDEX idx_notice_work (notice_id, work_id),
  CONSTRAINT fk_tnp_notice FOREIGN KEY (notice_id) REFERENCES tender_notices(id) ON DELETE CASCADE,
  CONSTRAINT fk_tnp_notice_work FOREIGN KEY (notice_id, work_id) REFERENCES tender_notice_works(notice_id, work_id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
