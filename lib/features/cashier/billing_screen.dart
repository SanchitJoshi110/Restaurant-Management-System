import 'dart:async';

import 'package:flutter/material.dart';
import 'package:restaurant_management/common_app_bar.dart';

import '../../services/billing_service.dart';
import '../../services/order_fetch_service.dart';
import '../../services/table_service.dart';
import '../billing/bill_preview_scree.dart';

class BillingScreen extends StatefulWidget {
  final int tableId;
  final int tableNumber;
  final int orderId;
  final bool isCounterOrder;
  final String tableStatus;

  const BillingScreen({
    super.key,
    required this.tableId,
    required this.tableNumber,
    required this.orderId,
    required this.isCounterOrder,
    required this.tableStatus,
  });

  @override
  State<BillingScreen> createState() => _BillingScreenState();
}

/// `orders.createdAt` is now written explicitly by create_order.php /
/// place_customer_order.php via trustedNowString() (Asia/Kolkata,
/// verified against an external clock - see restaurant_api/
/// trusted_time.php) instead of the table's own DEFAULT CURRENT_TIMESTAMP,
/// which used this host's misconfigured (UTC) clock. The stored string is
/// already the correct local wall-clock time, so it's parsed as plain
/// local time here - same convention as trustedParseStored() on the PHP
/// side for anything trustedNowString() wrote.
DateTime? _parseServerCreatedAt(dynamic raw) {
  final str = raw?.toString();
  if (str == null || str.isEmpty) return null;

  return DateTime.tryParse(str);
}

class _BillingScreenState extends State<BillingScreen> {
  final OrderFetchService _orderFetchService = OrderFetchService();
  final TableService _tableService = TableService();
  final BillingService _billingService = BillingService();

  bool isLoading = true;
  List<int> runningOrderIds = [];

  List<Map<String, dynamic>> items = [];
  String? waiterName;
  String? customerName;
  DateTime? orderCreatedAt;

  final TextEditingController discountPercentController =
      TextEditingController(text: "0");
  double discountPercent = 0;

  Map<String, dynamic>? taxPreview;
  // Starts true (not false) so the very first frame shows a spinner
  // instead of _buildTaxBreakdown's "nothing loaded yet" branch collapsing
  // to a zero-size SizedBox - that made a genuinely stuck/never-called
  // preview fetch look identical to an invisible widget with no way to
  // tell the two apart.
  bool isLoadingTaxPreview = true;
  Timer? _taxPreviewDebounce;

  @override
  void initState() {
    super.initState();
    loadOrder();
  }

  String? taxPreviewError;

  Future<void> _loadTaxPreview() async {
    if (runningOrderIds.isEmpty) {
      setState(() {
        isLoadingTaxPreview = false;
        taxPreviewError = "No orders to preview";
      });
      return;
    }

    setState(() {
      isLoadingTaxPreview = true;
      taxPreviewError = null;
    });

    final response = await _billingService.previewBill(
      orderIds: runningOrderIds,
      discountPercent: discountPercent,
    );

    if (!mounted) return;

    setState(() {
      if (response["status"] == true) {
        taxPreview = response;
      } else {
        taxPreview = null;
        taxPreviewError = response["message"]?.toString() ??
            "Failed to load tax breakdown";
      }
      isLoadingTaxPreview = false;
    });
  }


