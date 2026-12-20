ALTER TABLE tender_notice_works
  ADD COLUMN aoc_status VARCHAR(20) NOT NULL DEFAULT 'Pending',
  ADD COLUMN aoc_doc_file VARCHAR(255) NOT NULL DEFAULT '';
