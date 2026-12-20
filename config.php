<?php
// XAMPP defaults: MySQL user root, blank password. Update these for your setup.
define('DB_HOST', getenv('TENDER_DB_HOST') ?: '127.0.0.1');
define('DB_NAME', getenv('TENDER_DB_NAME') ?: 'tenderdesk');
define('DB_USER', getenv('TENDER_DB_USER') ?: 'root');
define('DB_PASS', getenv('TENDER_DB_PASS') ?: '');
session_start();
function db(): PDO {
  static $pdo = null;
  if ($pdo) return $pdo;
  try { $pdo = new PDO('mysql:host='.DB_HOST.';dbname='.DB_NAME.';charset=utf8mb4', DB_USER, DB_PASS, [PDO::ATTR_ERRMODE=>PDO::ERRMODE_EXCEPTION, PDO::ATTR_DEFAULT_FETCH_MODE=>PDO::FETCH_ASSOC]); }
  catch (PDOException $e) { http_response_code(500); die('Database connection failed. Import schema.sql into phpMyAdmin and check config.php.'); }
  try { ensureTenderSchema($pdo); }
  catch (PDOException $e) { error_log('TenderDesk schema update failed: '.$e->getMessage()); http_response_code(500); die('Tender notice database update failed. Check the XAMPP PHP error log and database permissions.'); }
  return $pdo;
}
function ensureTenderSchema(PDO $pdo): void {
  // Keep existing XAMPP databases in sync after app updates (especially multi-work notices).
  $pdo->exec("CREATE TABLE IF NOT EXISTS tender_notice_works (
    notice_id INT UNSIGNED NOT NULL,
    work_id INT UNSIGNED NOT NULL,
    PRIMARY KEY (notice_id, work_id),
    CONSTRAINT fk_tnw_notice FOREIGN KEY (notice_id) REFERENCES tender_notices(id) ON DELETE CASCADE,
    CONSTRAINT fk_tnw_work FOREIGN KEY (work_id) REFERENCES master_works(id) ON DELETE CASCADE
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");
  $pdo->exec("CREATE TABLE IF NOT EXISTS agencies (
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
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");
  $pdo->exec("CREATE TABLE IF NOT EXISTS tender_notice_participants (
    id INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
    notice_id INT UNSIGNED NOT NULL,
    work_id INT UNSIGNED NOT NULL,
    agency_id INT UNSIGNED NULL,
    participant_name VARCHAR(255) NOT NULL DEFAULT '',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    INDEX idx_notice_work (notice_id, work_id),
    CONSTRAINT fk_tnp_notice FOREIGN KEY (notice_id) REFERENCES tender_notices(id) ON DELETE CASCADE,
    CONSTRAINT fk_tnp_notice_work FOREIGN KEY (notice_id, work_id) REFERENCES tender_notice_works(notice_id, work_id) ON DELETE CASCADE
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");
  $checkAgencyId = $pdo->prepare('SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=\'tender_notice_participants\' AND COLUMN_NAME=\'agency_id\'');
  $checkAgencyId->execute();
  if (!(int)$checkAgencyId->fetchColumn()) $pdo->exec('ALTER TABLE tender_notice_participants ADD COLUMN agency_id INT UNSIGNED NULL AFTER work_id');
  // Carry forward any participant names saved by the previous version.
  $pdo->exec("INSERT INTO agencies (agency_name) SELECT DISTINCT t.participant_name FROM tender_notice_participants t WHERE t.participant_name<>'' AND NOT EXISTS (SELECT 1 FROM agencies a WHERE a.agency_name=t.participant_name AND a.mobile_no='')");
  $pdo->exec("UPDATE tender_notice_participants t JOIN agencies a ON a.agency_name=t.participant_name AND a.mobile_no='' SET t.agency_id=a.id WHERE t.agency_id IS NULL AND t.participant_name<>''");
  $pdo->exec("CREATE TABLE IF NOT EXISTS tender_financial_bids (
    notice_id INT UNSIGNED NOT NULL,
    work_id INT UNSIGNED NOT NULL,
    agency_id INT UNSIGNED NOT NULL,
    quoted_amount DECIMAL(15,2) NOT NULL,
    quoted_percentage DECIMAL(8,3) NULL,
    quote_sign CHAR(1) NOT NULL DEFAULT '-',
    bid_file VARCHAR(255) NOT NULL DEFAULT '',
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    PRIMARY KEY (notice_id, work_id, agency_id),
    CONSTRAINT fk_tfb_work FOREIGN KEY (notice_id, work_id) REFERENCES tender_notice_works(notice_id, work_id) ON DELETE CASCADE,
    CONSTRAINT fk_tfb_agency FOREIGN KEY (agency_id) REFERENCES agencies(id) ON DELETE CASCADE
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4");
  $required = [
    'tender_notices' => [
      'nit_number' => "VARCHAR(80) NOT NULL DEFAULT ''", 'nit_date' => 'DATE NULL',
      'sale_start_date' => 'DATE NULL', 'sale_start_time' => 'TIME NULL',
      'drop_deadline' => 'DATE NULL', 'drop_deadline_time' => 'TIME NULL',
      'opening_date' => 'DATE NULL', 'opening_time' => 'TIME NULL',
      'memo_number' => "VARCHAR(80) NOT NULL DEFAULT ''", 'memo_date' => 'DATE NULL'
    ],
    'tender_notice_participants' => ['decision_status' => "VARCHAR(20) NOT NULL DEFAULT 'Pending'", 'rejection_reason' => 'TEXT NULL', 'document_file' => "VARCHAR(255) NOT NULL DEFAULT ''"],
    'tender_financial_bids' => [
      'quoted_percentage' => 'DECIMAL(8,3) NULL', 'quote_sign' => "CHAR(1) NOT NULL DEFAULT '-'", 'bid_file' => "VARCHAR(255) NOT NULL DEFAULT ''", 'financial_decision' => "VARCHAR(20) NOT NULL DEFAULT 'Pending'", 'financial_rejection_reason' => 'TEXT NULL'
    ],
    'tender_notice_works' => [
      'work_name' => 'TEXT NULL', 'site_details' => 'TEXT NULL', 'source_of_fund' => "VARCHAR(255) NOT NULL DEFAULT ''",
      'tendered_amount' => "VARCHAR(100) NOT NULL DEFAULT ''", 'earnest_money' => "VARCHAR(100) NOT NULL DEFAULT ''",
      'required_credential' => 'TEXT NULL', 'completion_period' => "VARCHAR(100) NOT NULL DEFAULT ''", 'technical_status' => "VARCHAR(20) NOT NULL DEFAULT 'Pending'", 'technical_doc_file' => "VARCHAR(255) NOT NULL DEFAULT ''", 'financial_status' => "VARCHAR(20) NOT NULL DEFAULT 'Pending'", 'financial_doc_file' => "VARCHAR(255) NOT NULL DEFAULT ''", 'aoc_status' => "VARCHAR(20) NOT NULL DEFAULT 'Pending'", 'aoc_doc_file' => "VARCHAR(255) NOT NULL DEFAULT ''", 'tender_id' => 'VARCHAR(100) NULL DEFAULT NULL'
    ]
  ];
  $check = $pdo->prepare('SELECT COUNT(*) FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME=? AND COLUMN_NAME=?');
  foreach ($required as $table => $columns) {
    foreach ($columns as $column => $definition) {
      $check->execute([$table, $column]);
      if (!(int)$check->fetchColumn()) $pdo->exec("ALTER TABLE `$table` ADD COLUMN `$column` $definition");
    }
  }
  // Tender ID identifies one work globally: use NULL for unassigned rows and a unique DB key.
  $tenderColumn = $pdo->query("SELECT IS_NULLABLE FROM information_schema.COLUMNS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='tender_notice_works' AND COLUMN_NAME='tender_id'")->fetchColumn();
  if ($tenderColumn === 'NO') {
    $pdo->exec('ALTER TABLE tender_notice_works MODIFY COLUMN tender_id VARCHAR(100) NULL DEFAULT NULL');
    $pdo->exec("UPDATE tender_notice_works SET tender_id=NULL WHERE TRIM(COALESCE(tender_id,''))=''");
  }
  $hasTenderIndex = (int)$pdo->query("SELECT COUNT(*) FROM information_schema.STATISTICS WHERE TABLE_SCHEMA=DATABASE() AND TABLE_NAME='tender_notice_works' AND INDEX_NAME='uq_tender_id_global'")->fetchColumn();
  if (!$hasTenderIndex) $pdo->exec("UPDATE tender_notice_works SET tender_id=NULL WHERE TRIM(COALESCE(tender_id,''))=''");
  $duplicateTenderIds = (int)$pdo->query("SELECT COUNT(*) FROM (SELECT tender_id FROM tender_notice_works WHERE tender_id IS NOT NULL GROUP BY tender_id HAVING COUNT(*)>1) duplicate_ids")->fetchColumn();
  if (!$hasTenderIndex && !$duplicateTenderIds) $pdo->exec('ALTER TABLE tender_notice_works ADD UNIQUE KEY uq_tender_id_global (tender_id)');
  elseif (!$hasTenderIndex) error_log('TenderDesk: duplicate Tender IDs exist; resolve them before adding uq_tender_id_global.');
}
function h($v) { return htmlspecialchars((string)$v, ENT_QUOTES, 'UTF-8'); }
function logged_in() { return !empty($_SESSION['user_id']); }
function require_login() { if (!logged_in()) { header('Location: index.php'); exit; } }
