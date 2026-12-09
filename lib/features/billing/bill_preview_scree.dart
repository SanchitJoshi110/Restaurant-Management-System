import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:pdf/pdf.dart';
import 'package:printing/printing.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../core/network/api_client.dart';
import '../../core/session/user_session.dart';
import '../../services/bill_series_service.dart';
import '../../services/billing_service.dart';
import '../../services/pdf_bill_service.dart';
import '../../services/receipt_download_service.dart';
import '../../services/restaurant_service.dart';
import 'package:intl/intl.dart';

import '../../widgets/dialogs/common_status_dialog.dart';
import '../../Themes/app_colors.dart';
import '../../Themes/theme_controller.dart';

/// "Bill Preview & Checkout" - rebuilt to match a supplied dark POS-desktop
/// mockup, with colors sourced from the shared AppColors (lib/Themes/
/// app_colors.dart) and switched by the device's light/dark setting like
/// every other Theme.of(context)-driven screen in the app.
///
/// A few mockup elements have no real backend behind them yet and are
/// intentionally visual-only for now - see docs/future_features.md for the
/// full list and why (live printer status, true OS share, SMS receipts,
/// real coupon codes, auto-print KOT, 58mm paper, receipt barcodes).
class BillPreviewScreen extends StatefulWidget {
  final List<Map<String, dynamic>> items;
  final List<int> runningOrderIds;

  final String? customerName;
  final double discountPercent;

  // Authoritative GST/VAT/CGST/SGST/round-off breakdown from
  // preview_bill.php, computed on the previous screen (BillingScreen) -
  // reused here for the pre-confirmation draft receipt so it matches Bill
  // Summary exactly instead of showing a tax-free placeholder total.
  final Map<String, dynamic>? taxPreview;

  final String? waiterName;
  final DateTime? orderCreatedAt;
  final int tableNumber;
  final bool isCounterOrder;

  const BillPreviewScreen({
    super.key,
    required this.items,
    required this.runningOrderIds,
    required this.discountPercent,
    required this.tableNumber,
    required this.isCounterOrder,
    this.customerName,
    this.taxPreview,
    this.waiterName,
    this.orderCreatedAt,
  });

  @override
  State<BillPreviewScreen> createState() => _BillPreviewScreenState();
}

class _BillPreviewScreenState extends State<BillPreviewScreen> {
  // ==========================================================
  // PALETTE - sourced from the shared AppColors (lib/Themes/app_colors.dart)
  // and switched by the device's actual light/dark setting, same as every
  // other Theme.of(context)-driven screen in the app. _brand is the one
  // constant that doesn't change between modes.
  // ==========================================================
  static const Color _brand = AppColors.brand;

  bool get _isDark => Theme.of(context).brightness == Brightness.dark;

  Color get _bgBase => _isDark ? AppColors.darkBgBase : AppColors.lightBgBase;
  Color get _bgPanel => _isDark ? AppColors.darkBgPanel : AppColors.lightBgPanel;
  Color get _bgCard => _isDark ? AppColors.darkBgCard : AppColors.lightBgCard;
  Color get _bgBorder => _isDark ? AppColors.darkBgBorder : AppColors.lightBgBorder;
  Color get _asideBg => _isDark ? AppColors.darkAsideBg : AppColors.lightAsideBg;
  Color get _innerCard => _isDark ? AppColors.darkInnerCard : AppColors.lightInnerCard;
  Color get _chipBg => _isDark ? AppColors.darkChipBg : AppColors.lightChipBg;
  Color get _textPrimary => _isDark ? AppColors.darkTextPrimary : AppColors.lightTextPrimary;
  Color get _textMuted => _isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted;
  Color get _textFaint => _isDark ? AppColors.darkTextFaint : AppColors.lightTextFaint;

  bool isClosingOrder = false;
  bool isPreparingPdf = false;

  // PdfPreview normally rasterizes at a resolution derived from how wide
  // it is displayed - forcing a fixed high DPI renders a sharp image that
  // then gets downscaled to fit the (narrower) display width, instead of
  // an already-low-res image being shown at (or near) its native size.
  static const double _thermalPreviewDpi = 200;

  final BillSeriesService _billSeriesService = BillSeriesService();
  final BillingService _billingService = BillingService();

  List<Map<String, dynamic>> seriesList = [];
  int? selectedSeriesId;
  String selectedSeriesName = "";
  bool isLoadingSeries = true;
  String? generatedBillNumber;
  int? generatedDocId;

  DateTime selectedBillDate = DateTime.now();
  bool isBillDateUnlocked = false;
  final String billDatePassword = "1234";

  // Payment method now lives on this screen (inline, editable) instead of
  // arriving fixed from a prior screen's popup - matches the new design.
  String paymentMethod = "Cash";

  // Mutable copies of the widget's initial discount/tax figures - the new
  // "Discount & Coupons" card lets the cashier adjust the discount % right
  // here (still the existing manual-percent mechanism, not real coupon
  // codes - see docs/future_features.md), refreshing these on change.
  late double discountPercent;
  Map<String, dynamic>? taxPreview;

  // Customer details - inline now (ported from the former
  // CustomerDetailsDialog popup), always visible instead of a dialog shown
  // only when confirming.
  final customerNameController = TextEditingController();
  final customerPhoneController = TextEditingController();
  List<Map<String, dynamic>> existingCustomers = [];
  List<String> suggestedNames = [];
  bool isSearchingCustomerName = false;

  // Inline zoom on the always-visible receipt (replaces the old separate
  // fullscreen "Preview" route - this screen's main view IS the zoomable
  // preview now, matching the mockup). Matches the mockup's own zoom
  // range/step (70-140%, step 10) and its CSS transform:scale() approach.
  double zoomPercent = 100;

