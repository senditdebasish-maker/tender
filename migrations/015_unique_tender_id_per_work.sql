-- Tender IDs are global unique keys. NULL represents an unassigned work.
ALTER TABLE tender_notice_works MODIFY COLUMN tender_id VARCHAR(100) NULL DEFAULT NULL;
UPDATE tender_notice_works SET tender_id=NULL WHERE TRIM(COALESCE(tender_id,''))='';

-- Inspect this result first. If any rows are returned, resolve those duplicate IDs.
SELECT tender_id,COUNT(*) AS duplicate_count
FROM tender_notice_works
WHERE tender_id IS NOT NULL
GROUP BY tender_id
HAVING COUNT(*)>1;

-- Add the unique key after confirming the duplicate report is empty.
ALTER TABLE tender_notice_works ADD UNIQUE KEY uq_tender_id_global (tender_id);
