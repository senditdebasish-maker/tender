CREATE TABLE IF NOT EXISTS tender_notice_work_documents (
 id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
 notice_id INT UNSIGNED NOT NULL,
 work_id INT UNSIGNED NOT NULL,
 slot_no TINYINT UNSIGNED NOT NULL,
 document_type VARCHAR(40) NOT NULL,
 custom_name VARCHAR(120) NOT NULL,
 original_name VARCHAR(255) NOT NULL,
 stored_name VARCHAR(255) NOT NULL,
 created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
 UNIQUE KEY uq_notice_work_doc_slot (notice_id, work_id, slot_no),
 FOREIGN KEY (notice_id) REFERENCES tender_notices(id) ON DELETE CASCADE,
 FOREIGN KEY (work_id) REFERENCES master_works(id) ON DELETE CASCADE
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
