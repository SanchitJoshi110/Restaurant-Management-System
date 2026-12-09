import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:restaurant_management/common_app_bar.dart';
import 'package:restaurant_management/features/chef/unavailable_items_screen.dart';

import '../../services/kitchen_service.dart';
import '../../widgets/kitchen_status_widgets.dart';
import 'chef_order_screen.dart';
import 'dart:async';

class ChefDashboardScreen extends StatefulWidget {
  const ChefDashboardScreen({super.key});

  @override
  State<ChefDashboardScreen> createState() =>
      _ChefDashboardScreenState();
}

class _ChefDashboardScreenState
    extends State<ChefDashboardScreen> {

  final KitchenService _kitchenService = KitchenService();
  List tables = [];
  List<Map<String,dynamic>> unavailableItems = [];
  List<Map<String,dynamic>> lowStockItems = [];
  bool isLoading = true;
  Timer? refreshTimer;
  final Set<String> alertedKitchenOrders = {};
  bool isFirstKitchenLoad = true;
  final AudioPlayer _audioPlayer = AudioPlayer();


  @override
  void initState() {
    super.initState();
    fetchTables();
    fetchUnavailableItems();
    fetchLowStockItems();

    refreshTimer = Timer.periodic(
      const Duration(seconds: 5),
          (timer) {
        fetchTables();
        fetchLowStockItems();
      },
    );
  }

  @override
  void dispose() {
    refreshTimer?.cancel();
    super.dispose();
  }

  Future<void> fetchTables() async {
    try {
      final response = await _kitchenService.getKitchenTables();

      if (response["status"] == true) {
        if (!mounted) return;

        final newTables =

        List<Map<String, dynamic>>
            .from(response["data"]);

        for (final table in newTables) {

          final String alertKey =

          table["type"] == "takeaway"

              ? "O_${table["orderId"]}"

              : "T_${table["tableId"]}";
              // : "T_${table["tableId"]}";

          if (

          !alertedKitchenOrders.contains(
            alertKey,
          )

          ) {

            alertedKitchenOrders.add(
              alertKey,
            );

            if (

            !isFirstKitchenLoad

            ) {

              await _audioPlayer.play(

                AssetSource(
                  "sounds/alert.mp3",
                ),
              );
            }
          }
        }

        isFirstKitchenLoad = false;
        if (!mounted) return;

        setState(() {

          tables = newTables;

          isLoading = false;
        });
      }
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
      });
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

      debugPrint(

        "fetchUnavailableItems: $e",
      );
    }
  }

  Future<void> fetchLowStockItems() async {

    try {

      final response = await _kitchenService.getLowStockItems();

      if (response["status"] == true) {

        lowStockItems = List<Map<String, dynamic>>.from(
          response["data"],
        );

        if (!mounted) {
          return;
        }

        setState(() {});
      }

    } catch (e) {

      debugPrint("fetchLowStockItems: $e");
    }
  }

  /// Chef confirmed a low-stock item is actually available (e.g. a stale
  /// stock entry) - just dismisses the prompt, isAvailable stays 1.
  Future<void> confirmLowStockItemAvailable(int itemId) async {

    final int index = lowStockItems.indexWhere(
      (item) => item["itemId"] == itemId,
    );

    Map<String, dynamic>? removedItem;

    if (index != -1) {

      removedItem = lowStockItems[index];

      setState(() {
        lowStockItems.removeAt(index);
      });
    }

    try {

      await _kitchenService.dismissLowStockItem(itemId);

    } catch (e) {

      debugPrint("confirmLowStockItemAvailable: $e");

      if (removedItem != null && mounted) {
        setState(() {
          lowStockItems.insert(index, removedItem!);
        });
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Couldn't update item, please try again."),
        ),
      );
    }
  }

  /// Chef confirmed a low-stock item really is unavailable - same action
  /// as the existing manual "mark unavailable" flow, so it moves into the
  /// Unavailable Items section above instead of staying in this one.
  Future<void> confirmLowStockItemUnavailable(int itemId) async {

    final int index = lowStockItems.indexWhere(
      (item) => item["itemId"] == itemId,
    );

    Map<String, dynamic>? removedItem;

    if (index != -1) {

      removedItem = lowStockItems[index];

      setState(() {
        lowStockItems.removeAt(index);
      });
    }

    try {

      await _kitchenService.updateMenuAvailability(
        itemId: itemId,
        isAvailable: false,
      );

      await fetchUnavailableItems();

    } catch (e) {

      debugPrint("confirmLowStockItemUnavailable: $e");

      if (removedItem != null && mounted) {
        setState(() {
          lowStockItems.insert(index, removedItem!);
        });
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Couldn't update item, please try again."),
        ),
      );
    }
  }

  Future<void> markItemAvailable(
      int itemId,
      ) async {

    final int index = unavailableItems.indexWhere(
      (item) => item["itemId"] == itemId,
    );

    Map<String, dynamic>? removedItem;

    if (index != -1) {

      removedItem = unavailableItems[index];

      // Remove immediately so the card disappears without waiting on the
      // network - the server call happens in the background below.
      setState(() {
        unavailableItems.removeAt(index);
      });
    }

    try {

      await _kitchenService.updateMenuAvailability(
        itemId: itemId,
        isAvailable: true,
      );

    } catch (e) {

      debugPrint("markItemAvailable: $e");

      // Revert - the server never actually saved this change.
      if (removedItem != null && mounted) {
        setState(() {
          unavailableItems.insert(index, removedItem!);
        });
      }

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Couldn't update item availability, please try again."),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final flaggedCount = unavailableItems.length + lowStockItems.length;

    // 2 columns on a phone/small tablet, scaling up on a wider PC/tablet
    // screen instead of leaving most of the window empty - a chef may use
    // either, so this can't be hard-coded to one or the other.
    final width = MediaQuery.sizeOf(context).width;
    final gridColumns = kitchenGridColumnsForWidth(width);

    return Scaffold(

      drawer: Drawer(

        child: ListView(

          padding: EdgeInsets.zero,

          children: [

            const DrawerHeader(

              decoration: BoxDecoration(

                color: Colors.blue,
              ),

              child: Align(

                alignment: Alignment.bottomLeft,

                child: Text(

                  "Chef Panel",

                  style: TextStyle(

                    color: Colors.white,

                    fontSize: 24,

                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            ListTile(

              leading: const Icon(
                Icons.restaurant,
              ),

              title: const Text(
                "Kitchen Orders",
              ),

              onTap: () {
                Navigator.pop(context);
              },
            ),

            ListTile(

              leading: const Icon(
                Icons.block,
              ),

              title: const Text(
                "Unavailable Items",
              ),

              onTap: () {
                Navigator.pop(context);

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) =>
                    const UnavailableItemsScreen(),
                  ),
                ).then((_) {

                  fetchUnavailableItems();
                });
              },
            ),
          ],
        ),
      ),

      appBar: CommonAppBar(

        title: "Kitchen Dashboard",

        actions: [
          IconButton(
            tooltip: "Refresh",
            icon: const Icon(Icons.refresh),
            onPressed: isLoading
                ? null
                : () {
                    fetchTables();
                    fetchUnavailableItems();
                    fetchLowStockItems();
                  },
          ),
        ],
      ),

      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )

          : RefreshIndicator(

             onRefresh: () async {

             await fetchTables();

             await fetchUnavailableItems();

             await fetchLowStockItems();
        },

        child: CustomScrollView(

          physics: const AlwaysScrollableScrollPhysics(),

          slivers: [

            // ===============================
            // UNAVAILABLE & LOW STOCK ITEMS
            // ===============================
            //
            // Manually-marked unavailableItems and computed lowStockItems
            // (see get_low_stock_items.php) live in one merged section -
            // both are "this item might not be servable right now", just
            // with different confidence (unavailable = confirmed, low
            // stock = a raw material is short, so the chef is asked to
            // confirm rather than either side assuming).

            if (flaggedCount > 0) ...[

              SliverToBoxAdapter(
                child: buildKitchenSectionHeader(
                  dotColor: kStatusRed,
                  label: "UNAVAILABLE & LOW STOCK ITEMS",
                  count: flaggedCount,
                ),
              ),

              SliverPadding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                // 2 columns on a phone, more on a wider PC/tablet window
                // (see gridColumns above) - either way items just wrap to
                // the next row rather than ever overflowing a column.
                // mainAxisExtent (a fixed height) rather than
                // childAspectRatio, so card height stays constant and
                // predictable instead of stretching tall with fewer,
                // wider columns - the actual overflow-safety lever, since
                // every card's content is capped to a fixed number of
                // single-line, ellipsis-truncated rows that always fit it.
                sliver: SliverGrid(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: gridColumns,
                    crossAxisSpacing: 10,
                    mainAxisSpacing: 10,
                    mainAxisExtent: 210,
                  ),
                  delegate: SliverChildBuilderDelegate(
                    (context, index) {
                      if (index < unavailableItems.length) {
                        return buildUnavailableItemCard(
                          item: unavailableItems[index],
                          theme: theme,
                          isDark: isDark,
                          onMarkAvailable: () => markItemAvailable(
                            unavailableItems[index]["itemId"],
                          ),
                        );
                      }

                      return _buildLowStockCard(
                        lowStockItems[index - unavailableItems.length],
                        theme,
                        isDark,
                      );
                    },
                    childCount: flaggedCount,
                  ),
                ),
              ),

              const SliverToBoxAdapter(
                child: SizedBox(height: 22),
              ),
            ],

            // ===============================
            // ACTIVE TABLES & ORDERS
            // ===============================

            SliverToBoxAdapter(
              child: buildKitchenSectionHeader(
                dotColor: kStatusGreen,
                label: "ACTIVE TABLES & ORDERS",
                count: tables.length,
                countLabel: "Active",
              ),
            ),

            SliverPadding(
              padding: const EdgeInsets.fromLTRB(14, 0, 14, 18),
              sliver: tables.isEmpty
                  ? SliverToBoxAdapter(
                      child: _buildEmptyTablesState(theme),
                    )
                  // Same responsive column count/fixed-height cap as the
                  // flagged items grid above - see its comment for why.
                  : SliverGrid(
                      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: gridColumns,
                        crossAxisSpacing: 10,
                        mainAxisSpacing: 10,
                        mainAxisExtent: 220,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          return _buildTableCard(
                            context,
                            tables[index],
                            theme,
                            isDark,
                          );
                        },
                        childCount: tables.length,
                      ),
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmptyTablesState(ThemeData theme) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 36),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: theme.dividerColor.withOpacity(.2)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: theme.colorScheme.onSurfaceVariant.withOpacity(0.08),
              shape: BoxShape.circle,
            ),
            child: Icon(
              Icons.event_seat_outlined,
              color: theme.colorScheme.onSurfaceVariant,
              size: 26,
            ),
          ),
          const SizedBox(height: 14),
          Text(
            "No active tables or orders",
            textAlign: TextAlign.center,
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            "New kitchen tickets and dining orders will "
            "appear right here in real time.",
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),
        ],
      ),
    );
  }

  // Computed from recipe vs. raw material stock (see
  // get_low_stock_items.php) - a low recorded stock count is often just a
  // stale stock entry rather than a real stock-out, so this asks the chef
  // to confirm either way instead of assuming.
  Widget _buildLowStockCard(
      Map<String, dynamic> item,
      ThemeData theme,
      bool isDark,
      ) {

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: kitchenGlowCardDecoration(kStatusAmber, theme, isDark),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            children: [
              buildKitchenPill(
                icon: Icons.warning_amber_rounded,
                text: "LOW",
                color: kStatusAmber,
                dense: true,
              ),
              const SizedBox(width: 6),
              Flexible(
                child: buildKitchenPill(
                  text: "RAW MAT",
                  color: theme.colorScheme.onSurfaceVariant,
                  outlined: true,
                  dense: true,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Center(
            child: Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(
                color: kStatusAmber.withOpacity(0.12),
                shape: BoxShape.circle,
              ),
              child: Icon(Icons.restaurant, color: kStatusAmber, size: 20),
            ),
          ),

          const SizedBox(height: 8),

          Text(
            item["itemName"],
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),

          const SizedBox(height: 2),

          Text(
            "Low on raw material",
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: theme.textTheme.bodySmall?.copyWith(
              fontSize: 11,
              color: theme.colorScheme.onSurfaceVariant,
            ),
          ),

          const Spacer(),

          const SizedBox(height: 8),

          Row(
            children: [
              Expanded(
                child: buildKitchenGradientButton(
                  label: "Available",
                  icon: Icons.check_circle,
                  colors: [kBrandPurple, kBrandPurple.withOpacity(0.75)],
                  onPressed: () =>
                      confirmLowStockItemAvailable(item["itemId"]),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: buildKitchenGradientButton(
                  label: "Unavailable",
                  icon: Icons.block,
                  colors: [kStatusRed, kStatusRed.withOpacity(0.75)],
                  onPressed: () =>
                      confirmLowStockItemUnavailable(item["itemId"]),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // ==========================================================
  // ACTIVE TABLE / ORDER CARD
  // ==========================================================

  Widget _buildTableCard(
      BuildContext context,
      Map<String, dynamic> table,
      ThemeData theme,
      bool isDark,
      ) {

    final kitchenStatus = table["kitchenStatus"]?.toString() ?? "NEW";
    final bool hasChefUpdate = table["hasChefUpdate"] == 1;
    final bool isTakeaway = table["type"] == "takeaway";

    Color statusColor;

    if (hasChefUpdate) {
      statusColor = Colors.blue;
    } else if (kitchenStatus == "READY") {
      statusColor = kStatusGreen;
    } else if (kitchenStatus == "PREPARING") {
      statusColor = kStatusAmber;
    } else {
      statusColor = kStatusRed;
    }

    return InkWell(
      borderRadius: BorderRadius.circular(20),

      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ChefOrderScreen(
              orderId: isTakeaway
                  ? int.parse(table["orderId"].toString())
                  : 0,
              tableId: !isTakeaway
                  ? int.parse(table["tableId"].toString())
                  : 0,
              tableNumber: !isTakeaway
                  ? int.parse(table["tableNumber"].toString())
                  : 0,
              isCounterOrder: isTakeaway,
            ),
          ),
        ).then((_) async {
          await fetchTables();
          await fetchUnavailableItems();
          await fetchLowStockItems();
        });
      },

      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: kitchenGlowCardDecoration(kStatusGreen, theme, isDark),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Container(
                  padding: const EdgeInsets.all(8),
                  decoration: BoxDecoration(
                    color: kStatusGreen.withOpacity(0.12),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Icon(
                    Icons.restaurant,
                    color: kStatusGreen,
                    size: 16,
                  ),
                ),
                buildKitchenPill(
                  text: "LIVE",
                  color: kStatusGreen,
                  dense: true,
                ),
              ],
            ),

            const SizedBox(height: 10),

            Text(
              isTakeaway
                  ? "Takeaway - ${table["customerName"]}"
                  : "Table ${table["tableNumber"]}",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 2),

            Text(
              isTakeaway ? "Takeaway Station" : "Dine-in Station",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11,
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),

            const SizedBox(height: 8),

            buildKitchenPill(
              text: hasChefUpdate ? "NEW ORDER" : kitchenStatus,
              color: statusColor,
              dense: true,
            ),

            const Spacer(),

            const SizedBox(height: 8),

            Row(
              children: [
                Icon(
                  Icons.schedule,
                  size: 12,
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 4),
                Expanded(
                  child: Text(
                    isTakeaway
                        ? "Takeaway order pending"
                        : "Kitchen orders pending",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodySmall?.copyWith(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 3),

            Text(
              hasChefUpdate
                  ? "Customer update awaiting attention"
                  : kitchenStatus == "READY"
                      ? "Ready to serve"
                      : kitchenStatus == "PREPARING"
                          ? "Currently being prepared"
                          : "New order received",
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.bodySmall?.copyWith(
                fontSize: 11,
                color: statusColor,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
