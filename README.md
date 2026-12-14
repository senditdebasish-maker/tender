# TenderDesk

Tender management portal with two editions:

- **Vite edition** at the repository root (`npm install && npm run dev`).
- **XAMPP edition** in `xampp/`, implemented in PHP with MySQL persistence and browser-side PDF table extraction.

## Run with XAMPP

1. Install/start Apache and MySQL from the XAMPP Control Panel.
2. Copy the `xampp` folder into `C:\xampp\htdocs\tenderdesk` (Windows), `/Applications/XAMPP/htdocs/tenderdesk` (macOS), or `/opt/lampp/htdocs/tenderdesk` (Linux).
3. Open phpMyAdmin at `http://localhost/phpmyadmin`, import `tenderdesk/schema.sql` (or import `xampp/schema.sql` from the copied folder). This creates the `tenderdesk` database, tables, and a demo user.
4. Open `http://localhost/tenderdesk/`.
5. Sign in with **demo@tenderdesk.in** / **password**.

The XAMPP build uses the default MySQL connection (`127.0.0.1`, database `tenderdesk`, user `root`, blank password). Edit `xampp/config.php` if your local MySQL credentials differ. Requires PHP 7.4+ with PDO MySQL enabled. The PDF reader currently loads PDF.js from cdnjs, so the browser needs internet access to extract text-based PDFs. Scanned/image-only PDFs need OCR and aren't supported yet. Uploads are limited to PDF files up to 20 MB and stored under `xampp/uploads/`.

The PHP edition includes sign-in/session logout, persistent master work records, PDF-to-table extraction and review, work search, tender notice drafts, and dashboard summaries. This demo is a starting point: change the seeded password, configure HTTPS, and add CSRF protection and production access controls before public deployment.