  Future<void> loadOrder() async {

    final response =

    widget.isCounterOrder

        ? await _orderFetchService
        .getOrderById(
        widget.orderId)

        : await _orderFetchService
        .getMergedTableOrders(
        widget.tableId);

    if (response["status"] == true) {

      items.clear();

      // 🥡 COUNTER TAKEAWAY

      if (widget.isCounterOrder) {

        runningOrderIds = [response["orderId"]];

        customerName =
        response["customerName"];

        waiterName =
        response["waiterName"];

        orderCreatedAt = _parseServerCreatedAt(response["createdAt"]);

        List orderItems =
          response["items"];

        for (var item in orderItems) {

          items.add(
            Map<String, dynamic>.from(
                item),
          );
        }
      }

      // 🍽 MERGED TABLE ORDERS

      else {

        List orders =
          response["orders"];

        for (var order in orders) {

          if (

          customerName == null ||

              customerName!.trim().isEmpty

          ) {

            customerName =

            order["customerName"];

          }

          if (
            waiterName == null ||
                waiterName!.trim().isEmpty
          ) {

            waiterName = order["waiterName"];
          }

          // Orders already arrive earliest-first (get_running_orders.php
          // orders by createdAt ASC), so the first one encountered is this
          // table's actual service start time.
          orderCreatedAt ??= _parseServerCreatedAt(order["createdAt"]);

          runningOrderIds.add(
            order["orderId"],
          );

          List orderItems =
            order["items"] ?? [];

          for (var item in orderItems) {

            items.add(
              Map<String, dynamic>.from(
                  item),
            );
          }
        }
      }
    }

    setState(() {

      isLoading = false;
    });

    _loadTaxPreview();
  }

  double get discountableTotal {
    double sum = 0;

    for (var item in items) {
      final isDiscountEligible =
          item["discount"] == null ||
              item["discount"].toString() == "1";

      if (!isDiscountEligible) continue;

      double price =
          double.tryParse(item["price"].toString()) ?? 0.0;

      int qty =
          int.tryParse(item["quantity"].toString()) ?? 0;

      sum += price * qty;
    }

    return sum;
  }

  double get nonDiscountableTotal {
    double sum = 0;

    for (var item in items) {
      final isDiscountEligible =
          item["discount"] == null ||
              item["discount"].toString() == "1";

      if (isDiscountEligible) continue;

      double price =
          double.tryParse(item["price"].toString()) ?? 0.0;

      int qty =
          int.tryParse(item["quantity"].toString()) ?? 0;

      sum += price * qty;
    }

    return sum;
  }

  double get discountAmt =>
      discountableTotal * discountPercent / 100;

  double get total =>
      (discountableTotal - discountAmt) + nonDiscountableTotal;

  void _onDiscountPercentChanged(String value) {
    double pct = double.tryParse(value) ?? 0;

    if (pct < 0) pct = 0;
    if (pct > 100) pct = 100;

    setState(() {
      discountPercent = pct;
    });

    _taxPreviewDebounce?.cancel();
    _taxPreviewDebounce = Timer(
      const Duration(milliseconds: 400),
      _loadTaxPreview,
    );
  }

