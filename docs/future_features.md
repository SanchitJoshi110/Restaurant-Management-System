# Future Features

Features that have come up in design/requirements discussions but were
deliberately deferred - not built yet, not started. Kept here so they aren't
re-discussed from scratch each time, and so they're the first place checked
whenever asked to suggest what to build next.

When starting one of these for real: move it out of this file (or mark it
done) rather than leaving a stale "not built" note once it exists.

---

## Live thermal printer connection status

A real-time "Printer Connected" indicator (not just a static label).

**Why deferred:** no printer-detection code exists anywhere in the app today -
printing works by generating a PDF and handing it to the OS print dialog /
file-open flow (`lib/services/receipt_download_service.dart`), not a
persistent device connection. A genuinely live status would need new native
platform-channel code to enumerate/monitor system or USB/serial printers -
real native integration work, not a config toggle.

## Share Bill (OS share sheet)

A true "Share" action that hands the generated bill PDF to the OS share
sheet (e.g. to WhatsApp, email, etc.), not just a print/open action.

**Why deferred:** no `share_plus` (or equivalent) package is in the project.
Needs: add the dependency, wire it to the already-generated PDF bytes.

## SMS receipt to customer

Actually sending the printed receipt to the customer's mobile number via SMS.

**Why deferred:** no SMS gateway integration exists (no Twilio/MSG91/etc.
account, no API keys, no backend endpoint). This needs a real provider
account and a genuine per-message cost, not just a code change - a business
decision as much as a dev task. Until then, a customer mobile field can exist
for record-keeping on the bill, just without actually sending anything.

## Real coupon-code redemption

A redeemable coupon/promo-code system, distinct from the existing manual
discount-percent field (`billing_screen.dart`'s Discount % entry, reused as
"Discount & Coupons" since there's no separate backend for codes yet).

**Why deferred:** needs real design - how codes are created/managed by the
Admin, validity windows, per-restaurant vs. platform-wide codes, redemption
limits - plus new backend tables/endpoints. Bigger than a UI change.

## Auto-print Kitchen Order Tickets (KOT)

Automatically printing a kitchen ticket to a kitchen printer when an order is
placed/updated, separate from the customer-facing bill.

**Why deferred:** no KOT concept exists anywhere in the app today - no ticket
format, no kitchen-printer wiring, no decision yet on what should print, when,
and to which printer (a given restaurant may have zero, one, or several
kitchen printers). Needs its own design pass before implementation.

## 58mm thermal paper support

Supporting 58mm roll printers, in addition to the existing 80mm.

**Why deferred:** hardcoded to 80mm on both sides of the stack -
`lib/features/billing/bill_preview_scree.dart` / `lib/services/
pdf_bill_service.dart` (Flutter draft preview, `PdfPageFormat.roll80`) and
`restaurant_api/reports/BaseThermalBill.php`'s `getPaperSize()` (the real
server-rendered receipt, hardcoded to 226.77pt = 80mm). Needs a paper-size
setting threaded through both the Flutter preview and the PHP report
template, plus a pass over `restaurant_api/reports/css/thermal.css`'s fixed
font sizes to confirm they still read well on a narrower 58mm column.

## Barcode on printed receipts

A scannable linear barcode of the invoice number on the printed
bill/receipt (in addition to the existing UPI QR code, which is for a
different purpose - payment, not invoice lookup).

**Why deferred:** no barcode rendering exists in the PHP report templates
today. Would need a barcode-generation approach on the PHP side (dompdf
doesn't render barcodes natively - needs either a barcode font or an
image/SVG generation step) wired into `BaseThermalBill.php`/`BaseBill.php`.