  // Which content the right-hand (desktop) / preview (mobile) panel shows -
  // "bill" (the receipt) or "qr" (the static UPI deep-link QR, only
  // reachable while paymentMethod == "UPI"). Selecting UPI auto-switches
  // here; switching away from UPI switches back and clears the manual
  // confirmation below.
  String rightPanelTab = "bill";

  // Same static-deep-link-QR mechanism as the former UpiPaymentDialog popup
  // (see docs/future_features.md's payment-gateway note) - now shown
  // inline instead. No gateway means nothing calls back this app when the
  // customer actually pays, so the cashier has to see it land (their own
  // phone/bank SMS) and tap "Payment Received" themselves before the order
  // can be closed.
  bool upiPaymentConfirmed = false;
  final RestaurantService _restaurantService = RestaurantService();
  String? upiId;
  String _upiRestaurantName = "";
  bool isLoadingUpi = true;
  bool upiLoadFailed = false;

  final GlobalKey _mobileSetupSectionKey = GlobalKey();
  final ScrollController _mobileScrollController = ScrollController();

  @override
  void initState() {
    super.initState();

    discountPercent = widget.discountPercent;
    taxPreview = widget.taxPreview;
    customerNameController.text = widget.customerName ?? "";

    loadSeries();
    _loadExistingCustomer();
    _loadUpiDetails();

    customerPhoneController.addListener(_onCustomerPhoneChanged);
  }

  @override
  void dispose() {
    customerNameController.dispose();
    customerPhoneController.dispose();
    _mobileScrollController.dispose();
    super.dispose();
  }

  // ==========================================================
  // UPI / QR (ported from the former UpiPaymentDialog popup)
  // ==========================================================

  Future<void> _loadUpiDetails() async {
    try {
      final response = await _restaurantService.getRestaurantDetails();

      if (!mounted) return;

      if (response["status"] != true) {
        setState(() {
          isLoadingUpi = false;
          upiLoadFailed = true;
        });
        return;
      }

      final data = Map<String, dynamic>.from(response["data"]);
      final id = (data["upiId"] ?? "").toString().trim();

      setState(() {
        upiId = id.isEmpty ? null : id;
        _upiRestaurantName = (data["restaurantName"] ?? "").toString();
        isLoadingUpi = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoadingUpi = false;
        upiLoadFailed = true;
      });
    }
  }

  /// Standard UPI "intent" deep link - any UPI app opens straight to a
  /// pre-filled payment screen for this amount when it scans the QR built
  /// from this URI.
  String get _upiUri {
    final uri = Uri(
      scheme: "upi",
      host: "pay",
      queryParameters: {
        "pa": upiId!,
        "pn": _upiRestaurantName.isEmpty ? "Restaurant" : _upiRestaurantName,
        "am": _finalPayableAmount.toStringAsFixed(2),
        "cu": "INR",
        "tn": "Bill Payment",
      },
    );

    return uri.toString();
  }

  // ==========================================================
  // CUSTOMER LOOKUP (ported from the former CustomerDetailsDialog)
  // ==========================================================

  Future<void> _loadExistingCustomer() async {
    try {
      final response =
          await _billingService.getExistingCustomer(widget.runningOrderIds);

      if (response["status"] == true) {
        final mode = response["mode"];

        if (mode == "single") {
          final customer = response["customer"];
          customerPhoneController.text = customer["phone"] ?? "";

          if (customerNameController.text.trim().isEmpty) {
            customerNameController.text = customer["name"] ?? "";
          }
        } else if (mode == "multiple") {
          existingCustomers =
              List<Map<String, dynamic>>.from(response["customers"]);
        }
      }
    } catch (e) {
      debugPrint("_loadExistingCustomer: $e");
    }

    if (!mounted) return;
    setState(() {});
  }

  Future<void> _onCustomerPhoneChanged() async {
    final phone = customerPhoneController.text.trim();

    if (phone.length != 10) {
      if (suggestedNames.isNotEmpty) {
        setState(() => suggestedNames = []);
      }
      return;
    }

    setState(() => isSearchingCustomerName = true);

    try {
      final response = await _billingService.searchCustomerByPhone(phone);

      if (response["status"] == true) {
        suggestedNames = List<String>.from(response["data"]);
      }
    } catch (e) {
      debugPrint("searchCustomerByPhone: $e");
    }

    if (!mounted) return;
    setState(() => isSearchingCustomerName = false);
  }

