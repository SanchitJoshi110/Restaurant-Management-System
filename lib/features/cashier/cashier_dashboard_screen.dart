import 'dart:async';

import 'package:flutter/material.dart';
import 'package:restaurant_management/features/cashier/item_summary_screen.dart';

import '../../common_app_bar.dart';
import '../../services/billing_service.dart';
import '../../services/kitchen_service.dart';
import '../../widgets/kitchen_status_widgets.dart';
import '../admin/stock_management_screen.dart';
import '../waiter/menu_screen.dart';
import 'bill_summary_screen.dart';
import 'billing_screen.dart';

class CashierDashboardScreen extends StatefulWidget{
  const CashierDashboardScreen({super.key});

  @override
  State<CashierDashboardScreen> createState() => _CashierDashboardScreenState();
}

class _CashierDashboardScreenState extends State<CashierDashboardScreen> {

  Timer? refreshTimer;

  final BillingService _billingService = BillingService();
  final KitchenService _kitchenService = KitchenService();

  bool isLoading = true;

  List<dynamic> runningOrders = [];

  List<Map<String, dynamic>> unavailableItems = [];


  @override
  void initState() {
    super.initState();

    loadDashboard();

    refreshTimer = Timer.periodic(
      const Duration(seconds: 5),
          (_) => loadDashboard(),
    );
  }

