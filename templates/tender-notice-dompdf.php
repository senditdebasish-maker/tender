<?php
$esc = static fn($value): string => htmlspecialchars((string)$value, ENT_QUOTES | ENT_SUBSTITUTE, 'UTF-8');
$note = is_array($notice ?? null) ? $notice : [];
$works = array_slice(array_values(array_filter((array)($works ?? []), 'is_array')), 0, 50);
$terms = array_values(array_filter(array_map(static fn($value) => trim((string)$value), (array)($terms ?? [])), static fn($value) => $value !== ''));
$addresses = array_values(array_filter(array_map(static fn($value) => trim((string)$value), (array)($addresses ?? [])), static fn($value) => $value !== ''));
$formatDate = static function ($value, bool $ordinal = false): string {
    $value = trim((string)$value);
    if ($value === '') return '';
    $date = DateTimeImmutable::createFromFormat('!Y-m-d', substr($value, 0, 10));
    if (!$date) return $value;
    return $ordinal ? $date->format('jS F Y') : $date->format('d.m.Y');
};
$formatTime = static function ($value): string {
    $value = trim((string)$value);
    if ($value === '') return '';
    $time = DateTimeImmutable::createFromFormat('!H:i', substr($value, 0, 5));
    return $time ? $time->format('g.i A') : $value;
};
$amount = static function ($value): string {
    $raw = trim((string)$value);
    if ($raw === '') return '';
    $numeric = str_replace([',', 'Rs.', 'Rs', '₹', ' '], '', $raw);
    if (!is_numeric($numeric)) return $raw;
    $formatted = number_format((float)$numeric, 2, '.', '');
    [$whole, $fraction] = explode('.', $formatted, 2);
    if (strlen($whole) > 3) {
        $lastThree = substr($whole, -3);
        $prefix = substr($whole, 0, -3);
        $whole = preg_replace('/\B(?=(\d{2})+(?!\d))/', ',', $prefix) . ',' . $lastThree;
    }
    return $whole . '.' . $fraction;
};
$credential = static function ($value) use ($amount): string {
    $raw = trim((string)$value);
    if ($raw === '') return '';
    $numeric = preg_replace('/^(?:Rs\.?\s*|₹\s*)/i', '', str_replace(',', '', $raw));
    return is_numeric($numeric) ? 'Rs. ' . $amount($numeric) : $raw;
};
$period = static function ($value): string {
    $raw = trim((string)$value);
    if ($raw === '') return '';
    return preg_match('/^(\d+(?:\.\d+)?)\s*(?:days?)?\.?$/i', $raw, $m) ? $m[1] . ' Days' : $raw;
};
$nit = trim((string)($note['nit_number'] ?? ''));
$nitDate = $formatDate($note['nit_date'] ?? '');
$memoDate = $formatDate($note['memo_date'] ?? '', true);
$saleDate = $formatDate($note['sale_start_date'] ?? '', true);
$dropDate = $formatDate($note['drop_deadline'] ?? '', true);
$openingDate = $formatDate($note['opening_date'] ?? '', true);
$firstWork = $works[0] ?? [];
$affidavitWork = trim((string)($firstWork['work_description'] ?? $firstWork['description'] ?? ''));
?>
<!doctype html>
<html lang="en"><head><meta charset="utf-8"><title>NIT - Nimtita Gram Panchayat</title>
<style>
@page{size:A4 portrait;margin:32mm 15mm 22mm 15mm}*{box-sizing:border-box}html,body{margin:0;padding:0;color:#111;font-family:"DejaVu Sans",Arial,sans-serif;font-size:9.5pt;line-height:1.4}.pdf-header{position:fixed;top:-26mm;left:0;right:0;height:23mm;border-bottom:2px solid #1b365d;padding-bottom:3mm}.pdf-header .org-title{font-size:13pt;font-weight:bold;color:#1b365d;text-transform:uppercase}.pdf-header .org-sub{font-size:8.5pt;color:#444}.pdf-footer{position:fixed;bottom:-17mm;left:0;right:0;border-top:1px solid #999;padding-top:2mm;font-size:8pt;color:#555}.page-container{position:relative;width:100%;min-height:243mm;padding:0;background:#fff;page-break-after:always;break-after:page}.page-container:last-child{page-break-after:auto;break-after:auto}.header{text-align:center;margin:0 0 5px}.header p{margin:1px 0;font-size:9pt}.header h1{font-size:14pt;margin:2px 0;letter-spacing:.35px;color:#1b365d}.notice-banner{background:#1b365d;color:#fff;text-align:center;font-size:11pt;font-weight:bold;padding:6px;letter-spacing:.5px;margin:0 0 9px}.meta-row{width:100%;border-collapse:collapse;margin:4px 0;font-weight:bold;font-size:9.5pt}.meta-row td{padding:3px 0}.center{text-align:center}.right{text-align:right}.justify{text-align:justify}.bold{font-weight:bold}.small{font-size:8.5pt}.data-table,.info-table{width:100%;border-collapse:collapse;table-layout:fixed;margin:6px 0 9px;font-size:8pt;page-break-inside:auto}.data-table tr,.info-table tr{page-break-inside:avoid;break-inside:avoid}.data-table th,.data-table td,.info-table td{border:1px solid #333;padding:4px 4px;vertical-align:middle;overflow-wrap:anywhere;word-wrap:break-word}.data-table th{background:#eef2f7;text-align:center;font-weight:bold;font-size:7.5pt;color:#1b365d}.data-table td{font-size:7.5pt}.info-table{font-size:9pt;margin-top:5px}.info-table td{padding:4px 6px}.section-title{text-align:left;font-size:10pt;font-weight:bold;color:#1b365d;margin:11px 0 4px;text-transform:uppercase;border-bottom:1px solid #ccc;padding-bottom:2px}.paragraph{margin:5px 0;text-align:justify}.terms-list{margin:5px 0 15px;padding-left:19px;font-size:9pt}.terms-list li{margin:0 0 5px;text-align:justify}.address-list{margin:4px 0;padding-left:22px;font-size:9pt}.signature{width:235px;margin:22px 0 0 auto;text-align:center;font-weight:bold;font-size:9pt;page-break-inside:avoid}.signature .line{border-top:1px solid #000;margin:26px 0 5px}.formline{display:inline-block;min-width:150px;border-bottom:1px dotted #000}.affidavit-list{padding-left:20px}.affidavit-list li{margin-bottom:7px;text-align:justify}.note{font-size:8.5pt}.page-label{display:none}.page-number:before{content:counter(page)}.page-count:before{content:counter(pages)}
</style></head><body>
<div class="pdf-header"><div class="org-title">Nimtita Gram Panchayat</div><div class="org-sub">Office of the Prodhan · Vill &amp; P.O. Nimtita · P.S. Samserganj · Dist. Murshidabad</div></div>
<div class="pdf-footer"><table style="width:100%;border-collapse:collapse"><tr><td>Notice reference: <?= $esc($nit) ?><?php if (($note['memo_number'] ?? '') !== ''): ?> · Memo <?= $esc($note['memo_number']) ?><?php endif; ?></td><td style="text-align:right">Page <span class="page-number"></span> of <span class="page-count"></span></td></tr></table></div>
<section class="page-container">
<div class="notice-banner">NOTICE INVITING TENDER FOR WORKS CONTRACT</div><header class="header"><p class="bold">Annexure - 1 &nbsp; · &nbsp; Section - 6.5</p></header>
<table class="meta-row"><tr><td>NIT No :- <?= $esc($nit) ?></td><td class="right">Date :- <?= $esc($nitDate) ?></td></tr><tr><td>Memo No :- <?= $esc($note['memo_number'] ?? '') ?></td><td class="right">Memo Date :- <?= $esc($memoDate) ?></td></tr></table>
<p class="paragraph">Sealed Tender is invited from the experienced and resourceful bidders for execution of the work(s) mentioned below in <b>Annexure - A</b>.</p>
<div class="section-title">Annexure - A</div>
<table class="data-table"><thead><tr><th style="width:5%">Sl No</th><th style="width:32%">Name of the work</th><th style="width:10%">Site details</th><th style="width:10%">Source of Fund</th><th style="width:12%">Tendered Amount (In Rs.)</th><th style="width:11%">Earnest Money (In Rs.)</th><th style="width:11%">Required Credential</th><th style="width:9%">Work completion period</th></tr></thead><tbody>
<?php foreach ($works as $index => $work): ?><tr><td class="center"><?= $esc($work['sl'] ?? ($index + 1)) ?></td><td><?= $esc($work['work_description'] ?? $work['name'] ?? $work['description'] ?? '') ?></td><td class="center"><?= $esc($work['site_details'] ?? $work['site'] ?? '') ?></td><td class="center"><?= $esc($work['source_of_fund'] ?? $work['fund'] ?? '') ?></td><td class="right">Rs. <?= $esc($amount($work['tendered_amount'] ?? $work['amount'] ?? $work['contract_value'] ?? '')) ?></td><td class="right">Rs. <?= $esc($amount($work['earnest_money'] ?? $work['emd'] ?? '')) ?></td><td class="right"><?= $esc($credential($work['required_credential'] ?? $work['credential'] ?? '')) ?></td><td class="center"><?= $esc($period($work['completion_period'] ?? $work['period'] ?? '')) ?></td></tr><?php endforeach; ?>
</tbody></table>
<p class="paragraph small">Any responsibility for the delay caused due to non-availability of Internet connection or traffic jam/server problem etc. will not be entertained.</p>
<p class="paragraph small">Intending bidders may download tender documents from the e-procurement portal of our website <b>https://wbtenders.gov.in</b> during the period notified. The pre-qualification and bid documents duly filled in all respects should be submitted through online only to the Prodhan, Nimtita Gram Panchayat, Murshidabad within the deadline stated below.</p>
<p class="paragraph small">A. Necessary Earnest Money and cost of Tender paper will be deposited by the bidder electronically through the online banking facility or by offline NEFT/RTGS challan generated from the e-procurement portal. Bidders must follow the challan instructions and allow sufficient time for processing. Exemption of EMD, where permitted under Government rules, must be supported by the required documents uploaded in the EMD folder.</p>
<p class="paragraph small">The technical bid document will be opened for evaluation and selection of qualified bidders at the date and time stated below. The other bid documents will remain unopened. No separate intimation will be given unless the date changes; any change will be notified through the appropriate public notice.</p>
<p class="paragraph small">The Prodhan, Nimtita Gram Panchayat, Murshidabad reserves the right to reject or cancel any or all pre-qualification documents, bid documents or tender without assigning any reason whatsoever.</p>
<p class="bold">Information to bidders:</p>
<table class="info-table"><tbody><tr><td style="width:38%">Cost of Tender Document (tick in appropriate box)</td><td>Rs. 250/-</td><td>Tender amount up to Rs. 2,00,000</td><td>Rs. 500/-</td><td>Tender amount above Rs. 2,00,000</td><td>Rs. 750/-</td></tr><tr><td>Date of start of sale and downloading</td><td colspan="5">From <?= $esc($saleDate) ?> &nbsp; Time - <?= $esc($formatTime($note['sale_start_time'] ?? '')) ?></td></tr><tr><td>Last date of dropping of sealed tender form</td><td colspan="5">On or before <?= $esc($dropDate) ?> (up to <?= $esc($formatTime($note['drop_deadline_time'] ?? '')) ?>)</td></tr><tr><td>Date of opening of technical bid</td><td colspan="5"><?= $esc($openingDate) ?> (at <?= $esc($formatTime($note['opening_time'] ?? '')) ?>)</td></tr></tbody></table>
<p class="note">N.B. – If the office remains closed in any unavoidable circumstances on the above-mentioned days, the next working day will apply and the scheduled time will remain unchanged. Original certificates or documents specified in Annexure-B must be produced on demand at any stage of the tender procedure.</p>
<div class="page-label">Page 1 of 4</div>
</section>
<section class="page-container">
<h2 class="center">Annexure - B<br>Terms &amp; Conditions</h2>
<?php if ($terms): ?><ol class="terms-list"><?php foreach ($terms as $term): ?><li><?= $esc(preg_replace('/^\d+\.\s*/', '', $term)) ?></li><?php endforeach; ?></ol><?php endif; ?>
<?php if ($addresses): ?><p class="paragraph">Copy forwarded for information and necessary publicity to:</p><ol class="address-list"><?php foreach ($addresses as $address): ?><li><?= $esc($address) ?></li><?php endforeach; ?></ol><?php endif; ?>
<div class="signature"><div class="line"></div>Signature of Prodhan<br>Nimtita Gram Panchayat<br>P.O. Nimtita, Dist. Murshidabad<br>Date: <?= $esc($nitDate) ?></div>
<p class="paragraph small">Memo No: <?= $esc($note['memo_number'] ?? '') ?> &nbsp; Date: <?= $esc($memoDate) ?></p>
<div class="page-label">Page 2 of 4</div>
</section>
<section class="page-container">
<h2 class="center">SECTION - B<br><br>FORM - I<br>PRE-QUALIFICATION APPLICATION</h2>
<p>To,<br>Prodhan,<br>Nimtita Gram Panchayat</p>
<p>Ref.: Tender No. <?= $esc($nit) ?></p>
<p>For: <span class="formline"><?= $esc($affidavitWork) ?></span></p>
<p>NIT No.: <?= $esc($nit) ?> &nbsp; Memo No.: <?= $esc($note['memo_number'] ?? '') ?></p>
<p>Dear Sir,</p>
<p class="paragraph">The application is made by me/us on behalf of <span class="formline">&nbsp;</span> in the capacity of <span class="formline">&nbsp;</span>. Having examined the statutory and evaluation documents, I/we submit this application for pre-qualification for the work noted above.</p>
<p class="paragraph">Duly authorized to submit the order and the necessary evidence admissible by law in respect of authority assigned to us on behalf of the group of firms for this application and for completion of the contract documents attached herewith. We are interested in bidding for the work(s) given in the enclosure to this letter. We understand that:</p>
<ol class="terms-list"><li>The Tender Inviting &amp; Accepting Authority/Engineer-in-Charge can amend the scope and value of the contract bid under this project.</li><li>The Tender Inviting &amp; Accepting Authority/Engineer-in-Charge reserves the right to reject any application without assigning any reason.</li></ol>
<p>Enclosures: e-Filing — Statutory Documents; Non-Statutory Documents.</p>
<div class="signature"><div class="line"></div>Signature of applicant including title and capacity</div>
<p>Date: <span class="formline">&nbsp;</span></p>
<div class="page-label">Page 3 of 4</div>
</section>
<section class="page-container">
<h2 class="center">AFFIDAVIT</h2><p class="center">(To be furnished on non-judicial stamp paper of appropriate value duly notarized)</p><h3 class="center">SAMPLE FORMAT FOR AFFIDAVIT</h3>
<p class="paragraph">I, <span class="formline">&nbsp;</span>, S/O <span class="formline">&nbsp;</span>, aged <span class="formline">&nbsp;</span> years, residing at <span class="formline">&nbsp;</span>, Proprietor/Partner/Director of <span class="formline">&nbsp;</span>, do hereby solemnly affirm and declare in connection with the work <b><?= $esc($affidavitWork) ?></b>, NIT No. <b><?= $esc($nit) ?></b>.</p>
<ol class="affidavit-list"><li>That I, the undersigned, certify that all information furnished and statements made in the bid documents are true and correct to the best of my knowledge and belief.</li><li>The undersigned certifies that no near relation of the Department’s DE/AE/SAE, nor any retired Gazetted Officer, is in our employment.</li><li>The undersigned authorizes and requests any bank, person, firm or corporation to furnish information as deemed necessary by the Department to verify this statement.</li><li>The undersigned understands and agrees that the bid shall remain open for acceptance for 90 days from the date of opening of the financial bid.</li><li>The undersigned agrees to invest 30% of the contract price of works by cash during implementation.</li><li>The undersigned authorizes the authority to seek references from the bankers of the undersigned.</li><li>If awarded the contract, we will deploy the necessary tools, plant and equipment at site as required by the bidding documents and Engineer-in-Charge.</li><li>We will deploy the necessary technical personnel for efficient contract management and supervision of works.</li><li>We will carry out required tests in accordance with the applicable standards and report any non-compliance with the action taken.</li><li>Any departure from the contract requirements will be treated as a breach of contract; the Department may withhold payment until the obligation is fulfilled.</li><li>The undersigned certifies that no work awarded to us has been abandoned, no penal action has been taken against us by any department, and no relevant litigation is pending.</li></ol>
<div class="signature"><div class="line"></div>Signature of the Deponent</div>
<div class="page-label">Page 4 of 4</div>
</section>
</body></html>
