import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../core/session/user_session.dart';
import 'report_settings_service.dart';


// Plain, isolate-sendable bundle of everything the background PDF build in
// [PdfBillService._buildPdfDocument] needs - anything requiring Dio/
// BuildContext/static app state (report settings, UserSession) must be
// resolved before handing off to compute(), since a background isolate has
// none of that.
class _PdfBuildArgs {
  final List<Map<String, dynamic>> items;
  final String billNumber;
  final DateTime? billDate;
  final double discountPercent;
  final Map<String, dynamic>? taxPreview;
  final Map<String, String> settings;
  final String restaurantName;

  const _PdfBuildArgs({
    required this.items,
    required this.billNumber,
    required this.billDate,
    required this.discountPercent,
    required this.taxPreview,
    required this.settings,
    required this.restaurantName,
  });
}

class PdfBillService {

  static Future<pw.Document> generateBill({

    required List<Map<String, dynamic>> items,

    required String paymentMethod,

    required String billNumber,

    DateTime? billDate,

    double discountPercent = 0,

    // Authoritative GST/VAT/CGST/SGST/round-off breakdown, already
    // computed server-side via preview_bill.php (same source the cashier's
    // Bill Summary screen uses) - passed straight through here rather than
    // recomputed in Dart, so the draft preview can never drift from what
    // generate_bill.php will actually save. Null falls back to a plain
    // (tax-free) total, e.g. if the preview fetch failed.
    Map<String, dynamic>? taxPreview,
  }) async {

    // Same reportsettings keys the server-side thermal receipt reads
    // (BaseReport::loadStyles / BaseThermalBill), so this in-app preview
    // shows the same GST/phone/address/SAC/tax-rate content that will
    // actually be printed on the real receipt. Fetched here (on the
    // calling isolate, where Dio/UserSession are available) - the actual
    // PDF building below runs on a background isolate via compute(), so it
    // can never touch either directly.
    final settings = await _loadReportSettings();
    final restaurantName = UserSession.restaurantName ?? "Restaurant";

    return compute(
      _buildPdfDocument,
      _PdfBuildArgs(
        items: items,
        billNumber: billNumber,
        billDate: billDate,
        discountPercent: discountPercent,
        taxPreview: taxPreview,
        settings: settings,
        restaurantName: restaurantName,
      ),
    );
  }

