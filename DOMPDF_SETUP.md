# Dompdf setup for notice PDFs

The notice data from the authenticated notice form is posted to `index.php`, which renders `templates/tender-notice-dompdf.php` server-side with Dompdf. That PHP view uses normal document flow and expanding table rows, so following paragraphs move below the last work row instead of overlapping it. The previous browser PDF renderer remains as a compatibility fallback.

## Install in the Tender project folder

1. Install PHP 8.1+ with the DOM and MBString extensions enabled, plus Composer.
2. From the project root, run:

   ```sh
   composer install
   ```

3. Reload TenderDesk and use **Download notice PDF**. The server will use Dompdf when `vendor/autoload.php` is present.

If the Composer dependencies are not installed, the app attempts its existing browser-side PDF renderer instead. The Dompdf path keeps the existing four-page, fixed-layout template and normalizes its matrix-positioned text to absolute coordinates before rendering.