  Widget _buildDiscountSection(ThemeData theme) {
    // Discount % + Discount Applied share one highlighted band (top-rounded
    // here, bottom-rounded by _buildTaxBreakdown's first row) so together
    // they read as a single grouped card - same sequence as before, just
    // visually banded instead of three plain rows.
    final bandColor = theme.colorScheme.primary.withOpacity(0.06);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        // 1. Net Total (all items, before discount)
        Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Net Total", style: theme.textTheme.bodyMedium),
              Text(
                "₹${(discountableTotal + nonDiscountableTotal).toStringAsFixed(2)}",
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),

        // 2. Discount % textbox
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
          decoration: BoxDecoration(
            color: bandColor,
            borderRadius: const BorderRadius.vertical(
              top: Radius.circular(14),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Discount %",
                style: theme.textTheme.bodyMedium,
              ),
              SizedBox(
                width: 84,
                height: 36,
                child: TextField(
                  controller: discountPercentController,
                  keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
                  textAlign: TextAlign.right,
                  style: theme.textTheme.bodyMedium,
                  decoration: InputDecoration(
                    isDense: true,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 10,
                    ),
                    filled: true,
                    fillColor: theme.cardColor,
                    suffixText: "%",
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  onChanged: _onDiscountPercentChanged,
                ),
              ),
            ],
          ),
        ),

        // 3. Discount Applied
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
          color: bandColor,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Discount Applied",
                style: theme.textTheme.bodyMedium,
              ),
              Text(
                "-₹${discountAmt.toStringAsFixed(2)}",
                style: TextStyle(
                  color: Colors.green.shade700,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildTaxBreakdown(ThemeData theme) {
    if (isLoadingTaxPreview && taxPreview == null) {
      return const Padding(
        padding: EdgeInsets.only(bottom: 12),
        child: SizedBox(
          height: 16,
          width: 16,
          child: CircularProgressIndicator(strokeWidth: 2),
        ),
      );
    }

    final preview = taxPreview;
    if (preview == null) {
      if (taxPreviewError == null) return const SizedBox();

      return Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: Row(
          children: [
            Icon(Icons.error_outline,
                size: 16, color: Colors.red.shade700),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                "Tax breakdown unavailable: $taxPreviewError",
                style: TextStyle(
                  color: Colors.red.shade700,
                  fontSize: 12,
                ),
              ),
            ),
            TextButton(
              onPressed: _loadTaxPreview,
              child: const Text("Retry"),
            ),
          ],
        ),
      );
    }

    // Plain tax-line row; indented ones (CGST/SGST) get a tree connector
    // and a muted color to read as a breakdown of the GST line above them.
    Widget row(
      String label,
      num amount, {
      Color? color,
      bool indented = false,
    }) {
      final labelColor =
          indented ? theme.colorScheme.onSurfaceVariant : null;

      return Padding(
        padding: EdgeInsets.only(bottom: 6, left: indented ? 14 : 0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              indented ? "└ $label" : label,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: labelColor,
                fontSize: indented ? 13 : null,
              ),
            ),
            Text(
              "₹${amount.toStringAsFixed(2)}",
              style: TextStyle(
                fontWeight: indented ? FontWeight.w500 : FontWeight.w600,
                fontSize: indented ? 13 : null,
                color: color ?? labelColor,
              ),
            ),
          ],
        ),
      );
    }

    final gstPer = preview["gstPer"];
    final vatPer = preview["vatPer"];
    final roAmt = (preview["roAmt"] as num?) ?? 0;
    final netAmt = (preview["netAmt"] as num?) ?? 0;

    // Combined VAT + its surcharge, shown as one line with an effective
    // rate (e.g. 13% VAT + a 10% surcharge on that VAT displays as
    // "VAT @14.30%"), matching the printed bill.
    const vatSurchargeRate = 10;
    num? vatDisplayPer;
    num vatDisplayAmt = 0;
    if (vatPer != null) {
      final vatPerNum = vatPer as num;
      vatDisplayPer = vatPerNum + (vatPerNum * vatSurchargeRate / 100);
      vatDisplayAmt = ((preview["vatAmt"] as num?) ?? 0) +
          ((preview["surAmt"] as num?) ?? 0);
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        // Bottom half of the highlighted band _buildDiscountSection starts.
        Container(
          width: double.infinity,
          padding: const EdgeInsets.fromLTRB(14, 4, 14, 12),
          margin: const EdgeInsets.only(bottom: 14),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.06),
            borderRadius: const BorderRadius.vertical(
              bottom: Radius.circular(14),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Total Amount After Discount",
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                "₹${netAmt.toStringAsFixed(2)}",
                style: theme.textTheme.bodyMedium?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
        ),

        if (gstPer != null) ...[
          row("GST @$gstPer%", preview["gstAmt"] as num),
          row(
            "CGST @${preview["cgstRate"]}%",
            preview["cgstAmt"] as num,
            indented: true,
          ),
          row(
            "SGST @${preview["sgstRate"]}%",
            preview["sgstAmt"] as num,
            indented: true,
          ),
        ],
        if (vatDisplayPer != null)
          row(
            "VAT @${vatDisplayPer.toStringAsFixed(2)}%",
            vatDisplayAmt,
          ),
        Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text("Round Off", style: theme.textTheme.bodyMedium),
              Text(
                "${roAmt >= 0 ? "+" : "-"}₹${roAmt.abs().toStringAsFixed(2)}",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: roAmt >= 0
                      ? Colors.green.shade700
                      : Colors.red.shade700,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
      ],
    );
  }

  @override
  void dispose() {
    discountPercentController.dispose();
    _taxPreviewDebounce?.cancel();
    super.dispose();
  }

  // Payment method is no longer chosen here - the redesigned Bill Preview
  // & Checkout screen (bill_preview_scree.dart) owns that choice inline
  // now, matching the new UI. This just hands off everything that screen
  // needs and lets it take over.
  void proceedToBillPreview() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => BillPreviewScreen(
          items: items,
          runningOrderIds: runningOrderIds,
          customerName: customerName,
          discountPercent: discountPercent,
          taxPreview: taxPreview,
          waiterName: waiterName,
          orderCreatedAt: orderCreatedAt,
          tableNumber: widget.tableNumber,
          isCounterOrder: widget.isCounterOrder,
        ),
      ),
    );
  }

  Future<void> unlockTable() async {

    try {

      final response =
      await _tableService.unlockTable(widget.tableId);

      if (response["status"] == true) {

        if (!mounted) return;

        ScaffoldMessenger.of(context)
            .showSnackBar(

          const SnackBar(
            content:
            Text("Table unlocked"),
          ),
        );

        Navigator.pop(context);
      }

    } catch (e) {

      ScaffoldMessenger.of(context)
          .showSnackBar(

        SnackBar(
          content: Text(e.toString()),
        ),
      );
    }
  }

  Widget _buildMobileLayout() {
    final theme = Theme.of(context);

    return Column(
      children: [

        // 👨‍🍳 WAITER INFO
        if (waiterName != null)
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(14),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.05),
                    blurRadius: 8,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),

              child: Row(
                children: [
                  Icon(
                    Icons.person_outline,
                    color: theme.colorScheme.primary,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    "Waiter: $waiterName",
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ),

        // 🍽 ITEMS
        Expanded(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: _buildItemsList(),
          ),
        ),

        // 💳 TOTAL SECTION
        _buildTotalSection(),

      ],
    );
  }

  Widget _buildDesktopLayout() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [

          // 🍽 LEFT SIDE - ITEMS
          Expanded(
            flex: 3,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(
                        isDark ? 0.35 : 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: _buildItemsList(),
            ),
          ),

          const SizedBox(width: 16),

          // 💳 RIGHT SIDE - BILL SUMMARY
          Expanded(
            flex: 2,
            child: Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius: BorderRadius.circular(20),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(
                        isDark ? 0.35 : 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),

              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // 👨‍🍳 WAITER
                  if (waiterName != null)
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 10,
                      ),
                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary
                            .withOpacity(0.08),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Row(
                        children: [
                          Icon(
                            Icons.person_outline,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              "Waiter: $waiterName",
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 30),

                  // 🧾 TITLE
                  Text(
                    "Bill Summary",
                    style: theme.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 25),

                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildDiscountSection(theme),
                      _buildTaxBreakdown(theme),
                    ],
                  ),

                  const Spacer(),

                  _buildGrandTotal(theme),

                  const SizedBox(height: 16),

                  // 🔘 SETTLE BILL BUTTON
                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: ElevatedButton.icon(
                      onPressed: proceedToBillPreview,
                      icon: const Icon(Icons.point_of_sale_outlined),
                      label: const Text(
                        "Settle Bill",
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 16,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }


  Widget _buildItemsList() {
    final theme = Theme.of(context);

    if (items.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [

            Icon(
              Icons.receipt_long_outlined,
              size: 60,
              color: theme.colorScheme.onSurfaceVariant,
            ),

            const SizedBox(height: 16),

            Text(
              "No items found",
              style: theme.textTheme.titleMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ],
        ),
      );
    }

    final headerStyle = theme.textTheme.labelSmall?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontWeight: FontWeight.w700,
      letterSpacing: .5,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [

        // 🏷 HEADER ROW
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
          child: Row(
            children: [
              Expanded(
                flex: 4,
                child: Text("ITEM", style: headerStyle),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  "PORTION",
                  textAlign: TextAlign.center,
                  style: headerStyle,
                ),
              ),
              Expanded(
                child: Text(
                  "QTY",
                  textAlign: TextAlign.center,
                  style: headerStyle,
                ),
              ),
              Expanded(
                flex: 2,
                child: Text(
                  "PRICE",
                  textAlign: TextAlign.right,
                  style: headerStyle,
                ),
              ),
            ],
          ),
        ),

        Divider(height: 1, color: theme.dividerColor.withOpacity(0.4)),

        // 🍽 ITEM ROWS
        Expanded(
          child: ListView.separated(
            itemCount: items.length,

            separatorBuilder: (_, __) => Divider(
              height: 1,
              color: theme.dividerColor.withOpacity(0.15),
            ),

            itemBuilder: (context, index) {

              final item = items[index];

              final double price =
                  double.tryParse(item["price"].toString()) ?? 0;

              final int qty =
                  int.tryParse(item["quantity"].toString()) ?? 0;

              final double lineTotal = price * qty;

              return Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 14,
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [

                    // ITEM NAME
                    Expanded(
                      flex: 4,
                      child: Text(
                        item["itemName"],
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                          color: theme.colorScheme.primary,
                        ),
                      ),
                    ),

                    // PORTION
                    Expanded(
                      flex: 2,
                      child: Text(
                        item["portionType"] ?? "",
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),

                    // QTY BADGE
                    Expanded(
                      child: Center(
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: theme.colorScheme.primary
                                .withOpacity(0.12),
                            borderRadius: BorderRadius.circular(8),
                          ),
                          child: Text(
                            "$qty",
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: theme.colorScheme.primary,
                            ),
                          ),
                        ),
                      ),
                    ),

                    // PRICE
                    Expanded(
                      flex: 2,
                      child: Text(
                        "₹${lineTotal.toStringAsFixed(2)}",
                        textAlign: TextAlign.right,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildTotalSection() {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: theme.cardColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, -3),
          ),
        ],
      ),

      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [

          _buildDiscountSection(theme),

          _buildTaxBreakdown(theme),

          _buildGrandTotal(theme),

          const SizedBox(height: 16),

          // 🔘 SETTLE BILL BUTTON
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton.icon(
              onPressed: proceedToBillPreview,
              icon: const Icon(Icons.point_of_sale_outlined),
              label: const Text(
                "Settle Bill",
                style: TextStyle(
                  fontWeight: FontWeight.w600,
                  fontSize: 16,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildGrandTotal(ThemeData theme) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Divider(color: theme.dividerColor.withOpacity(0.4)),
        const SizedBox(height: 4),
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  "GRAND TOTAL",
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  "Includes all taxes",
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
            Text(
              taxPreview != null
                  ? "₹${(taxPreview!["billAmt"] as num).toStringAsFixed(0)}"
                  : "₹${total.toStringAsFixed(2)}",
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: theme.colorScheme.primary,
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final bool isDesktop = width >= 800;

    return Scaffold(
      appBar: CommonAppBar(
        title: "Table ${widget.tableNumber} - Billing",

        actions: [

          // 🔓 UNLOCK TABLE

          if (!widget.isCounterOrder &&
              widget.tableStatus == "Billing")
                Padding(
                  padding: const EdgeInsets.only(right: 12),

                  child: Tooltip(
                    message: "Unlock Table",

                    child: InkWell(
                      borderRadius: BorderRadius.circular(14),

                      onTap: unlockTable,

                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),

                        decoration: BoxDecoration(
                          color: Colors.orange.withOpacity(0.12),

                          borderRadius:
                          BorderRadius.circular(14),

                          border: Border.all(
                            color:
                            Colors.orange.withOpacity(0.25),
                          ),
                        ),

                        child: Row(
                          children: const [

                            Icon(
                              Icons.lock_open,
                              color: Colors.orange,
                              size: 20,
                            ),

                            SizedBox(width: 8),

                            Text(
                              "Unlock",
                              style: TextStyle(
                                color: Colors.orange,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
        ],
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: isDesktop
            ? _buildDesktopLayout()
            : _buildMobileLayout(),

      ),

    );
  }

}