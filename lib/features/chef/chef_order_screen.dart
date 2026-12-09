import 'dart:async';

import 'package:flutter/material.dart';
import 'package:restaurant_management/common_app_bar.dart';

import '../../services/kitchen_service.dart';

class ChefOrderScreen extends StatefulWidget {

  final int tableId;
  final int tableNumber;
  final int orderId;
  final bool isCounterOrder;

  const ChefOrderScreen({
    super.key,
    required this.tableId,
    required this.tableNumber,
    required this.orderId,
    required this.isCounterOrder,
  });

  @override
  State<ChefOrderScreen> createState() =>
      _ChefOrderScreenState();
}

class _ChefOrderScreenState
    extends State<ChefOrderScreen> {

  final KitchenService _kitchenService = KitchenService();

  bool isLoading = true;

  List items = [];

  String instruction = "";

  String currentKitchenStatus = "NEW";
  Timer? _refreshTimer;

  @override
  void initState() {
    super.initState();
    fetchOrderDetails();
    _refreshTimer = Timer.periodic(

      const Duration(seconds: 5),

          (_) {

        fetchOrderDetails();
      },
    );
  }

  @override
  void dispose() {

    _refreshTimer?.cancel();

     // clearChefBadge();


    super.dispose();
  }

  Future<void> fetchOrderDetails() async {

    try {

      final response = await _kitchenService.getOrderDetails(
        isCounterOrder: widget.isCounterOrder,
        orderId: widget.orderId,
        tableId: widget.tableId,
      );

      if (response["status"] == true) {

        if (!mounted) return;

        setState(() {
          items = response["items"];

          instruction =
              response["instruction"]?.toString() ?? "";

          currentKitchenStatus =
              response["kitchenStatus"]
                  ?.toString() ?? "NEW";

          isLoading = false;
        });

        clearChefBadge();
      }

    } catch (e) {

      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> clearChefBadge() async {
    try {
      await _kitchenService.clearChefBadge(
        isCounterOrder: widget.isCounterOrder,
        orderId: widget.orderId,
        tableId: widget.tableId,
      );
    } catch (_) {}
  }

  /// Clears one item's "new"/"+qty"/"-qty" badge - called when the chef
  /// taps that specific item, not in bulk like the waiter's Update Order.
  Future<void> _clearItemBadge(Map item) async {
    final int orderItemId = int.tryParse(item["id"].toString()) ?? 0;
    final int currentChangeType =
        int.tryParse(item["chefChangeType"].toString()) ?? 0;

    if (orderItemId <= 0 || currentChangeType == 0) return;

    setState(() {
      item["chefChangeType"] = 0;
    });

    try {
      await _kitchenService.clearItemChefBadge(orderItemId);
    } catch (_) {
      // Next 5s poll will resync if this silently failed.
    }
  }

  Future<void> updateKitchenStatus(
      String status) async {

    try {

      final response = await _kitchenService.updateKitchenStatus(
        isCounterOrder: widget.isCounterOrder,
        orderId: widget.orderId,
        tableId: widget.tableId,
        status: status,
      );

      if (!mounted) return;

      if (response["status"] == true) {

        setState(() {
          currentKitchenStatus = status;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              "Marked as $status",
            ),
          ),
        );
        Navigator.pop(context);
      }

    } catch (e) {

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final width = MediaQuery.of(context).size.width;
    final bool isDesktop = width >= 900;

    return Scaffold(
      appBar: CommonAppBar(
        title: "Table ${widget.tableNumber}",
        actions: isDesktop
            ? [
                IconButton(
                  tooltip: "Refresh",
                  icon: const Icon(Icons.refresh),
                  onPressed: isLoading ? null : fetchOrderDetails,
                ),
              ]
            : null,
      ),
      // AppBar(
      //   title: Text(
      //     "Table ${widget.tableNumber}",
      //     style: const TextStyle(
      //       fontWeight: FontWeight.w600,
      //     ),
      //   ),
      //   centerTitle: true,
      // ),

      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )

          : RefreshIndicator(
        onRefresh: fetchOrderDetails,

        child: ListView(
          padding: EdgeInsets.symmetric(
            horizontal: isDesktop ? 40 : 16,
            vertical: 20,
          ),

          children: [

            // 🔥 SPECIAL INSTRUCTION
            if (instruction.isNotEmpty)

              Container(
                padding: const EdgeInsets.all(20),

                decoration: BoxDecoration(
                  color: Colors.orange
                      .withOpacity(0.08),

                  borderRadius:
                  BorderRadius.circular(20),

                  border: Border.all(
                    color: Colors.orange
                        .withOpacity(0.25),
                  ),

                  boxShadow: [
                    BoxShadow(
                      color: Colors.black
                          .withOpacity(
                          isDark
                              ? 0.35
                              : 0.04),

                      blurRadius: 8,
                      offset:
                      const Offset(0, 4),
                    ),
                  ],
                ),

                child: Column(
                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  children: [

                    // 🔶 HEADER
                    Row(
                      children: [

                        Container(
                          padding:
                          const EdgeInsets
                              .all(10),

                          decoration:
                          BoxDecoration(
                            color: Colors.orange
                                .withOpacity(
                                0.12),

                            borderRadius:
                            BorderRadius
                                .circular(
                                12),
                          ),

                          child: const Icon(
                            Icons.info_outline,
                            color:
                            Colors.orange,
                          ),
                        ),

                        const SizedBox(width: 14),

                        Text(
                          "Special Instruction",

                          style: theme
                              .textTheme
                              .titleMedium
                              ?.copyWith(
                            fontWeight:
                            FontWeight
                                .bold,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 18),

                    // 📝 INSTRUCTION TEXT
                    Text(
                      instruction,

                      style: theme
                          .textTheme
                          .bodyLarge
                          ?.copyWith(
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),

            if (instruction.isNotEmpty)
              const SizedBox(height: 30),

            // 🍽 ORDER ITEMS TITLE
            Text(
              "Order Items",

              style: theme.textTheme.titleLarge
                  ?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 18),

            // 📋 ITEMS
            ...items.map((item) {

              final bool isCancelled = item["isCancelled"] == true;

              final int changeType =
                  int.tryParse(item["chefChangeType"].toString()) ?? 0;

              // Below 900px, ListTile's leading/title/subtitle/trailing
              // layout doesn't leave the subtitle row (order-type chip +
              // description) enough width, causing overflow - a compact
              // Row/Wrap-based card fits phone widths properly instead.
              // Desktop keeps the ListTile layout unchanged.
              if (!isDesktop) {
                return _buildItemCardMobile(
                  item,
                  isCancelled,
                  changeType,
                  theme,
                  isDark,
                );
              }

              return InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: changeType == 0
                    ? null
                    : () => _clearItemBadge(item),
                child: Container(
                margin:
                const EdgeInsets.only(
                    bottom: 14),

                decoration: BoxDecoration(
                  color:

                  isCancelled

                      ? Colors.red.withOpacity(
                      isDark ? 0.15 : 0.08)

                      : theme.cardColor,

                  borderRadius:
                  BorderRadius.circular(
                      20),

                  boxShadow: [
                    BoxShadow(
                      color: Colors.black
                          .withOpacity(
                          isDark
                              ? 0.35
                              : 0.05),

                      blurRadius: 8,
                      offset:
                      const Offset(0, 4),
                    ),
                  ],
                ),

                child: ListTile(
                  contentPadding:
                  const EdgeInsets.symmetric(
                    horizontal: 18,
                    vertical: 12,
                  ),

                  // 🍔 ITEM ICON
                  leading: Container(
                    padding:
                    const EdgeInsets.all(12),

                    decoration: BoxDecoration(
                      color: theme
                          .colorScheme.primary
                          .withOpacity(0.1),

                      borderRadius:
                      BorderRadius.circular(
                          14),
                    ),

                    child: Icon(

                      isCancelled

                          ? Icons.cancel

                          : Icons.fastfood,

                      color:

                      isCancelled

                          ? Colors.red

                          : theme.colorScheme.primary,
                    ),
                  ),

                  // 📄 ITEM NAME
                  title: Row(
                    children: [

                      Expanded(
                        child: Text(
                          isCancelled
                              ? "${item["itemName"]} (${item["portionType"]}) (Cancelled)"
                              : "${item["itemName"]} (${item["portionType"]})",
                          style: theme.textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: isCancelled ? Colors.red : null,
                          ),
                        ),
                      ),

                      if (!isCancelled && changeType != 0)
                        _buildChangeBadge(changeType),

                    ],
                  ),

                  subtitle: Padding(

                    padding: const EdgeInsets.only(
                      top: 6,
                    ),

                    child: Row(

                      children: [

                        // 🏷 ORDER TYPE

                        Container(

                          padding:
                          const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 5,
                          ),

                          decoration: BoxDecoration(

                            color:
                            item["orderType"] ==
                                "Takeaway"

                                ? Colors.orange
                                .withOpacity(0.12)

                                : Colors.green
                                .withOpacity(0.12),

                            borderRadius:
                            BorderRadius.circular(
                                20),
                          ),

                          child: Text(

                            item["orderType"],

                            style: TextStyle(

                              color:
                              item["orderType"] ==
                                  "Takeaway"

                                  ? Colors.orange

                                  : Colors.green,

                              fontWeight:
                              FontWeight.bold,

                              fontSize: 11,
                            ),
                          ),
                        ),

                        const SizedBox(width: 10),

                        Text(
                          isCancelled

                              ? "Cancelled item"

                              : "Kitchen preparation item",

                          style: TextStyle(
                            color:

                            isCancelled

                                ? Colors.red

                                : Theme.of(context).colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),

// 🔢 QUANTITY

                  trailing: Container(

                    padding:
                    const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 10,
                    ),

                    decoration: BoxDecoration(

                      color:

                      isCancelled

                          ? Colors.red.withOpacity(0.12)

                          : Colors.orange.withOpacity(0.12),

                      borderRadius:
                      BorderRadius.circular(
                          14),
                    ),

                    child: Text(

                      "x${item["quantity"]}",

                      style: TextStyle(

                        color:

                        isCancelled

                            ? Colors.red

                            : Colors.orange,

                        fontWeight:
                        FontWeight.bold,

                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
                ),
              );

            }).toList(),

            const SizedBox(height: 30),

            // 🧾 STATUS TITLE
            Text(
              "Kitchen Status",

              style: theme.textTheme.titleLarge
                  ?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 18),

            // 🔘 STATUS BUTTONS
            Wrap(
              spacing: 14,
              runSpacing: 14,

              children: [

                _buildStatusButton(
                  label: "NEW",
                  color: Colors.red,
                  isSelected:
                  currentKitchenStatus ==
                      "NEW",

                  onTap: () {
                    updateKitchenStatus(
                        "NEW");
                  },
                ),

                _buildStatusButton(
                  label: "PREPARING",
                  color: Colors.orange,
                  isSelected:
                  currentKitchenStatus ==
                      "PREPARING",

                  onTap: () {
                    updateKitchenStatus(
                        "PREPARING");
                  },
                ),

                _buildStatusButton(
                  label: "READY",
                  color: Colors.green,
                  isSelected:
                  currentKitchenStatus ==
                      "READY",

                  onTap: () {
                    updateKitchenStatus(
                        "READY");
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  // Compact card for the order-items list on phone widths - see the
  // !isDesktop branch above. Desktop keeps the existing ListTile-based
  // card unchanged.
  Widget _buildItemCardMobile(
      Map item,
      bool isCancelled,
      int changeType,
      ThemeData theme,
      bool isDark,
      ) {

    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: changeType == 0 ? null : () => _clearItemBadge(item),

      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        padding: const EdgeInsets.all(14),

        decoration: BoxDecoration(
          color: isCancelled
              ? Colors.red.withOpacity(isDark ? 0.15 : 0.08)
              : theme.cardColor,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(isDark ? 0.35 : 0.05),
              blurRadius: 8,
              offset: const Offset(0, 4),
            ),
          ],
        ),

        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: theme.colorScheme.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                isCancelled ? Icons.cancel : Icons.fastfood,
                color: isCancelled ? Colors.red : theme.colorScheme.primary,
                size: 20,
              ),
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Text(
                          isCancelled
                              ? "${item["itemName"]} (${item["portionType"]}) (Cancelled)"
                              : "${item["itemName"]} (${item["portionType"]})",
                          style: theme.textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w600,
                            color: isCancelled ? Colors.red : null,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: isCancelled
                              ? Colors.red.withOpacity(0.12)
                              : Colors.orange.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          "x${item["quantity"]}",
                          style: TextStyle(
                            color: isCancelled ? Colors.red : Colors.orange,
                            fontWeight: FontWeight.bold,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 8),

                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [

                      if (!isCancelled && changeType != 0)
                        _buildChangeBadge(changeType),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: item["orderType"] == "Takeaway"
                              ? Colors.orange.withOpacity(0.12)
                              : Colors.green.withOpacity(0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          item["orderType"],
                          style: TextStyle(
                            color: item["orderType"] == "Takeaway"
                                ? Colors.orange
                                : Colors.green,
                            fontWeight: FontWeight.bold,
                            fontSize: 11,
                          ),
                        ),
                      ),

                      Text(
                        isCancelled
                            ? "Cancelled item"
                            : "Kitchen preparation item",
                        style: TextStyle(
                          fontSize: 12,
                          color: isCancelled
                              ? Colors.red
                              : theme.colorScheme.onSurfaceVariant,
                        ),
                      ),

                    ],
                  ),

                ],
              ),
            ),

          ],
        ),
      ),
    );
  }

  Widget _buildChangeBadge(int changeType) {
    switch (changeType) {
      case 1:
        return _buildBadge("NEW", Colors.green);

      case 2:
        return _buildBadge("+QTY", Colors.blue);

      case 3:
        return _buildBadge("-QTY", Colors.orange);

      default:
        return const SizedBox.shrink();
    }
  }

  Widget _buildBadge(String text, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 3,
      ),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        text,
        style: const TextStyle(
          color: Colors.white,
          fontSize: 11,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildStatusButton({
    required String label,
    required Color color,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return ElevatedButton(
      onPressed: onTap,

      style: ElevatedButton.styleFrom(
        elevation: isSelected ? 2 : 0,

        backgroundColor:
        isSelected
            ? color
            : color.withOpacity(0.12),

        foregroundColor:
        isSelected
            ? Colors.white
            : color,

        padding: const EdgeInsets.symmetric(
          horizontal: 22,
          vertical: 14,
        ),

        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),

      child: Text(
        label,
        style: const TextStyle(
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }
}