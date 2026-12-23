# Notice PDF generation

The notice PDF is generated from the current notice-create form or saved notice data using the PHP view at `templates/tender-notice-dompdf.php`. The view follows the A4 NIT layout supplied by the user and outputs a generated document rather than an editing screen. Annexure-A rows expand in normal document flow, and the selected terms and copy-forward addresses are rendered only when present.

The authenticated `generate_notice_pdf` action in `index.php` uses Dompdf when Composer dependencies are installed. If Dompdf is unavailable, the action returns the same generated HTML and the browser PDF renderer creates a downloadable PDF as a fallback. Install dependencies from the project root with `composer install`.
