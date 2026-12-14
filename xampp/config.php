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
  catch (PDOException $e) { http_response_code(500); die('Database connection failed. Import xampp/schema.sql into phpMyAdmin and check xampp/config.php.'); }
  return $pdo;
}
function h($v) { return htmlspecialchars((string)$v, ENT_QUOTES, 'UTF-8'); }
function logged_in() { return !empty($_SESSION['user_id']); }
function require_login() { if (!logged_in()) { header('Location: index.php'); exit; } }
