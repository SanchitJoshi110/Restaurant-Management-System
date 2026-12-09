import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:restaurant_management/features/waiter/table_orders_screen.dart';

import '../../common_app_bar.dart';
import '../../core/session/user_session.dart';
import '../../models/pending_customer_order.dart';
import '../../services/table_service.dart';
import '../../widgets/dialogs/order_type_dialog.dart';
import 'menu_screen.dart';

class TableDashboardScreen extends StatefulWidget {
  const TableDashboardScreen({super.key});

  @override
  State<TableDashboardScreen> createState() => _TableDashboardScreenState();

}

class _TableDashboardScreenState extends State<TableDashboardScreen> with SingleTickerProviderStateMixin {

  Timer? refreshTimer;
  final TableService _tableService = TableService();
  List tables = [];
  List<PendingCustomerOrder> pendingCustomerOrders = [];
  bool isLoading = true;

  final Set<int> customerUpdatedTables = {};

  final AudioPlayer _audioPlayer = AudioPlayer();
  final Set<int> alertedTables = {};
  bool isFirstWaiterLoad = true;

  late AnimationController _glowController;
  late Animation<double> _glowAnimation;

  @override
  void initState() {
    super.initState();
    const int refreshSeconds = 8;

    refreshTimer = Timer.periodic(
      Duration(seconds: refreshSeconds),
          (timer) {
        fetchTables();
      },
    );

    // Starts idle - _syncGlowController() (called after each fetchTables())
    // only sets it repeating while at least one table actually needs the
    // glow, instead of ticking in the background for nothing.
    _glowController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 100),
    );

    _glowAnimation = Tween<double>(
      begin: 4,
      end: 18,
    ).animate(
      CurvedAnimation(
        parent: _glowController,
        curve: Curves.easeInOut,
      ),
    );

    fetchTables();

  }

  @override
  void dispose() {
    refreshTimer?.cancel();
    _glowController.dispose();
    super.dispose();
  }

  void showOrderTypeDialog(Map<String, dynamic> table,) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    showDialog(
      context: context,

      builder: (context) {
        return Dialog(
          insetPadding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 24,
          ),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),

          child: Container(
            constraints: const BoxConstraints(
              maxWidth: 420,
            ),

            padding: const EdgeInsets.all(24),

            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(24),

              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(
                      isDark ? 0.35 : 0.08),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),

            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [

                // 🔷 HEADER
                Row(
                  children: [

                    Container(
                      padding: const EdgeInsets.all(12),

                      decoration: BoxDecoration(
                        color: theme.colorScheme.primary
                            .withOpacity(0.1),

                        borderRadius:
                        BorderRadius.circular(14),
                      ),

                      child: Icon(
                        Icons.receipt_long,
                        color: theme.colorScheme.primary,
                      ),
                    ),

                    const SizedBox(width: 14),

                    Expanded(
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,

                        children: [

                          Text(
                            "Select Order Type",

                            style: theme
                                .textTheme.titleLarge
                                ?.copyWith(
                              fontWeight:
                              FontWeight.bold,
                            ),
                          ),

                          const SizedBox(height: 4),

                          Text(
                            "Choose how this order will be processed.",
                            style: theme
                                .textTheme.bodySmall
                                ?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 28),

                // 🍽 DINE-IN OPTION
                _buildOrderTypeCard(
                  icon: Icons.restaurant,
                  title: "Dine-In",
                  subtitle:
                  "Customer will eat at the restaurant",

                  color: Colors.green,

                  onTap: () async {
                    Navigator.pop(context);

                    await openOrderByType(
                      table,
                      "Dine-In",
                    );
                  },
                ),

                const SizedBox(height: 16),

                // 🥡 TAKEAWAY OPTION
                _buildOrderTypeCard(
                  icon: Icons.takeout_dining,
                  title: "Takeaway",
                  subtitle:
                  "Customer will take the order away",

                  color: Colors.orange,

                  onTap: () async {
                    Navigator.pop(context);

                    await openOrderByType(
                      table,
                      "Takeaway",
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOrderTypeCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      borderRadius: BorderRadius.circular(18),
      onTap: onTap,

      child: Container(
        padding: const EdgeInsets.all(18),

        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),

          border: Border.all(
            color: color.withOpacity(0.25),
          ),

          color: color.withOpacity(0.05),
        ),

        child: Row(
          children: [

            // 🔷 ICON
            Container(
              padding: const EdgeInsets.all(14),

              decoration: BoxDecoration(
                color: color.withOpacity(0.12),
                borderRadius: BorderRadius.circular(14),
              ),

              child: Icon(
                icon,
                color: color,
                size: 28,
              ),
            ),

            const SizedBox(width: 16),

            // 📝 TEXT
            Expanded(
              child: Column(
                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [

                  Text(
                    title,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),

                  const SizedBox(height: 4),

                  Text(
                    subtitle,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),

            // ➜ ARROW
            Icon(
              Icons.arrow_forward_ios,
              size: 16,
              color: color,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> openOrderByType(Map<String, dynamic> table,

      String orderType,) async {
    try {
      final response = await _tableService.checkRunningOrder(
        tableId: int.parse(table["tableId"].toString()),
        orderType: orderType,
      );

      // ✅ ORDER EXISTS

      if (response["exists"] == true) {
        Navigator.push(

          context,

          MaterialPageRoute(

            builder: (_) =>
                MenuScreen(

                  tableId: int.parse(
                      table["tableId"]
                      // table["id"]
                          .toString()),

                  tableNumber: int.parse(
                      table["tableNumber"]
                          .toString()),

                  orderId: int.parse(
                      response["orderId"]
                          .toString()),

                  orderType: orderType,
                ),
          ),
        ).then((_) {
          fetchTables();
        });

        return;
      }

      // 🆕 CREATE NEW ORDER FLOW

      Navigator.push(

        context,

        MaterialPageRoute(

          builder: (_) =>
              MenuScreen(

                tableId: int.parse(
                    table["tableId"]
                    // table["id"]
                        .toString()),

                tableNumber: int.parse(
                    table["tableNumber"]
                        .toString()),

                orderId: null,

                orderType: orderType,
              ),
        ),
      ).then((_) {
        fetchTables();
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(

        SnackBar(
          content: Text(e.toString()),
        ),
      );
    }
  }

  // Keeps the glow controller ticking only while at least one table on
  // screen actually needs it, instead of running continuously in the
  // background regardless of whether anything is glowing.
  void _syncGlowController() {
    final bool anyGlow = tables.any(
      (table) =>
          table["hasUnavailableItems"] == 1 ||
          table["hasCustomerUpdate"] == 1,
    );

    if (anyGlow && !_glowController.isAnimating) {
      _glowController.repeat(reverse: true);
    } else if (!anyGlow && _glowController.isAnimating) {
      _glowController.stop();
    }
  }

  Future<void> fetchTables() async {

    try {

      final response = await _tableService.getTables();

      if (response["status"] == true) {

        final newTables =

        List<Map<String, dynamic>>
            .from(response["data"]);

        for (final table in newTables) {

          final bool hasUnavailable =
              table["hasUnavailableItems"] == 1;

          final bool hasCustomerUpdate =
              table["hasCustomerUpdate"] == 1;

          final int tableId =
          int.parse(
            table["tableId"].toString(),
          );

// ---------- Unavailable Items ----------

          if (
          hasUnavailable &&
              !alertedTables.contains(tableId)
          ) {

            alertedTables.add(tableId);

            if (!isFirstWaiterLoad) {

              try {

                await _audioPlayer.play(
                  AssetSource("sounds/alert.mp3"),
                );

              } catch (e) {

                debugPrint("Audio error : $e");

              }
            }
          }

          if (!hasUnavailable) {

            alertedTables.remove(tableId);

          }

// ---------- Customer Updated Order ----------

          if (
          hasCustomerUpdate &&
              !customerUpdatedTables.contains(tableId)
          ) {

            customerUpdatedTables.add(tableId);

            if (!isFirstWaiterLoad) {

              try {

                await _audioPlayer.play(
                  AssetSource("sounds/alert.mp3"),
                );

              } catch (e) {

                debugPrint("Audio error : $e");

              }
            }
          }

          if (!hasCustomerUpdate) {

            customerUpdatedTables.remove(tableId);

          }
        }

        isFirstWaiterLoad = false;
        if (!mounted) return;

        setState(() {

          tables = newTables;

          final pendingList =

              response["pendingCustomerOrders"] ?? [];

          pendingCustomerOrders =

              List<Map<String, dynamic>>.from(pendingList)

                  .map(

                    (e) =>

                    PendingCustomerOrder.fromJson(e),

              )

                  .toList();

          isLoading = false;
        });

        _syncGlowController();
      }

    } catch (e) {

      debugPrint("fetchTables: $e");

      if (!mounted) return;

      setState(() {

        isLoading = false;
      });

      // A failed poll right as the user logs out (background timer firing
      // just as the token gets cleared) isn't a real "couldn't load
      // tables" problem worth surfacing - skip the snackbar in that case,
      // since the app's single shared ScaffoldMessenger would otherwise
      // show it on top of whatever screen (e.g. the login screen) is
      // visible by the time it actually renders.
      if (!UserSession.isLoggedIn) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Couldn't load tables, please try again."),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    final width =
        MediaQuery.of(context).size.width;

    final bool isDesktop = width >= 1200;
    final bool isTablet =
        width >= 700 && width < 1200;

    int columns;

    if (isDesktop) {

      columns = 5;

    }

    else if (isTablet) {

      columns = 3;

    }

    else {

      columns = 2;

    }

    return Scaffold(

      appBar: CommonAppBar(

        title: "Select Table",

        actions: [

          if (isDesktop)

            IconButton(

              tooltip: "Refresh",

              onPressed: fetchTables,

              icon: const Icon(
                Icons.refresh,
              ),

            ),

        ],

      ),

      body: isLoading

          ? const Center(

        child:
        CircularProgressIndicator(),

      )

          : RefreshIndicator(

        onRefresh: () async {

          await fetchTables();

        },

        child: CustomScrollView(

          physics:
          const AlwaysScrollableScrollPhysics(),

          slivers: [

            //--------------------------------------------------
            // TABLE GRID
            //--------------------------------------------------

            SliverPadding(

              padding: EdgeInsets.fromLTRB(

                isDesktop ? 24 : 14,

                isDesktop ? 22 : 14,

                isDesktop ? 24 : 14,

                10,

              ),

              sliver: SliverGrid(

                delegate:

                SliverChildBuilderDelegate(

                      (context, index) {

                    return _buildTableCard(

                      tables[index],

                    );

                  },

                  childCount:
                  tables.length,

                ),

                gridDelegate:

                SliverGridDelegateWithFixedCrossAxisCount(

                  crossAxisCount: columns,

                  crossAxisSpacing:

                  isDesktop ? 18 : 12,

                  mainAxisSpacing:

                  isDesktop ? 18 : 12,

                  childAspectRatio:

                  isDesktop

                      ? 1.02

                      : isTablet

                      ? 0.95

                      : 0.88,

                ),

              ),

            ),

            //--------------------------------------------------
            // PENDING SECTION
            //--------------------------------------------------

            SliverToBoxAdapter(

              child:
              _buildPendingCustomerOrders(),

            ),

            const SliverToBoxAdapter(

              child: SizedBox(

                height: 24,

              ),

            ),

          ],

        ),

      ),

    );

  }

  Widget _buildTableCard(
      Map<String, dynamic> table,
      ) {

    final theme = Theme.of(context);

    final bool isOccupied =
        table["status"] == "Occupied" ||
            table["status"] == "Billing";

    final bool isBilling =
        table["status"] == "Billing";

    final bool hasUnavailable =
        table["hasUnavailableItems"] == 1;

    final bool hasCustomerUpdate =
        table["hasCustomerUpdate"] == 1;

    final String kitchenStatus =
        table["kitchenStatus"]?.toString() ??
            "NEW";

    late Color statusColor;
    late Color lightColor;
    late String statusText;

    if (hasUnavailable) {

      statusColor = Colors.red;
      statusText = "Unavailable";

    }

    else if (hasCustomerUpdate) {

      statusColor = Colors.blue;
      statusText = "New Order";

    }

    else if (!isOccupied) {

      statusColor = Colors.green;
      statusText = "Available";

    }

    else if (isBilling) {

      statusColor = Colors.deepPurple;
      statusText = "Billing";

    }

    else if (kitchenStatus == "READY") {

      statusColor = Colors.teal;
      statusText = "Ready";

    }

    else if (kitchenStatus == "PREPARING") {

      statusColor = Colors.orange;
      statusText = "Preparing";

    }

    else {

      statusColor = Colors.indigo;
      statusText = "Order Sent";

    }

    // A flat shadeXX tint stays exactly as pale in dark mode as in light
    // mode, which reads as a jarring bright patch on a dark card - basing
    // it on the status color itself with low opacity keeps it a subtle,
    // theme-appropriate tint in both.
    lightColor = statusColor.withOpacity(0.15);

    final bool shouldGlow = hasUnavailable || hasCustomerUpdate;

    // Only cards that actually need the glow listen to _glowAnimation -
    // cards that don't need it are built once here and never rebuild on
    // the animation's ticks.
    Widget buildCard() {
        return InkWell(
          borderRadius: BorderRadius.circular(18),

          onTap: () async {

            if (isOccupied) {

              Navigator.push(

                context,

                MaterialPageRoute(

                  builder: (_) => TableOrdersScreen(

                    tableId: int.parse(
                        table["tableId"].toString()),

                    tableNumber: int.parse(
                        table["tableNumber"].toString()),

                    tableStatus: table["status"],

                  ),

                ),

              ).then((_) {

                fetchTables();

              });

            }

            else {

              final orderType = await OrderTypeDialog.show(context);

              if (orderType == null) {
                return;
              }

              await openOrderByType(
                table,
                orderType,
              );

            }

          },

          child: AnimatedContainer(

            duration: const Duration(milliseconds: 180),

            decoration: BoxDecoration(

              color: theme.cardColor,

              borderRadius: BorderRadius.circular(18),

              border: Border.all(
                color: statusColor.withOpacity(.22),
              ),

              boxShadow: shouldGlow
                  ? [

                BoxShadow(
                  color: statusColor.withOpacity(0.45),
                  blurRadius: _glowAnimation.value,
                  spreadRadius: 2,
                ),

                BoxShadow(
                  color: Colors.black.withOpacity(.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),

              ]
                  : [

                BoxShadow(
                  color: Colors.black.withOpacity(.04),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),

              ],

            ),

            child: Stack(

              children: [

                //------------------------------------------------
                // LEFT COLORED BAR
                //------------------------------------------------

                Positioned(

                  left: 0,

                  top: 0,

                  bottom: 0,

                  child: Container(

                    width: 4,

                    decoration: BoxDecoration(

                      color: statusColor,

                      borderRadius:

                      const BorderRadius.only(

                        topLeft:
                        Radius.circular(18),

                        bottomLeft:
                        Radius.circular(18),

                      ),

                    ),

                  ),

                ),

                //------------------------------------------------

                Padding(

                  padding: const EdgeInsets.all(14),

                  child: Column(

                    children: [

                      //------------------------------------------------
                      // TOP ROW
                      //------------------------------------------------

                      Row(

                        children: [

                          Container(

                            padding:
                            const EdgeInsets.all(8),

                            decoration:
                            BoxDecoration(

                              color: lightColor,

                              borderRadius:
                              BorderRadius.circular(
                                  10),

                            ),

                            child: Icon(

                              Icons.restaurant,

                              color: statusColor,

                              size: 20,

                            ),

                          ),

                          const Spacer(),

                          Container(

                            padding:
                            const EdgeInsets.symmetric(

                              horizontal: 10,

                              vertical: 4,

                            ),

                            decoration:
                            BoxDecoration(

                              color: lightColor,

                              borderRadius:
                              BorderRadius.circular(
                                  50),

                            ),

                            child: Text(

                              statusText,

                              style: TextStyle(

                                color: statusColor,

                                fontSize: 11,

                                fontWeight:
                                FontWeight.bold,

                              ),

                            ),

                          ),

                        ],

                      ),

                      const Spacer(),

                      //------------------------------------------------
                      // TABLE LABEL
                      //------------------------------------------------

                      Text(

                        "TABLE",

                        style: TextStyle(

                          fontSize: 11,

                          letterSpacing: 2,

                          color: Theme.of(context).colorScheme.onSurfaceVariant,

                          fontWeight:
                          FontWeight.bold,

                        ),

                      ),

                      const SizedBox(height: 8),

                      //------------------------------------------------
                      // TABLE NUMBER
                      //------------------------------------------------

                      Text(

                        table["tableNumber"]
                            .toString(),

                        style: const TextStyle(

                          fontSize: 38,

                          fontWeight:
                          FontWeight.bold,

                          height: 1,

                        ),

                      ),

                      const SizedBox(height: 12),

                      //------------------------------------------------
                      // FOOTER
                      //------------------------------------------------

                      Text(

                        !isOccupied

                            ? "Tap to take order"

                            : statusText,

                        textAlign:
                        TextAlign.center,

                        style: TextStyle(

                          color: isOccupied

                              ? statusColor

                              : Colors.grey,

                          fontWeight: isOccupied

                              ? FontWeight.w600

                              : FontWeight.normal,

                          fontSize: 12,

                        ),

                      ),

                    ],

                  ),

                ),

              ],

            ),

          ),

        );
    }

    return shouldGlow
        ? AnimatedBuilder(
            animation: _glowAnimation,
            builder: (_, _) => buildCard(),
          )
        : buildCard();
  }

  Widget _buildPendingCustomerOrders() {

    if (pendingCustomerOrders.isEmpty) {
      return const SizedBox();
    }

    final theme = Theme.of(context);

    return Padding(

      padding: const EdgeInsets.fromLTRB(
        16,
        18,
        16,
        0,
      ),

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          Text(

            "Pending Customer Orders",

            style: theme.textTheme.headlineSmall?.copyWith(

              fontWeight: FontWeight.bold,

            ),

          ),

          const SizedBox(height: 14),

          Container(

            padding: const EdgeInsets.all(14),

            decoration: BoxDecoration(

              color: Colors.deepPurple.withOpacity(0.12),

              borderRadius: BorderRadius.circular(16),

              border: Border.all(

                color: Colors.deepPurple.withOpacity(0.3),

              ),

            ),

            child: Row(

              children: [

                Container(

                  width: 46,
                  height: 46,

                  decoration: BoxDecoration(

                    color: Colors.orange.withOpacity(0.15),

                    borderRadius: BorderRadius.circular(12),

                  ),

                  child: const Icon(

                    Icons.notifications_active,

                    color: Colors.orange,

                  ),

                ),

                const SizedBox(width: 14),

                Expanded(

                  child: Column(

                    crossAxisAlignment:
                    CrossAxisAlignment.start,

                    children: [

                      Text(

                        "${pendingCustomerOrders.length} waiting for approval",

                        style: const TextStyle(

                          fontSize: 15,

                          fontWeight: FontWeight.w700,

                        ),

                      ),

                      const SizedBox(height: 2),

                      Text(

                        "Review before sending to kitchen",

                        style: TextStyle(

                          fontSize: 12,

                          color: Theme.of(context).colorScheme.onSurfaceVariant,

                        ),

                      ),

                    ],

                  ),

                ),

              ],

            ),

          ),

          const SizedBox(height: 18),

          ...pendingCustomerOrders.map(

                (order) => Padding(

              padding: const EdgeInsets.only(

                bottom: 14,

              ),

              child: _buildPendingOrderCard(order),

            ),

          ),

        ],

      ),

    );

  }

  Widget _buildPendingOrderCard(
      PendingCustomerOrder order,
      ) {

    final theme = Theme.of(context);

    return Container(

      decoration: BoxDecoration(

        color: theme.cardColor,

        borderRadius: BorderRadius.circular(20),

        border: Border.all(

          color: theme.dividerColor,

        ),

        boxShadow: [

          BoxShadow(

            color: Colors.black.withOpacity(.04),

            blurRadius: 8,

            offset: const Offset(0, 3),

          ),

        ],

      ),

      child: Padding(

        padding: const EdgeInsets.all(16),

        child: Column(

          children: [

            //------------------------------------------------

            Row(

              children: [

                Container(

                  width: 50,
                  height: 50,

                  decoration: BoxDecoration(

                    color: Colors.orange.withOpacity(0.15),

                    borderRadius:
                    BorderRadius.circular(14),

                  ),

                  child: Center(

                    child: Text(

                      order.tableNumber.toString(),

                      style: const TextStyle(

                        color: Colors.deepOrange,

                        fontWeight: FontWeight.bold,

                        fontSize: 20,

                      ),

                    ),

                  ),

                ),

                const SizedBox(width: 14),

                Expanded(

                  child: Column(

                    crossAxisAlignment:
                    CrossAxisAlignment.start,

                    children: [

                      Text(

                        "Table ${order.tableNumber}",

                        style: theme.textTheme.titleMedium
                            ?.copyWith(

                          fontWeight:
                          FontWeight.bold,

                        ),

                      ),

                      const SizedBox(height: 3),

                      Text(

                        "Name: ${order.customerName}",

                        style: TextStyle(

                          color: Theme.of(context).colorScheme.onSurfaceVariant,

                        ),

                      ),

                    ],

                  ),

                ),

                Container(

                  padding:
                  const EdgeInsets.symmetric(

                    horizontal: 10,

                    vertical: 5,

                  ),

                  decoration: BoxDecoration(

                    color: Colors.orange.withOpacity(0.15),

                    borderRadius:
                    BorderRadius.circular(50),

                  ),

                  child: const Text(

                    "NEW",

                    style: TextStyle(

                      color: Colors.deepOrange,

                      fontWeight: FontWeight.bold,

                      fontSize: 11,

                    ),

                  ),

                ),

              ],

            ),

            const SizedBox(height: 16),

            //------------------------------------------------

            Container(

              width: double.infinity,

              padding: const EdgeInsets.all(14),

              decoration: BoxDecoration(

                color: Colors.deepPurple.withOpacity(0.12),

                borderRadius:
                BorderRadius.circular(14),

              ),

              child: Row(

                children: [

                  Icon(

                    Icons.restaurant,

                    color: Colors.deepPurple,

                    size: 18,

                  ),

                  const SizedBox(width: 10),

                  Text(

                    "${order.totalQuantity} Items",

                    style: const TextStyle(

                      fontWeight: FontWeight.w600,

                    ),

                  ),

                ],

              ),

            ),

            const SizedBox(height: 18),

            //------------------------------------------------

            SizedBox(

              width: double.infinity,

              height: 48,

              child: ElevatedButton.icon(

                style: ElevatedButton.styleFrom(

                  elevation: 0,

                  backgroundColor:
                  Colors.deepPurple,

                  foregroundColor:
                  Colors.white,

                  shape: RoundedRectangleBorder(

                    borderRadius:
                    BorderRadius.circular(14),

                  ),

                ),

                icon: const Icon(

                  Icons.rate_review_outlined,

                  size: 18,

                ),

                label: const Text(

                  "Review Order",

                ),

                onPressed: () {

                  Navigator.push(

                    context,

                    MaterialPageRoute(

                      builder: (_) => MenuScreen(

                        tableId: order.tableId,

                        tableNumber:
                        order.tableNumber,

                        orderId: order.orderId,

                        orderType: "Dine-In",

                        customerName:
                        order.customerName,

                        isPendingApproval: true,

                      ),

                    ),

                  ).then((_) {

                    fetchTables();

                  });

                },

              ),

            ),

          ],

        ),

      ),

    );

  }

}