  @override
  void dispose() {
    refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> loadDashboard() async {

    await Future.wait([
      fetchCashierOrders(),
      fetchUnavailableItems(),
    ]);

  }

  Future<void> fetchCashierOrders() async {

    try {

      final response = await _billingService.getCashierOrders();

      if (response["status"] == true) {

        if (!mounted) return;

        setState(() {

          runningOrders =

          List<dynamic>.from(
            response["data"],
          );

          isLoading = false;
        });
      }

    } catch (e) {

      debugPrint("fetchCashierOrders: $e");

      if (!mounted) return;

      setState(() {

        isLoading = false;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Couldn't load orders, please try again."),
        ),
      );
    }
  }

  Future<void> fetchUnavailableItems() async {

    try {

      final response = await _kitchenService.getUnavailableItems();

      if (

      response["status"] == true

      ) {

        unavailableItems =

        List<Map<String, dynamic>>.from(

          response["data"],
        );

        if (!mounted) {
          return;
        }

        setState(() {});
      }

    } catch (e) {

      debugPrint("fetchUnavailableItems: $e");
    }
  }

  void showCounterTakeawayDialog() {

    final nameController =
    TextEditingController();

    final phoneController =
    TextEditingController();

    showDialog(

      context: context,

      builder: (_) {

        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),

          child: Container(
            padding: const EdgeInsets.all(24),

            constraints: const BoxConstraints(
              maxWidth: 450,
            ),

            child: Column(
              mainAxisSize: MainAxisSize.min,

              children: [

                // 🥡 ICON
                Container(
                  padding: const EdgeInsets.all(14),

                  decoration: BoxDecoration(
                    color: Colors.orange.withOpacity(0.10),
                    borderRadius: BorderRadius.circular(16),
                  ),

                  child: const Icon(
                    Icons.takeout_dining,
                    color: Colors.orange,
                    size: 34,
                  ),
                ),

                const SizedBox(height: 18),

                // TITLE
                const Text(
                  "Counter Takeaway",
                  style: TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                Text(
                  "Create a takeaway order for a walk-in customer.",
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 24),

                // CUSTOMER NAME
                TextField(
                  controller: nameController,

                  textCapitalization:
                  TextCapitalization.words,

                  decoration: const InputDecoration(
                    labelText: "Customer Name *",
                    hintText: "Enter customer name",
                    prefixIcon: Icon(
                      Icons.person_outline,
                    ),
                  ),
                ),

                const SizedBox(height: 16),

                Row(
                  children: [

                    Expanded(
                      child: OutlinedButton(
                        onPressed: () {
                          Navigator.pop(context);
                        },

                        child: const Text(
                          "Cancel",
                        ),
                      ),
                    ),

                    const SizedBox(width: 12),

                    Expanded(
                      child: ElevatedButton.icon(
                        icon: const Icon(
                          Icons.arrow_forward,
                        ),

                        label: const Text(
                          "Continue",
                        ),

                        onPressed: () {

                          if (nameController
                              .text
                              .trim()
                              .isEmpty) {

                            ScaffoldMessenger.of(context)
                                .showSnackBar(
                              const SnackBar(
                                content: Text(
                                  "Please enter customer name",
                                ),
                              ),
                            );

                            return;
                          }

                          Navigator.pop(context);

                          Navigator.push(
                            context,

                            MaterialPageRoute(
                              builder: (_) =>
                                  MenuScreen(
                                    tableNumber: 0,
                                    tableId: 0,

                                    orderType:
                                    "Takeaway",

                                    customerName:
                                    nameController.text
                                        .trim(),

                                    customerPhone:
                                    phoneController.text
                                        .trim(),

                                    isCounterOrder:
                                    true,
                                  ),
                            ),
                          );
                        },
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
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;

    final bool isDesktop = width >= 1000;

    return Scaffold(
      appBar: CommonAppBar(
        title: "Cashier Dashboard",
        actions: isDesktop
            ? [
                IconButton(
                  tooltip: "Refresh",
                  icon: const Icon(Icons.refresh),
                  onPressed: isLoading ? null : loadDashboard,
                ),
              ]
            : null,
      ),

      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )
          : isDesktop

        // =========================
        // DESKTOP
        // =========================
            ? RefreshIndicator(
        onRefresh: loadDashboard,

        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              flex: 5,
              child: CustomScrollView(
                physics:
                const AlwaysScrollableScrollPhysics(),

                slivers: [

                    if (unavailableItems.isNotEmpty)
                      SliverToBoxAdapter(
                        child: _buildUnavailableSection(),
                      ),

                    const SliverToBoxAdapter(
                      child: SizedBox(height: 20),
                    ),

                    SliverToBoxAdapter(
                      child: Padding(
                      padding:
                      const EdgeInsets.symmetric(
                        horizontal: 16,
                      ),

                      child: Text(
                        "Running Orders",

                        style: Theme.of(context)
                            .textTheme
                            .titleLarge
                            ?.copyWith(
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),
                      ),
                    ),

                    const SliverToBoxAdapter(
                      child: SizedBox(height: 12),
                    ),

                    _buildRunningOrdersGrid(),
                ],
              ),
            ),

            Align(
              alignment: Alignment.topCenter,
              child: Container(
                width: 280,
                margin:
                const EdgeInsets.all(16),

                child: _buildQuickActionsSidebar(),
              ),
            ),
          ],
        ),
      )

        // =========================
        // MOBILE
        // =========================
            : Column(
          children: [
            Expanded(
              child: RefreshIndicator(
                onRefresh: loadDashboard,
                child: CustomScrollView(
          physics:
          const AlwaysScrollableScrollPhysics(),

          slivers: [

              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: _buildMobileQuickActions(),
                ),
              ),

              if (unavailableItems.isNotEmpty)
                SliverToBoxAdapter(
                  child: _buildUnavailableSection(),
                ),

              const SliverToBoxAdapter(
                child: SizedBox(height: 16),
              ),

              SliverToBoxAdapter(
                child: Padding(
                padding:
                const EdgeInsets.symmetric(
                  horizontal: 16,
                ),

                child: Align(
                  alignment:
                  Alignment.centerLeft,

                  child: Text(
                    "Running Orders",

                    style: Theme.of(context)
                        .textTheme
                        .titleLarge
                        ?.copyWith(
                      fontWeight:
                      FontWeight.bold,
                    ),
                  ),
                ),
                ),
              ),

              const SliverToBoxAdapter(
                child: SizedBox(height: 12),
              ),

              _buildRunningOrdersGrid(),

              const SliverToBoxAdapter(
                child: SizedBox(height: 12),
              ),
          ],
        ),
              ),
            ),

            // Fixed, non-scrolling bottom bar - stays in place while the
            // content above scrolls.
            _buildCounterTakeawayBar(),
          ],
        ),
    );
  }

  // 2x2 grid of quick-action tiles for the mobile dashboard. Counter
  // Takeaway is deliberately not included here - it's the fixed bottom bar
  // instead (see _buildCounterTakeawayBar()).
  Widget _buildMobileQuickActions() {
    final theme = Theme.of(context);

    Widget tile({
      required IconData icon,
      required String label,
      required VoidCallback onTap,
    }) {
      return InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(
            vertical: 16,
            horizontal: 12,
          ),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withOpacity(0.10),
            borderRadius: BorderRadius.circular(14),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: theme.colorScheme.primary, size: 18),
              const SizedBox(width: 8),
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: tile(
                icon: Icons.receipt_long,
                label: "Bill Summary",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const BillSummaryScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: tile(
                icon: Icons.receipt_long,
                label: "Item Summary",
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ItemSummaryScreen(),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        tile(
          icon: Icons.inventory_2_outlined,
          label: "Stock Management",
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const StockManagementScreen(),
              ),
            );
          },
        ),
      ],
    );
  }

  // Fixed bar pinned below the scrollable content on the mobile dashboard
  // (replaces the old floating action button).
  Widget _buildCounterTakeawayBar() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton.icon(
            onPressed: showCounterTakeawayDialog,
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: const Icon(Icons.takeout_dining),
            label: const Text(
              "Counter Takeaway",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
  }

  // Same card design as the Chef dashboard's Unavailable Items (see
  // buildUnavailableItemCard in kitchen_status_widgets.dart), but
  // read-only - onMarkAvailable is left null since cashiers aren't
  // authorized to change item availability (update_menu_availability.php
  // only allows the Chef/Admin roles). Cashiers also don't need the
  // possibly-unavailable low-stock prompts that sit alongside this on the
  // Chef dashboard, since resolving those is a kitchen decision.
  Widget _buildUnavailableSection() {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildKitchenSectionHeader(
          dotColor: kStatusRed,
          label: "UNAVAILABLE ITEMS",
          count: unavailableItems.length,
        ),

        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 14),
          // 2 columns on a phone, more on a wider PC/tablet window - see
          // kitchenGridColumnsForWidth. LayoutBuilder (not MediaQuery)
          // for the actual available width here, since on desktop this
          // section sits in a column next to the Quick Actions sidebar,
          // not the full window width.
          child: LayoutBuilder(
            builder: (context, constraints) {
              return GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: unavailableItems.length,
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount:
                      kitchenGridColumnsForWidth(constraints.maxWidth),
                  crossAxisSpacing: 10,
                  mainAxisSpacing: 10,
                  mainAxisExtent: 210,
                ),
                itemBuilder: (context, index) {
                  return buildUnavailableItemCard(
                    item: unavailableItems[index],
                    theme: theme,
                    isDark: isDark,
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildRunningOrdersGrid() {
    final width =
        MediaQuery.of(context).size.width;

    // Below 600px the fixed aspect-ratio grid cells aren't tall enough for
    // this card's content (title + status pill + action buttons), which
    // pushes the buttons past the cell's clipped bounds - they render
    // outside the visible card and can't be tapped. A single-column list
    // gives each card its natural, unclipped height instead.
    if (width < 600) {
      return SliverPadding(
        padding: const EdgeInsets.all(16),

        sliver: SliverList(
          delegate: SliverChildBuilderDelegate(
            (context, index) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 16),
                child: _buildRunningOrderCardMobile(
                  runningOrders[index],
                ),
              );
            },

            childCount: runningOrders.length,
          ),
        ),
      );
    }

    return SliverPadding(
      padding: const EdgeInsets.all(16),

      sliver: SliverGrid(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            return _buildRunningOrderCard(
              runningOrders[index],
            );
          },

          childCount: runningOrders.length,
        ),

        gridDelegate:
        SliverGridDelegateWithMaxCrossAxisExtent(
          maxCrossAxisExtent: 320,
          crossAxisSpacing: 16,
          mainAxisSpacing: 16,
          childAspectRatio: 1.35,
        ),
      ),
    );
  }

  Widget _buildQuickActionsSidebar() {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(16),

      decoration: BoxDecoration(
        color: theme.cardColor,

        borderRadius: BorderRadius.circular(20),

        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: Column(
        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [

          Text(
            "Quick Actions",
            style: theme.textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 20),

          _buildQuickActionTile(
            icon: Icons.takeout_dining,
            title: "Counter Takeaway",
            color: Colors.orange,
            onTap: showCounterTakeawayDialog,
          ),

          const SizedBox(height: 12),

          _buildQuickActionTile(
            icon: Icons.receipt_long,
            title: "Bill Summary",
            color: Colors.green,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                  const BillSummaryScreen(),
                ),
              );
            },
          ),

          const SizedBox(height: 12),

          _buildQuickActionTile(
            icon: Icons.receipt_long,
            title: "Item Summary",
            color: Colors.blue,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                  ItemSummaryScreen(),
                ),
              );
            },
          ),

          const SizedBox(height: 12),

          _buildQuickActionTile(
            icon: Icons.inventory_2_outlined,
            title: "Stock Management",
            color: Colors.teal,
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const StockManagementScreen(),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  // Compact card for the running-orders list on phone widths - a colored
  // left accent bar, icon badge, and (for dine-in orders, which only ever
  // have a Bill action - no Edit) a single centered full-width button
  // instead of an empty half-row. Desktop/tablet keeps the existing grid
  // card (_buildRunningOrderCard) unchanged.
  Widget _buildRunningOrderCardMobile(
      Map<String, dynamic> item,
      ) {
    final theme = Theme.of(context);

    final bool isTable = item["type"] == "table";

    final String status = item["status"]?.toString() ?? "";

    final Color accentColor = isTable ? Colors.indigo : Colors.orange;

    return Container(
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [

            Container(
              width: 5,
              decoration: BoxDecoration(
                color: accentColor,
                borderRadius: const BorderRadius.horizontal(
                  left: Radius.circular(18),
                ),
              ),
            ),

            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            color: accentColor.withOpacity(0.1),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: Icon(
                            isTable
                                ? Icons.table_restaurant
                                : Icons.takeout_dining,
                            color: accentColor,
                            size: 18,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                isTable
                                    ? "Table ${item["tableNumber"]}"
                                    : (item["customerName"]
                                                ?.toString()
                                                .trim()
                                                .isNotEmpty ==
                                            true
                                        ? item["customerName"]
                                        : "Counter Takeaway"),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.titleMedium
                                    ?.copyWith(fontWeight: FontWeight.bold),
                              ),
                              Text(
                                isTable ? "Dine-In" : "Takeaway",
                                style: theme.textTheme.bodySmall,
                              ),
                            ],
                          ),
                        ),
                        if (status.isNotEmpty) ...[
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 5,
                            ),
                            decoration: BoxDecoration(
                              color: theme.colorScheme.primary
                                  .withOpacity(0.1),
                              borderRadius: BorderRadius.circular(20),
                            ),
                            child: Text(
                              status,
                              style: TextStyle(
                                color: theme.colorScheme.primary,
                                fontWeight: FontWeight.w600,
                                fontSize: 11,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),

                    const SizedBox(height: 14),

                    // ACTIONS
                    if (!isTable)

                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => MenuScreen(
                                      tableId: 0,
                                      tableNumber: 0,
                                      orderId: int.parse(
                                        item["orderId"].toString(),
                                      ),
                                      orderType: "Takeaway",
                                    ),
                                  ),
                                ).then((_) {
                                  loadDashboard();
                                });
                              },
                              child: const Text("Edit"),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => BillingScreen(
                                      orderId: int.parse(
                                        item["orderId"].toString(),
                                      ),
                                      tableId: 0,
                                      tableNumber: 0,
                                      isCounterOrder: true,
                                      tableStatus: item["status"] ?? "",
                                    ),
                                  ),
                                ).then((_) {
                                  loadDashboard();
                                });
                              },
                              child: const Text("Bill"),
                            ),
                          ),
                        ],
                      )

                    else

                      // Dine-in orders only ever have a Bill action - no
                      // Edit - so this gets the full card width (with the
                      // card's own padding) instead of sitting in an empty
                      // half-row.
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          style: ElevatedButton.styleFrom(
                            padding: const EdgeInsets.symmetric(
                              vertical: 14,
                            ),
                          ),
                          onPressed: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) => BillingScreen(
                                  orderId: 0,
                                  tableId: int.parse(
                                    item["tableId"].toString(),
                                  ),
                                  tableNumber: int.parse(
                                    item["tableNumber"].toString(),
                                  ),
                                  isCounterOrder: false,
                                  tableStatus: item["status"] ?? "",
                                ),
                              ),
                            ).then((_) {
                              loadDashboard();
                            });
                          },
                          child: const Text("Bill"),
                        ),
                      ),

                  ],
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }

  Widget _buildRunningOrderCard(
      Map<String, dynamic> item,
      ) {
    final theme = Theme.of(context);

    final bool isTable =
        item["type"] == "table";

    final String status =
        item["status"]?.toString() ?? "";

    return InkWell(
      borderRadius: BorderRadius.circular(20),

      onTap: null,

      child: Container(
        padding: const EdgeInsets.all(12),

        decoration: BoxDecoration(
          color: theme.cardColor,

          borderRadius:
          BorderRadius.circular(20),

          boxShadow: [
            BoxShadow(
              color:
              Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],

          border: Border.all(
            color: theme.dividerColor
                .withOpacity(0.15),
          ),
        ),

        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // HEADER
            Row(
              children: [

                Icon(
                  isTable
                      ? Icons.table_restaurant
                      : Icons.takeout_dining,
                  color: theme.colorScheme.primary,
                  size: 22,
                ),

                const SizedBox(width: 10),

                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [

                      Text(
                        isTable
                            ? "Table ${item["tableNumber"]}"
                            : (item["customerName"]
                            ?.toString()
                            .trim()
                            .isNotEmpty ==
                            true
                            ? item["customerName"]
                            : "Counter Takeaway"),

                        maxLines: 1,
                        overflow:
                        TextOverflow.ellipsis,

                        style: theme.textTheme.titleMedium
                            ?.copyWith(
                          fontWeight:
                          FontWeight.bold,
                        ),
                      ),

                      Text(
                        isTable
                            ? "Dine-In"
                            : "Takeaway",

                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),

                Container(
                  padding:
                  const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),

                  decoration: BoxDecoration(
                    color:
                    Colors.green.withOpacity(0.12),
                    borderRadius:
                    BorderRadius.circular(20),
                  ),

                  child: const Text(
                    "PAYMENT",

                    style: TextStyle(
                      color: Colors.green,
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 16),

            if (status.isNotEmpty)
              Container(
                width: double.infinity,

                padding:
                const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 8,
                ),

                decoration: BoxDecoration(
                  color: theme.colorScheme.primary
                      .withOpacity(0.08),

                  borderRadius:
                  BorderRadius.circular(12),
                ),

                child: Text(
                  status,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color:
                    theme.colorScheme.primary,
                    fontWeight:
                    FontWeight.w600,
                  ),
                ),
              ),

            const SizedBox(height: 12),

            // ACTIONS
            if (!isTable)

              Row(
                children: [

                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {

                        Navigator.push(

                          context,

                          MaterialPageRoute(

                            builder: (_) => MenuScreen(

                              tableId: 0,

                              tableNumber: 0,

                              orderId: int.parse(
                                item["orderId"].toString(),
                              ),

                              orderType: "Takeaway",
                            ),
                          ),
                        ).then((_) {

                          loadDashboard();
                        });
                      },
                      child: const Text("Edit"),
                    ),
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {

                        Navigator.push(

                          context,

                          MaterialPageRoute(

                            builder: (_) => BillingScreen(

                              orderId: int.parse(
                                item["orderId"].toString(),
                              ),

                              tableId: 0,

                              tableNumber: 0,

                              isCounterOrder: true,

                              tableStatus:
                              item["status"] ?? "",
                            ),
                          ),
                        ).then((_) {

                          loadDashboard();
                        });
                      },
                      child: const Text("Bill"),
                    ),
                  ),
                ],
              )

            else

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {

                    Navigator.push(

                      context,

                      MaterialPageRoute(

                        builder: (_) => BillingScreen(

                          orderId: 0,

                          tableId: int.parse(
                            item["tableId"].toString(),
                          ),

                          tableNumber: int.parse(
                            item["tableNumber"].toString(),
                          ),

                          isCounterOrder: false,

                          tableStatus:
                          item["status"] ?? "",
                        ),
                      ),
                    ).then((_) {

                      loadDashboard();
                    });
                  },
                  child:
                  const Text("Generate Bill"),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionTile({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,

      child: Container(
        padding: const EdgeInsets.all(14),

        decoration: BoxDecoration(
          color: color.withOpacity(0.08),

          borderRadius:
          BorderRadius.circular(14),

          border: Border.all(
            color: color.withOpacity(0.2),
          ),
        ),

        child: Row(
          children: [

            Icon(
              icon,
              color: color,
            ),

            const SizedBox(width: 12),

            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

