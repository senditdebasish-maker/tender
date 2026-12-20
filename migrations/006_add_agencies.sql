CREATE TABLE IF NOT EXISTS agencies (
  id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  agency_name VARCHAR(255) NOT NULL,
  proprietor_name VARCHAR(255) NOT NULL DEFAULT '',
  mobile_no VARCHAR(40) NOT NULL DEFAULT '',
  village VARCHAR(150) NOT NULL DEFAULT '',
  post_office VARCHAR(150) NOT NULL DEFAULT '',
  police_station VARCHAR(150) NOT NULL DEFAULT '',
  district VARCHAR(150) NOT NULL DEFAULT '',
  pin_code VARCHAR(20) NOT NULL DEFAULT '',
  pan_no VARCHAR(30) NOT NULL DEFAULT '',
  gst_no VARCHAR(30) NOT NULL DEFAULT '',
  created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
  updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

ALTER TABLE tender_notice_participants
  ADD COLUMN agency_id INT UNSIGNED NULL AFTER work_id;

INSERT INTO agencies (agency_name)
SELECT DISTINCT t.participant_name
FROM tender_notice_participants t
WHERE t.participant_name <> ''
  AND NOT EXISTS (
    SELECT 1 FROM agencies a
    WHERE a.agency_name = t.participant_name AND a.mobile_no = ''
  );

UPDATE tender_notice_participants t
JOIN agencies a ON a.agency_name = t.participant_name AND a.mobile_no = ''
SET t.agency_id = a.id
WHERE t.agency_id IS NULL AND t.participant_name <> '';