  Future<void> unlockBillDate() async {
    final controller = TextEditingController();

    final result = await showDialog<bool>(
      context: context,
      builder: (_) {
        return Dialog(
          backgroundColor: _bgCard,
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
          child: Container(
            padding: const EdgeInsets.all(24),
            constraints: const BoxConstraints(maxWidth: 420),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.admin_panel_settings_outlined,
                    color: Colors.orange,
                    size: 32,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  "Authorization Required",
                  style: TextStyle(
                    color: _textPrimary,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  "Enter authorization password to modify the bill date.",
                  textAlign: TextAlign.center,
                  style: TextStyle(color: _textMuted),
                ),
                const SizedBox(height: 24),
                TextField(
                  controller: controller,
                  obscureText: true,
                  style: TextStyle(color: _textPrimary),
                  decoration: const InputDecoration(
                    labelText: "Authorization Password",
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: const Text("Cancel"),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(backgroundColor: _brand),
                        onPressed: () => Navigator.pop(
                          context,
                          controller.text == billDatePassword,
                        ),
                        icon: const Icon(Icons.verified_user_outlined, size: 18),
                        label: const Text("Verify"),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (result == true) {
      final pickedDate = await showDatePicker(
        context: context,
        initialDate: selectedBillDate,
        firstDate: DateTime(2020),
        lastDate: DateTime.now(),
      );

      if (pickedDate != null) {
        setState(() {
          selectedBillDate = pickedDate;
          isBillDateUnlocked = true;
        });
      }
    } else if (result == false) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Invalid password")),
      );
    }
  }

  double get _discountableTotal {
    double sum = 0;

    for (var item in widget.items) {
      final isDiscountEligible =
          item["discount"] == null || item["discount"].toString() == "1";

      if (!isDiscountEligible) continue;

      sum += (int.tryParse(item["quantity"].toString()) ?? 0) *
          (double.tryParse(item["price"].toString()) ?? 0);
    }

    return sum;
  }

  double get _nonDiscountableTotal {
    double sum = 0;

    for (var item in widget.items) {
      final isDiscountEligible =
          item["discount"] == null || item["discount"].toString() == "1";

      if (isDiscountEligible) continue;

      sum += (int.tryParse(item["quantity"].toString()) ?? 0) *
          (double.tryParse(item["price"].toString()) ?? 0);
    }

    return sum;
  }

  double get _discountAmt => _discountableTotal * discountPercent / 100;

  double get _grandTotal =>
      (_discountableTotal - _discountAmt) + _nonDiscountableTotal;

  /// The actual final amount owed - _grandTotal (net, after discount) plus
  /// whatever GST/VAT/round-off preview_bill.php computed, matching what
  /// generate_bill.php will actually save as billAmt. Payment (the QR,
  /// "Amount Payable") must always be this, not the pre-tax net total.
  double get _finalPayableAmount {
    final billAmt = taxPreview?["billAmt"];
    if (billAmt == null) return _grandTotal;
    return double.tryParse(billAmt.toString()) ?? _grandTotal;
  }

  Future<void> loadSeries() async {
    final data = await _billSeriesService.getSeries();

    if (!mounted) return;

    setState(() {
      seriesList = data;

      if (data.isNotEmpty) {
        selectedSeriesId = data.first["seriesId"];
        selectedSeriesName = data.first["seriesName"];
      }

      isLoadingSeries = false;
    });
  }

  Future<void> confirmAndClose() async {
    if (selectedSeriesId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "No bill series is configured for this restaurant. "
            "Ask an admin to add one before generating bills.",
          ),
        ),
      );
      return;
    }

    // No payment gateway, so nothing tells this app when the customer
    // actually pays - the cashier confirms it manually by tapping "Payment
    // Received" on the inline QR panel (sets upiPaymentConfirmed) before
    // the order can be closed.
    if (paymentMethod == "UPI" && !upiPaymentConfirmed) {
      setState(() {
        rightPanelTab = "qr";
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Confirm the UPI payment was received before closing the order.",
          ),
        ),
      );
      return;
    }

    setState(() {
      isClosingOrder = true;
    });

    try {
      // ===================
      // GENERATE BILL
      // ===================

      final response = await _billingService.generateBill(
        orderIds: widget.runningOrderIds,
        seriesId: selectedSeriesId!,
        paymentMethod: paymentMethod,
        customerName: customerNameController.text.trim(),
        customerPhone: customerPhoneController.text.trim(),
        billAmt: _finalPayableAmount,
        discountPercent: discountPercent,
        billDate: DateFormat("yyyy-MM-dd").format(selectedBillDate),
      );

      if (!mounted) {
        return;
      }

      if (response["status"] == true) {
        setState(() {
          generatedDocId = response["DocId"];
          generatedBillNumber = "${response["seriesName"]}/${response["billNo"]}";
        });

        if (!mounted) return;

        // Print the real, server-generated receipt (correct bill number
        // and bill date) automatically as soon as the bill exists, instead
        // of relying on the cashier to press Print separately - that's
        // what used to let a bill go out with a blank bill number and the
        // "Preview" placeholder still on it.
        await _printReceipt();

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Bill $generatedBillNumber generated")),
        );

        final ok = await CommonStatusDialog.show(
          context: context,
          type: DialogType.success,
          title: "Bill Generated",
          message: "Bill has been generated successfully.",
          buttonText: "Back to Dashboard",
        );

        if (ok == true && mounted) {
          Navigator.popUntil(context, (route) => route.isFirst);
        }
      } else {
        throw Exception(response["message"]);
      }
    } catch (e) {
      if (!mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }

    if (mounted) {
      setState(() {
        isClosingOrder = false;
      });
    }
  }

  Future<Uint8List> _buildPdf(PdfPageFormat format) async {
    // Once the bill actually exists on the server, print/preview the real
    // server-rendered receipt (correct bill number, bill date, discount)
    // instead of the local draft - guarantees what's shown/printed always
    // matches Bill Summary exactly.
    if (generatedDocId != null) {
      final response = await ApiClient.dio.get<List<int>>(
        "reports/generate_thermal.php",
        queryParameters: {"DocId": generatedDocId},
        options: Options(responseType: ResponseType.bytes),
      );

      return Uint8List.fromList(response.data ?? []);
    }

    final pdf = await PdfBillService.generateBill(
      items: widget.items,
      paymentMethod: paymentMethod,
      billNumber: generatedBillNumber ?? "",
      billDate: selectedBillDate,
      discountPercent: discountPercent,
      taxPreview: taxPreview,
    );

    return pdf.save();
  }