  // Runs on a background isolate (via compute() above) so building a large
  // bill's PDF never blocks the UI thread. Must not touch anything tied to
  // the main isolate (Dio, UserSession, BuildContext) - everything it
  // needs arrives already-resolved in [args].
  static pw.Document _buildPdfDocument(_PdfBuildArgs args) {

    final items = args.items;
    final billNumber = args.billNumber;
    final billDate = args.billDate;
    final discountPercent = args.discountPercent;
    final taxPreview = args.taxPreview;
    final settings = args.settings;
    final restaurantName = args.restaurantName;

    final pdf = pw.Document();

    double discountableAmt = 0;
    double nonDiscountableAmt = 0;

    for (var item in items) {

      final price = double.parse(
        item["price"].toString(),
      );

      final quantity = int.parse(
        item["quantity"].toString(),
      );

      final isDiscountEligible =
          item["discount"] == null ||
              item["discount"].toString() == "1";

      if (isDiscountEligible) {
        discountableAmt += price * quantity;
      } else {
        nonDiscountableAmt += price * quantity;
      }
    }

    final grossAmt = discountableAmt + nonDiscountableAmt;
    final discountAmt = _round2(discountableAmt * discountPercent / 100);

    // Matches generate_bill.php's billAmt exactly - no tax is added here,
    // since none is configured in the database, so the printed/previewed
    // total always matches Bill Summary's amount.
    final netTotal =
        (discountableAmt - discountAmt) + nonDiscountableAmt;

    String style(String key, String fallback) =>
        (settings[key]?.isNotEmpty ?? false) ? settings[key]! : fallback;

    final gstin = style("thermal_gstin", "XXXXXXXXXXXXXXX");
    final phone = style("thermal_phone", "XXXXXXXXXX");
    final addressLine1 = style("thermal_address_line1", "Address Line 1");
    final addressLine2 = style("thermal_address_line2", "Address Line 2");
    final sacCode = style("thermal_sac_code", "");

    pdf.addPage(

      pw.Page(

        pageFormat: PdfPageFormat.roll80.copyWith(
          marginTop: 8,
          marginBottom: 8,
          marginLeft: 8,
          marginRight: 8,
        ),

        build: (context) {

          return pw.Column(

            crossAxisAlignment:
            pw.CrossAxisAlignment.stretch,

            children: [

              // ===================================================
              // GST / MOBILE ROW
              // ===================================================

              pw.Row(

                mainAxisAlignment:
                pw.MainAxisAlignment.spaceBetween,

                children: [

                  pw.Text(
                    "GST No. $gstin",
                    style: const pw.TextStyle(fontSize: 7),
                  ),

                  pw.Text(
                    "Mob. $phone",
                    style: const pw.TextStyle(fontSize: 7),
                  ),
                ],
              ),

              pw.SizedBox(height: 4),

              // ===================================================
              // RESTAURANT HEADER
              // ===================================================

              pw.Center(

                child: pw.Text(

                  restaurantName.toUpperCase(),

                  style: pw.TextStyle(

                    fontSize: 14,

                    fontWeight:
                    pw.FontWeight.bold,
                  ),
                ),
              ),

              if (addressLine1.isNotEmpty || addressLine2.isNotEmpty)
                pw.Center(

                  child: pw.Text(

                    [addressLine1, addressLine2]
                        .where((e) => e.isNotEmpty)
                        .join("\n"),

                    textAlign: pw.TextAlign.center,

                    style:
                    const pw.TextStyle(fontSize: 8),
                  ),
                ),

              pw.SizedBox(height: 4),

              if (sacCode.isNotEmpty)
                pw.Center(
                  child: pw.Text(
                    sacCode,
                    style: const pw.TextStyle(fontSize: 8),
                  ),
                ),

              pw.Center(

                child: pw.Text(

                  "TAX INVOICE",

                  style: pw.TextStyle(

                    fontSize: 10,

                    fontWeight:
                    pw.FontWeight.bold,
                  ),
                ),
              ),

              pw.SizedBox(height: 4),

              pw.Divider(thickness: 0.5),

              // ===================================================
              // BILL INFO
              // ===================================================

              pw.Text(
                "BillNo. : $billNumber",
                style: const pw.TextStyle(fontSize: 9),
              ),

              pw.SizedBox(height: 2),

              pw.Text(
                "Date : ${DateFormat("dd-MM-yyyy").format(billDate ?? DateTime.now())}",
                style: const pw.TextStyle(fontSize: 9),
              ),

              pw.Divider(thickness: 0.5),

              // ===================================================
              // ITEMS TABLE
              // ===================================================

              pw.Table(

                columnWidths: const {

                  0: pw.FlexColumnWidth(4),

                  1: pw.FlexColumnWidth(1.2),

                  2: pw.FlexColumnWidth(1.6),

                  3: pw.FlexColumnWidth(1.8),
                },

                children: [

                  pw.TableRow(

                    children: [

                      _tableCell(
                        "Item",
                        isHeader: true,
                      ),

                      _tableCell(
                        "Qty",
                        isHeader: true,
                        align: pw.TextAlign.center,
                      ),

                      _tableCell(
                        "Rate",
                        isHeader: true,
                        align: pw.TextAlign.right,
                      ),

                      _tableCell(
                        "Amount",
                        isHeader: true,
                        align: pw.TextAlign.right,
                      ),
                    ],
                  ),

                  ...items.map(
                        (item) {

                      final price =
                      double.parse(
                        item["price"].toString(),
                      );

                      final quantity =
                      int.parse(
                        item["quantity"].toString(),
                      );

                      final total =
                          price * quantity;

                      return pw.TableRow(

                        children: [

                          _tableCell(
                            item["itemName"].toString(),
                          ),

                          _tableCell(
                            quantity.toString(),
                            align: pw.TextAlign.center,
                          ),

                          _tableCell(
                            price.toStringAsFixed(2),
                            align: pw.TextAlign.right,
                          ),

                          _tableCell(
                            total.toStringAsFixed(2),
                            align: pw.TextAlign.right,
                          ),
                        ],
                      );
                    },
                  ),
                ],
              ),

              pw.Divider(thickness: 0.5),

              // ===================================================
              // TOTALS
              // ===================================================

              ..._buildTotalsRows(
                taxPreview: taxPreview,
                grossAmt: grossAmt,
                discountAmt: discountAmt,
                netTotal: netTotal,
              ),

              pw.SizedBox(height: 6),

              // ===================================================
              // FOOTER
              // ===================================================

              pw.Center(

                child: pw.Text(

                  "THANKS! VISIT AGAIN",

                  style: pw.TextStyle(

                    fontSize: 9,

                    fontWeight:
                    pw.FontWeight.bold,
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );

    return pdf;
  }

  static Future<Map<String, String>> _loadReportSettings() async {
    try {
      final response = await ReportSettingsService().getSettings();

      if (response["status"] != true) {
        return {};
      }

      final rows = response["data"] as List;

      return {
        for (final row in rows)
          row["key"].toString(): (row["value"] ?? "").toString(),
      };
    } catch (_) {
      // Preview should still render (with default placeholders) even if
      // the settings lookup fails - it must never block billing.
      return {};
    }
  }

  static double _round2(double value) {
    return (value * 100).round() / 100;
  }

  static num _numOr(Map<String, dynamic> map, String key, [num fallback = 0]) {
    final value = map[key];
    if (value == null) return fallback;
    return value is num ? value : num.tryParse(value.toString()) ?? fallback;
  }

  static String _formatPercent(num value) {
    var s = value.toStringAsFixed(2);
    s = s.replaceFirst(RegExp(r"0+$"), "");
    s = s.replaceFirst(RegExp(r"\.$"), "");
    return s;
  }

  /// Builds the Net Total / Discount / Total Amount After Discount /
  /// GST-CGST-SGST / VAT / Round Off / Grand Total rows, mirroring
  /// BaseBill.php/BaseThermalBill.php's renderTotals() exactly - same
  /// sequence, same combined "VAT + surcharge" display rate.
  static List<pw.Widget> _buildTotalsRows({
    required Map<String, dynamic>? taxPreview,
    required double grossAmt,
    required double discountAmt,
    required double netTotal,
  }) {
    if (taxPreview == null) {
      return [
        if (discountAmt > 0) ...[
          _thermalRow("Item Total", grossAmt.toStringAsFixed(2)),
          _thermalRow("Discount", discountAmt.toStringAsFixed(2)),
        ],
        pw.Divider(thickness: 0.8),
        _thermalRow(
          "Net Total",
          netTotal.toStringAsFixed(2),
          bold: true,
          fontSize: 11,
        ),
        pw.Divider(thickness: 0.8),
      ];
    }

    final netAmt = _numOr(taxPreview, "netAmt");
    final previewDiscountAmt = _numOr(taxPreview, "discountAmt");
    final previewGrossAmt = netAmt + previewDiscountAmt;
    final gstPer = taxPreview["gstPer"];
    final vatPer = taxPreview["vatPer"];
    final roAmt = _numOr(taxPreview, "roAmt");
    final billAmt = _numOr(taxPreview, "billAmt");

    return [
      _thermalRow("Net Total", previewGrossAmt.toStringAsFixed(2)),
      _thermalRow("Discount", previewDiscountAmt.toStringAsFixed(2)),
      _thermalRow("Total Amount After Discount", netAmt.toStringAsFixed(2)),
      if (gstPer != null) ...[
        _thermalRow(
          "GST @${_formatPercent(gstPer as num)}%",
          _numOr(taxPreview, "gstAmt").toStringAsFixed(2),
        ),
        _thermalRow(
          "CGST @${_formatPercent(_numOr(taxPreview, "cgstRate"))}%",
          _numOr(taxPreview, "cgstAmt").toStringAsFixed(2),
        ),
        _thermalRow(
          "SGST @${_formatPercent(_numOr(taxPreview, "sgstRate"))}%",
          _numOr(taxPreview, "sgstAmt").toStringAsFixed(2),
        ),
      ],
      if (vatPer != null) ...[
        _thermalRow(
          "VAT @${_formatPercent((vatPer as num) + (vatPer * 10 / 100))}%",
          (_numOr(taxPreview, "vatAmt") + _numOr(taxPreview, "surAmt"))
              .toStringAsFixed(2),
        ),
      ],
      _thermalRow(
        "Round Off",
        "${roAmt >= 0 ? "+" : "-"}${roAmt.abs().toStringAsFixed(2)}",
      ),
      pw.Divider(thickness: 0.8),
      _thermalRow(
        "Grand Total",
        billAmt.toStringAsFixed(2),
        bold: true,
        fontSize: 11,
      ),
      pw.Divider(thickness: 0.8),
    ];
  }

  static pw.Widget _thermalRow(

      String label,

      String value, {

        bool bold = false,

        double fontSize = 9,
      }) {

    final style = pw.TextStyle(

      fontSize: fontSize,

      fontWeight:
      bold ? pw.FontWeight.bold : pw.FontWeight.normal,
    );

    return pw.Padding(

      padding:
      const pw.EdgeInsets.symmetric(vertical: 1.5),

      child: pw.Row(

        mainAxisAlignment:
        pw.MainAxisAlignment.spaceBetween,

        children: [

          pw.Text(label, style: style),

          pw.Text(value, style: style),
        ],
      ),
    );
  }

  static pw.Widget _tableCell(

      String text, {

        bool isHeader = false,

        pw.TextAlign align = pw.TextAlign.left,
      }) {

    return pw.Padding(

      padding:
      const pw.EdgeInsets.symmetric(
        vertical: 3,
        horizontal: 2,
      ),

      child: pw.Text(

        text,

        textAlign: align,

        style: pw.TextStyle(

          fontSize: isHeader ? 8.5 : 9,

          fontWeight:

          isHeader

              ? pw.FontWeight.bold

              : pw.FontWeight.normal,
        ),
      ),
    );
  }
}