  // Print and Download both just save-and-open the same PDF bytes -
  // there's no meaningful difference between them without a real native
  // print spooler/share sheet (see docs/future_features.md), so both
  // buttons intentionally share this one action rather than faking two
  // different behaviors.
  Future<void> _printReceipt() async {
    if (isPreparingPdf) return;

    setState(() {
      isPreparingPdf = true;
    });

    try {
      final bytes = await _buildPdf(PdfPageFormat.roll80);

      await ReceiptDownloadService.openPdfBytes(
        bytes: bytes,
        fileNameHint: generatedBillNumber == null
            ? "Bill"
            : "Bill_${generatedBillNumber!.replaceAll('/', '_')}",
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }

    if (mounted) {
      setState(() {
        isPreparingPdf = false;
      });
    }
  }

  // ==========================================================
  // BUILD
  // ==========================================================

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final bool isNarrow = width < 900;

    // The sidebar is a fixed 480px on a roomy desktop window, but clamping
    // it to a share of the width below that keeps the receipt panel from
    // being squeezed to nothing (or the sidebar itself from overflowing
    // its own content) as the window is resized/minimized down toward the
    // 900px mobile-layout threshold.
    final double sidebarWidth = width < 1100 ? (width * 0.42).clamp(320, 480) : 480;

    return Scaffold(
      backgroundColor: _bgBase,
      body: SafeArea(
        child: Column(
          children: [
            _buildHeader(),
            Expanded(
              child: isNarrow
                  ? _buildMobileBody()
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        SizedBox(
                          width: sidebarWidth,
                          child: _buildSidebar(),
                        ),
                        Expanded(child: _buildReceiptPanel()),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  // ==========================================================
  // MOBILE BODY - a single continuous scroll (preview section, then the
  // Bill Setup & Tax cards), with a sticky quick-nav bar pinned above it
  // and the action bar pinned below. When UPI is selected, that sticky bar
  // becomes the Bill/QR Code content toggle for the preview section
  // instead (there's nothing to jump to - the preview IS the first thing
  // on screen), matching the two reference mobile screenshots.
  // ==========================================================

  Widget _buildMobileBody() {
    final bool isUpi = paymentMethod == "UPI";

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 0),
          child: isUpi ? _buildBillQrToggle() : _buildMobileNavBar(),
        ),
        Expanded(
          child: SingleChildScrollView(
            controller: _mobileScrollController,
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                SizedBox(
                  height: 640,
                  child: _buildReceiptPanel(stripToolbar: true),
                ),
                const SizedBox(height: 18),
                Container(
                  key: _mobileSetupSectionKey,
                  color: _asideBg,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "BILL CONFIGURATION",
                            style: TextStyle(
                              color: _textMuted,
                              fontSize: 11,
                              fontWeight: FontWeight.bold,
                              letterSpacing: .5,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Scrollable.ensureVisible(
                              _mobileSetupSectionKey.currentContext!,
                              duration: const Duration(milliseconds: 300),
                            ),
                            child: Text(
                              "Quick Settings",
                              style: TextStyle(color: _brand, fontSize: 11, fontWeight: FontWeight.w600),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _buildOrderMetaCard(),
                      const SizedBox(height: 14),
                      Row(
                        children: [
                          Expanded(child: _buildBillDateCard()),
                          const SizedBox(width: 14),
                          Expanded(child: _buildBillSeriesCard()),
                        ],
                      ),
                      const SizedBox(height: 14),
                      _buildPaymentMethodCard(),
                      const SizedBox(height: 14),
                      _buildCustomerAndKitchenCard(),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        _buildActionBar(),
      ],
    );
  }

  Widget _buildMobileNavBar() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: _bgPanel,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _bgBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: _segmentButton(
              label: "Receipt Preview",
              icon: Icons.receipt_long_outlined,
              selected: true,
              onTap: () => _mobileScrollController.animateTo(
                0,
                duration: const Duration(milliseconds: 300),
                curve: Curves.easeOut,
              ),
            ),
          ),
          Expanded(
            child: _segmentButton(
              label: "Bill Setup & Tax",
              icon: Icons.tune,
              selected: false,
              onTap: () => Scrollable.ensureVisible(
                _mobileSetupSectionKey.currentContext!,
                duration: const Duration(milliseconds: 300),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // HEADER
  // ==========================================================

  Widget _buildHeader() {
    final orderLabel = widget.runningOrderIds.isNotEmpty
        ? "Order #${widget.runningOrderIds.first}"
        : "Order";

    final tableLabel = widget.isCounterOrder
        ? "Takeaway"
        : "Table ${widget.tableNumber.toString().padLeft(2, '0')}";

    return Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 20),
      decoration: BoxDecoration(
        color: _bgPanel,
        border: Border(bottom: BorderSide(color: _bgBorder)),
      ),
      child: Row(
        children: [
          _headerIconButton(
            icon: Icons.arrow_back,
            onTap: () => Navigator.pop(context),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        "Bill Preview & Checkout",
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _textPrimary,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    if (generatedDocId != null) ...[
                      const SizedBox(width: 10),
                      _pill(
                        text: "Paid",
                        color: Colors.greenAccent.shade400,
                        dotLeading: true,
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    Flexible(
                      child: Text(
                        orderLabel,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: _textMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    _headerDot(),
                    Text(tableLabel, style: TextStyle(color: _textMuted, fontSize: 12)),
                    if (UserSession.restaurantName != null) ...[
                      _headerDot(),
                      Flexible(
                        child: Text(
                          UserSession.restaurantName!,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: _textFaint, fontSize: 12),
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          _headerIconButton(
            icon: _isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
            tooltip: _isDark ? "Switch to light mode" : "Switch to dark mode",
            onTap: () => ThemeController.toggle(context),
          ),
          const SizedBox(width: 10),
          _headerIconButton(
            icon: Icons.share_outlined,
            tooltip: "Share Bill",
            onTap: isPreparingPdf ? null : _printReceipt,
          ),
          const SizedBox(width: 10),
          _headerIconButton(
            icon: Icons.print_outlined,
            tooltip: "Quick Print",
            highlighted: true,
            onTap: isPreparingPdf ? null : _printReceipt,
          ),
        ],
      ),
    );
  }

  Widget _headerDot() => Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8),
        child: Container(
          width: 3,
          height: 3,
          decoration: BoxDecoration(
            color: _textFaint,
            shape: BoxShape.circle,
          ),
        ),
      );

  Widget _headerIconButton({
    required IconData icon,
    required VoidCallback? onTap,
    String? tooltip,
    bool highlighted = false,
  }) {
    final button = InkWell(
      borderRadius: BorderRadius.circular(12),
      onTap: onTap,
      child: Container(
        width: 40,
        height: 40,
        decoration: BoxDecoration(
          color: highlighted ? _brand.withOpacity(0.12) : _bgCard,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: highlighted ? _brand.withOpacity(0.3) : _bgBorder,
          ),
        ),
        child: Icon(
          icon,
          size: 19,
          color: highlighted ? _brand : _textMuted,
        ),
      ),
    );

    if (tooltip == null) return button;
    return Tooltip(message: tooltip, child: button);
  }

  Widget _pill({
    required String text,
    required Color color,
    bool dotLeading = false,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
      decoration: BoxDecoration(
        color: color.withOpacity(0.15),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dotLeading) ...[
            Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
            ),
            const SizedBox(width: 5),
          ],
          Text(
            text,
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // SIDEBAR
  // ==========================================================

  Widget _buildSidebar() {
    return Container(
      color: _asideBg,
      child: Column(
        children: [
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildOrderMetaCard(),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(child: _buildBillDateCard()),
                      const SizedBox(width: 14),
                      Expanded(child: _buildBillSeriesCard()),
                    ],
                  ),
                  const SizedBox(height: 14),
                  _buildPaymentMethodCard(),
                  const SizedBox(height: 14),
                  _buildCustomerAndKitchenCard(),
                ],
              ),
            ),
          ),
          _buildActionBar(),
        ],
      ),
    );
  }

  BoxDecoration _innerCardDecoration() {
    return BoxDecoration(
      color: _innerCard,
      border: Border.all(color: _bgBorder),
      borderRadius: BorderRadius.circular(14),
    );
  }

  Widget _buildOrderMetaCard() {
    final orderLabel = widget.runningOrderIds.isNotEmpty
        ? "Order #${widget.runningOrderIds.first}"
        : "Order";

    final tableLabel = widget.isCounterOrder
        ? "Takeaway"
        : "Table ${widget.tableNumber.toString().padLeft(2, '0')}";

    final timeLabel = widget.orderCreatedAt != null
        ? DateFormat("hh:mm a").format(widget.orderCreatedAt!)
        : "--:--";

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: _innerCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: _brand.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: _brand.withOpacity(0.2)),
                ),
                child: Icon(Icons.receipt_long, size: 16, color: _brand),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      "ACTIVE ORDER",
                      style: TextStyle(
                        color: _textMuted,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        letterSpacing: .5,
                      ),
                    ),
                    Text(
                      orderLabel,
                      style: TextStyle(
                        color: _textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                decoration: BoxDecoration(
                  color: _brand.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: _brand.withOpacity(0.3)),
                ),
                child: Text(
                  tableLabel,
                  style: TextStyle(
                    color: _brand.withOpacity(0.9),
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Divider(color: _bgBorder, height: 1),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _metaColumn(
                  "Waiter",
                  widget.waiterName ?? "—",
                  Icons.person,
                  _textMuted,
                ),
              ),
              Expanded(
                child: _metaColumn("Time", timeLabel, Icons.schedule, _textMuted),
              ),
              Expanded(
                child: _metaColumn(
                  "Service Type",
                  widget.isCounterOrder ? "Takeaway" : "Dine-In",
                  Icons.restaurant,
                  Colors.greenAccent.shade400,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _metaColumn(String label, String value, IconData icon, Color valueColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: TextStyle(color: _textMuted, fontSize: 10)),
        const SizedBox(height: 3),
        Row(
          children: [
            Icon(icon, size: 12, color: valueColor),
            const SizedBox(width: 3),
            Flexible(
              child: Text(
                value,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  color: valueColor,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildBillDateCard() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: _innerCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "BILL DATE",
                style: TextStyle(
                  color: _textMuted,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: .5,
                ),
              ),
              Icon(Icons.calendar_today_outlined, size: 15, color: _brand),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text(
                  DateFormat("dd-MM-yyyy").format(selectedBillDate),
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: _textPrimary,
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              InkWell(
                borderRadius: BorderRadius.circular(8),
                onTap: unlockBillDate,
                child: Container(
                  width: 26,
                  height: 26,
                  decoration: BoxDecoration(
                    color: _chipBg,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: _bgBorder),
                  ),
                  child: Icon(Icons.edit_outlined, size: 13, color: _textMuted),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBillSeriesCard() {
    return Container(
      padding: const EdgeInsets.all(13),
      decoration: _innerCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "BILL SERIES",
                style: TextStyle(
                  color: _textMuted,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: .5,
                ),
              ),
              Icon(Icons.confirmation_number_outlined, size: 15, color: _brand),
            ],
          ),
          const SizedBox(height: 10),
          if (isLoadingSeries)
            const SizedBox(
              height: 16,
              width: 16,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          else if (seriesList.isEmpty)
            Text(
              "None configured",
              style: TextStyle(color: Colors.red.shade300, fontSize: 12),
            )
          else
            InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: () => _showSeriesPicker(),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      selectedSeriesName,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        color: _textPrimary,
                        fontSize: 13,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      color: _chipBg,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: _bgBorder),
                    ),
                    child: Icon(Icons.expand_more, size: 16, color: _textMuted),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _showSeriesPicker() async {
    final picked = await showModalBottomSheet<Map<String, dynamic>>(
      context: context,
      backgroundColor: _bgCard,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: seriesList.map((series) {
              return ListTile(
                title: Text(
                  series["seriesName"],
                  style: TextStyle(color: _textPrimary),
                ),
                trailing: series["seriesId"] == selectedSeriesId
                    ? Icon(Icons.check, color: _brand)
                    : null,
                onTap: () => Navigator.pop(context, series),
              );
            }).toList(),
          ),
        );
      },
    );

    if (picked == null) return;

    setState(() {
      selectedSeriesId = picked["seriesId"];
      selectedSeriesName = picked["seriesName"];
    });
  }

  Widget _buildPaymentMethodCard() {
    Widget option({
      required String label,
      required IconData icon,
      required String value,
    }) {
      final bool selected = paymentMethod == value;

      return Expanded(
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => setState(() {
            paymentMethod = value;

            if (value == "UPI") {
              rightPanelTab = "qr";
            } else {
              rightPanelTab = "bill";
              upiPaymentConfirmed = false;
            }
          }),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            padding: const EdgeInsets.symmetric(vertical: 12),
            decoration: BoxDecoration(
              color: selected ? _brand : _chipBg,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: selected ? _brand.withOpacity(0.6) : _bgBorder,
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: _brand.withOpacity(0.3),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ]
                  : null,
            ),
            child: Column(
              children: [
                Icon(icon, size: 20, color: selected ? Colors.white : _textMuted),
                const SizedBox(height: 5),
                Text(
                  label,
                  style: TextStyle(
                    color: selected ? Colors.white : _textMuted,
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    final methodLongLabel = switch (paymentMethod) {
      "UPI" => "UPI / QR (Online)",
      "Card" => "Card Payment",
      _ => "Cash Payment",
    };

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _innerCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "PAYMENT METHOD",
                style: TextStyle(
                  color: _textMuted,
                  fontSize: 10,
                  fontWeight: FontWeight.bold,
                  letterSpacing: .5,
                ),
              ),
              Flexible(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                  decoration: BoxDecoration(
                    color: _brand.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: _brand.withOpacity(0.2)),
                  ),
                  child: Text(
                    methodLongLabel,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: _brand.withOpacity(0.9),
                      fontSize: 10,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              option(label: "Cash", icon: Icons.payments_outlined, value: "Cash"),
              const SizedBox(width: 8),
              option(label: "UPI / QR", icon: Icons.qr_code_scanner, value: "UPI"),
              const SizedBox(width: 8),
              option(label: "Card", icon: Icons.credit_card_outlined, value: "Card"),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildCustomerAndKitchenCard() {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: _innerCardDecoration(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "CUSTOMER DETAILS",
            style: TextStyle(
              color: _textMuted,
              fontSize: 10,
              fontWeight: FontWeight.bold,
              letterSpacing: .5,
            ),
          ),
          const SizedBox(height: 12),

          Text(
            "Customer Name",
            style: TextStyle(color: _textMuted, fontSize: 11.5, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          _darkField(
            controller: customerNameController,
            hint: "Optional",
            icon: Icons.person_outline,
          ),

          const SizedBox(height: 10),

          Text(
            "Customer Mobile (Receipt SMS)",
            style: TextStyle(color: _textMuted, fontSize: 11.5, fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          _darkField(
            controller: customerPhoneController,
            hint: "10-digit mobile number",
            icon: Icons.smartphone,
            keyboardType: TextInputType.phone,
            maxLength: 10,
            suffix: isSearchingCustomerName
                ? const Padding(
                    padding: EdgeInsets.all(10),
                    child: SizedBox(
                      height: 14,
                      width: 14,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : null,
          ),

          if (suggestedNames.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildSuggestionList(
              suggestedNames
                  .map((name) => (name: name, phone: null))
                  .toList(),
            ),
          ] else if (existingCustomers.isNotEmpty) ...[
            const SizedBox(height: 8),
            _buildSuggestionList(
              existingCustomers
                  .map((c) => (
                        name: c["name"].toString(),
                        phone: c["phone"]?.toString(),
                      ))
                  .toList(),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildSuggestionList(List<({String name, String? phone})> entries) {
    return Container(
      constraints: const BoxConstraints(maxHeight: 160),
      decoration: BoxDecoration(
        color: _asideBg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _bgBorder),
      ),
      child: ListView.separated(
        shrinkWrap: true,
        itemCount: entries.length,
        separatorBuilder: (_, __) => Divider(height: 1, color: _bgBorder),
        itemBuilder: (context, index) {
          final entry = entries[index];

          return ListTile(
            dense: true,
            leading: CircleAvatar(
              radius: 13,
              backgroundColor: _brand.withOpacity(0.2),
              child: Text(
                entry.name.isNotEmpty ? entry.name.substring(0, 1).toUpperCase() : "?",
                style: TextStyle(color: _brand, fontSize: 11, fontWeight: FontWeight.bold),
              ),
            ),
            title: Text(entry.name, style: TextStyle(color: _textPrimary, fontSize: 12.5)),
            subtitle: entry.phone != null
                ? Text(entry.phone!, style: TextStyle(color: _textMuted, fontSize: 11))
                : null,
            onTap: () {
              customerNameController.text = entry.name;
              if (entry.phone != null) {
                customerPhoneController.text = entry.phone!;
              }
              setState(() {
                suggestedNames = [];
              });
            },
          );
        },
      ),
    );
  }

  Widget _darkField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType? keyboardType,
    int? maxLength,
    Widget? suffix,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLength: maxLength,
      style: TextStyle(color: _textPrimary, fontSize: 13),
      decoration: InputDecoration(
        counterText: "",
        hintText: hint,
        hintStyle: TextStyle(color: _textFaint, fontSize: 12),
        prefixIcon: Icon(icon, size: 16, color: _textMuted),
        suffixIcon: suffix,
        filled: true,
        fillColor: _asideBg,
        contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: _bgBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: _bgBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide(color: _brand, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildActionBar() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _bgPanel,
        border: Border(top: BorderSide(color: _bgBorder)),
      ),
      child: Row(
        children: [
          Expanded(
            flex: 5,
            child: SizedBox(
              height: 48,
              child: OutlinedButton.icon(
                style: OutlinedButton.styleFrom(
                  backgroundColor: _chipBg,
                  side: BorderSide(color: _bgBorder),
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: (isPreparingPdf || generatedDocId == null) ? null : _printReceipt,
                icon: isPreparingPdf
                    ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Icon(Icons.print, size: 16, color: _textPrimary),
                label: Text(
                  "Print Bill",
                  style: TextStyle(color: _textPrimary, fontWeight: FontWeight.bold, fontSize: 12),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            flex: 7,
            child: SizedBox(
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: _brand,
                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                ),
                onPressed: (isClosingOrder || selectedSeriesId == null) ? null : confirmAndClose,
                icon: isClosingOrder
                    ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                      )
                    : const Icon(Icons.check_circle, size: 16, color: Colors.white),
                label: Text(
                  isClosingOrder ? "Closing Order..." : "Confirm & Close Order",
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 12),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // RECEIPT PANEL (right side)
  // ==========================================================

  // [stripToolbar] omits the top toggle/toolbar row entirely - used on
  // mobile, where that row is already shown once, pinned above this whole
  // panel (see _buildMobileBody), so it isn't duplicated inside the
  // scrollable preview section too.
  Widget _buildReceiptPanel({bool stripToolbar = false}) {
    final bool showQr = paymentMethod == "UPI" && rightPanelTab == "qr";

    return Container(
      color: _bgBase,
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          if (!stripToolbar) ...[
            if (paymentMethod == "UPI") ...[
              _buildBillQrToggle(),
              const SizedBox(height: 18),
            ] else ...[
              _buildReceiptToolbar(),
              const SizedBox(height: 18),
            ],
          ],
          Expanded(
            child: showQr
                ? Center(child: SingleChildScrollView(child: _buildQrPanel()))
                // PdfPreview manages its own internal scrolling/zoom view
                // and needs bounded constraints to lay itself out - it was
                // previously wrapped in a SingleChildScrollView (unbounded
                // height), which collapsed it to nothing. Zoom is applied
                // via maxPageWidth (how wide the rendered page is) instead
                // of a CSS-style Transform.scale, since that's what
                // actually works with PdfPreview's own layout.
                : PdfPreview(
                    key: ValueKey(
                      "${selectedBillDate.toIso8601String()}_$generatedDocId",
                    ),
                    build: _buildPdf,
                    useActions: false,
                    maxPageWidth: 320 * (zoomPercent / 100),
                    dpi: _thermalPreviewDpi,
                    canChangeOrientation: false,
                    canChangePageFormat: false,
                    canDebug: false,
                    scrollViewDecoration: BoxDecoration(color: _bgBase),
                  ),
          ),
        ],
      ),
    );
  }

  Widget _buildBillQrToggle() {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 420),
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: _bgPanel,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: _bgBorder),
      ),
      child: Row(
        children: [
          Expanded(
            child: _segmentButton(
              label: "Bill",
              icon: Icons.receipt_long_outlined,
              selected: rightPanelTab == "bill",
              onTap: () => setState(() => rightPanelTab = "bill"),
            ),
          ),
          Expanded(
            child: _segmentButton(
              label: "QR Code",
              icon: Icons.qr_code_2,
              selected: rightPanelTab == "qr",
              onTap: () => setState(() => rightPanelTab = "qr"),
            ),
          ),
        ],
      ),
    );
  }

  Widget _segmentButton({
    required String label,
    required IconData icon,
    required bool selected,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        padding: const EdgeInsets.symmetric(vertical: 9),
        decoration: BoxDecoration(
          color: selected ? _brand : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 15, color: selected ? Colors.white : _textMuted),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: selected ? Colors.white : _textMuted,
                fontSize: 12,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQrPanel() {
    final tableLabel = widget.isCounterOrder
        ? "Takeaway"
        : "Table ${widget.tableNumber.toString().padLeft(2, '0')}";

    final orderLabel = widget.runningOrderIds.isNotEmpty
        ? "Order #${widget.runningOrderIds.first}"
        : "Order";

    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(maxWidth: 420),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: _bgPanel,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: _bgBorder),
      ),
      child: isLoadingUpi
          ? const Padding(
              padding: EdgeInsets.symmetric(vertical: 60),
              child: Center(child: CircularProgressIndicator()),
            )
          : (upiLoadFailed || upiId == null)
              ? Padding(
                  padding: const EdgeInsets.symmetric(vertical: 40),
                  child: Column(
                    children: [
                      Icon(Icons.error_outline, color: Colors.orange.shade300, size: 32),
                      const SizedBox(height: 12),
                      Text(
                        upiLoadFailed
                            ? "Couldn't load payment details. Please try again."
                            : "No UPI ID is set up for this restaurant yet. "
                                "Ask an Admin to add one under Manage Restaurant.",
                        textAlign: TextAlign.center,
                        style: TextStyle(color: _textMuted, fontSize: 13),
                      ),
                    ],
                  ),
                )
              : Column(
                  children: [
                    Row(
                      children: [
                        Container(
                          width: 34,
                          height: 34,
                          decoration: BoxDecoration(
                            color: _brand,
                            borderRadius: BorderRadius.circular(9),
                          ),
                          child: const Icon(Icons.storefront, color: Colors.white, size: 17),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      _upiRestaurantName.isEmpty
                                          ? "Restaurant"
                                          : _upiRestaurantName,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        color: _textPrimary,
                                        fontSize: 13,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 6),
                                  _pill(text: "Active", color: Colors.greenAccent.shade400, dotLeading: true),
                                ],
                              ),
                              Text(
                                "$orderLabel • $tableLabel",
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(color: _textMuted, fontSize: 11),
                              ),
                            ],
                          ),
                        ),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          decoration: BoxDecoration(
                            color: _brand.withOpacity(0.12),
                            borderRadius: BorderRadius.circular(6),
                            border: Border.all(color: _brand.withOpacity(0.3)),
                          ),
                          child: Text(
                            "UPI Dynamic",
                            style: TextStyle(color: _brand.withOpacity(0.9), fontSize: 10, fontWeight: FontWeight.bold),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    Text(
                      "AMOUNT PAYABLE",
                      style: TextStyle(color: _textMuted, fontSize: 10, fontWeight: FontWeight.bold, letterSpacing: .5),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      "₹${_finalPayableAmount.toStringAsFixed(2)}",
                      style: TextStyle(color: _textPrimary, fontSize: 28, fontWeight: FontWeight.bold),
                    ),

                    const SizedBox(height: 18),

                    Container(
                      padding: const EdgeInsets.all(14),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          QrImageView(
                            data: _upiUri,
                            version: QrVersions.auto,
                            size: 200,
                            backgroundColor: Colors.white,
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: _brand,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: Colors.white, width: 2),
                            ),
                            child: const Text(
                              "UPI",
                              style: TextStyle(color: Colors.white, fontSize: 10, fontWeight: FontWeight.bold),
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          "VPA: ",
                          style: TextStyle(color: _textMuted, fontSize: 11),
                        ),
                        Flexible(
                          child: Text(
                            upiId!,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: _textPrimary, fontSize: 11, fontWeight: FontWeight.bold),
                          ),
                        ),
                        const SizedBox(width: 6),
                        InkWell(
                          borderRadius: BorderRadius.circular(6),
                          onTap: () {
                            Clipboard.setData(ClipboardData(text: upiId!));
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text("VPA copied")),
                            );
                          },
                          child: Icon(Icons.copy, size: 13, color: _textMuted),
                        ),
                      ],
                    ),

                    const SizedBox(height: 16),

                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.symmetric(vertical: 9),
                      decoration: BoxDecoration(
                        color: upiPaymentConfirmed
                            ? Colors.green.withOpacity(0.12)
                            : Colors.amber.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(20),
                        border: Border.all(
                          color: upiPaymentConfirmed
                              ? Colors.greenAccent.withOpacity(0.3)
                              : Colors.amber.withOpacity(0.3),
                        ),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 7,
                            height: 7,
                            decoration: BoxDecoration(
                              color: upiPaymentConfirmed ? Colors.greenAccent : Colors.amber,
                              shape: BoxShape.circle,
                            ),
                          ),
                          const SizedBox(width: 7),
                          Text(
                            upiPaymentConfirmed
                                ? "Payment Received"
                                : "Awaiting customer scan or payment...",
                            style: TextStyle(
                              color: upiPaymentConfirmed ? Colors.greenAccent.shade100 : Colors.amber.shade100,
                              fontSize: 11.5,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 20),

                    Text(
                      "SCAN & PAY USING ANY UPI APP",
                      style: TextStyle(color: _textMuted, fontSize: 9.5, fontWeight: FontWeight.bold, letterSpacing: .5),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      alignment: WrapAlignment.center,
                      spacing: 8,
                      runSpacing: 8,
                      children: const [
                        _UpiAppChip(label: "GPay"),
                        _UpiAppChip(label: "PhonePe"),
                        _UpiAppChip(label: "Paytm"),
                        _UpiAppChip(label: "BHIM UPI"),
                      ],
                    ),

                    const SizedBox(height: 20),

                    SizedBox(
                      width: double.infinity,
                      height: 44,
                      child: ElevatedButton.icon(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: upiPaymentConfirmed ? Colors.green.shade700 : _brand,
                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
                        ),
                        onPressed: upiPaymentConfirmed
                            ? null
                            : () => setState(() => upiPaymentConfirmed = true),
                        icon: const Icon(Icons.check_circle, size: 17, color: Colors.white),
                        label: Text(
                          upiPaymentConfirmed ? "Payment Confirmed" : "Payment Received",
                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 13),
                        ),
                      ),
                    ),
                  ],
                ),
    );
  }

  Widget _buildReceiptToolbar() {
    return Align(
      child: Container(
        padding: const EdgeInsets.all(6),
        decoration: BoxDecoration(
          color: _bgPanel,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: _bgBorder),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            _toolbarIconButton(
              icon: Icons.remove,
              tooltip: "Zoom Out",
              onTap: zoomPercent > 70
                  ? () => setState(() => zoomPercent -= 10)
                  : null,
            ),
            SizedBox(
              width: 44,
              child: Text(
                "${zoomPercent.toInt()}%",
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: _textPrimary,
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            _toolbarIconButton(
              icon: Icons.add,
              tooltip: "Zoom In",
              onTap: zoomPercent < 140
                  ? () => setState(() => zoomPercent += 10)
                  : null,
            ),
            Container(
              width: 1,
              height: 16,
              margin: const EdgeInsets.symmetric(horizontal: 6),
              color: _bgBorder,
            ),
            _toolbarIconButton(
              icon: Icons.download_outlined,
              tooltip: "Download PDF",
              highlighted: true,
              onTap: isPreparingPdf ? null : _printReceipt,
            ),
          ],
        ),
      ),
    );
  }

  Widget _toolbarIconButton({
    required IconData icon,
    required VoidCallback? onTap,
    String? tooltip,
    bool highlighted = false,
  }) {
    final button = InkWell(
      borderRadius: BorderRadius.circular(8),
      onTap: onTap,
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: _chipBg,
          borderRadius: BorderRadius.circular(8),
          border: Border.all(color: _bgBorder),
        ),
        child: Icon(
          icon,
          size: 14,
          color: highlighted ? _brand.withOpacity(0.9) : _textMuted,
        ),
      ),
    );

    if (tooltip == null) return button;
    return Tooltip(message: tooltip, child: button);
  }
}

/// Static label chip - these 4 UPI apps aren't wired to anything (no
/// app-specific deep link differences for a standard "upi://pay" intent),
/// just the mockup's "supported apps" row rendered without needing brand
/// logo assets.
class _UpiAppChip extends StatelessWidget {
  final String label;

  const _UpiAppChip({required this.label});

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isDark ? AppColors.darkChipBg : AppColors.lightChipBg,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(
          color: isDark ? AppColors.darkBgBorder : AppColors.lightBgBorder,
        ),
      ),
      child: Text(
        label,
        style: TextStyle(
          color: isDark ? AppColors.darkTextMuted : AppColors.lightTextMuted,
          fontSize: 10.5,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
