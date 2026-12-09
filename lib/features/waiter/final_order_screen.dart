import 'package:flutter/material.dart';
import 'package:restaurant_management/common_app_bar.dart';
import 'package:restaurant_management/core/session/user_session.dart';

import '../../customer/services/customer_session_service.dart';
import '../../services/kitchen_service.dart';
import '../../services/order_service.dart';
import '../../widgets/dialogs/common_status_dialog.dart';

class FinalOrderScreen extends StatefulWidget {
  final int tableNumber;
  final Map<String, Map<String, dynamic>> cartItems;
  final double totalAmount;
  final int tableId;
  final int? runningOrderId;
  final Map<String, int> originalOrderQuantities;
  final String instruction;
  final String orderType;
  final bool isCounterOrder;
  final String? customerName;
  final bool isCustomerOrder;
  final int restaurantId;
  final bool isPendingApproval;

  const FinalOrderScreen({
    super.key,
    required this.tableNumber,
    required this.cartItems,
    required this.totalAmount,
    required this.tableId,
    required this.runningOrderId,
    required this.originalOrderQuantities,
    required this.instruction,
    required this.orderType,
    required this.restaurantId,
    this.isCounterOrder = false,
    this.customerName,
    this.isCustomerOrder = false,
    this.isPendingApproval = false,
  });

  @override
  State<FinalOrderScreen> createState() => _FinalOrderScreenState();

}

class _FinalOrderScreenState extends State<FinalOrderScreen> {

  final OrderService _orderService = OrderService();
  final KitchenService _kitchenService = KitchenService();
  bool isPlacingOrder = false;
  Set<String> unavailableItemNames = {};

  @override
  void initState() {
    super.initState();

    fetchUnavailableItems();
  }

  double get totalAmount {
    double sum = 0;
    widget.cartItems.forEach((key, item) {
      double price = (item["price"] as num).toDouble();
      int quantity = (item["quantity"] as num).toInt();

      // sum += (item["price"] as double) * (item["quantity"] as int);
      sum += price * quantity;
    });
    return sum;
  }

  void increaseQty(String key) {
    setState(() {
      widget.cartItems[key]!["quantity"] += 1;
    });
  }

  Future<void> _onPlaceOrderPressed() async {

    setState(() {
      isPlacingOrder = true;
    });

    final List<Map<String, dynamic>> items = [];

    widget.cartItems.forEach((key, item) {

      items.add({

        "itemId": item["itemId"],

        "name": item["name"],

        "portionType": item["portionType"],

        "price": item["price"],

        "quantity": item["quantity"],

      });

    });

    Map<String, dynamic> response;

    // ============================
    // ACCEPT PENDING CUSTOMER ORDER
    // ============================

    if (widget.isPendingApproval) {

      response = await _orderService.updateOrder(

        orderId: widget.runningOrderId!,

        items: items,

        instruction: widget.instruction,

      );

      if (response["status"] == true) {

        response = await _orderService.acceptCustomerOrder(

          orderId: widget.runningOrderId!,

          waiterId: UserSession.userId!,

        );

      }

    }

    // ============================
    // UPDATE EXISTING ORDER
    // ============================

    else if (widget.runningOrderId != null) {

      if (widget.isCustomerOrder) {

        final orderToken =
            await CustomerSessionService().getOrderToken();

        response = await _orderService.updateCustomerOrder(

          orderId: widget.runningOrderId!,

          restaurantId: widget.restaurantId,

          items: items,

          instruction: widget.instruction,

          orderToken: orderToken,

        );

      }

      else {

        response = await _orderService.updateOrder(

          orderId: widget.runningOrderId!,

          items: items,

          instruction: widget.instruction,

        );

      }

    }

    // ============================
    // FIRST CUSTOMER ORDER
    // ============================

    else if (widget.isCustomerOrder) {

      response = await _orderService.placeCustomerOrder(

        restaurantId: widget.restaurantId,

        tableId: widget.tableId,

        items: items,

        instruction: widget.instruction,

        customerName: widget.customerName,

      );

      if (response["status"] == true) {

        await CustomerSessionService().updateOrderId(

          response["orderId"],

          orderToken: response["orderToken"],

        );

      }

    }

    // ============================
    // NEW WAITER / COUNTER ORDER
    // ============================

    else {

      response = await _orderService.createOrder(

        tableId: widget.tableId,

        waiterId: UserSession.userId!,

        items: items,

        instruction: widget.instruction,

        orderType: widget.orderType,

        isCounterOrder: widget.isCounterOrder,

        customerName: widget.customerName,

      );

    }

    if (mounted) {

      setState(() {

        isPlacingOrder = false;

      });

    }

    if (response["status"] != true) {

      ScaffoldMessenger.of(context).showSnackBar(

        SnackBar(

          content: Text(

            response["message"],

          ),

        ),

      );

      return;

    }

    // ============================
    // CUSTOMER ORDER ACCEPTED
    // ============================

    if (widget.isPendingApproval) {

      final ok = await CommonStatusDialog.show(

        context: context,

        type: DialogType.success,

        title: "Order Accepted",

        message:
        "Customer order has been accepted successfully.",

        buttonText: "Continue",

      );

      if (ok == true && mounted) {

        Navigator.popUntil(

          context,

              (route) => route.isFirst,

        );

      }

    }

    // ============================
    // CUSTOMER ORDER PLACED / UPDATED
    // ============================

    else if (widget.isCustomerOrder) {

      final ok = await CommonStatusDialog.show(

        context: context,

        type: DialogType.success,

        title: "Order Sent",

        message:
        "Your order has been sent to the restaurant.\n"
            "You can continue browsing the menu while it is being reviewed.",

        buttonText: "Continue",

      );

      if (ok == true && mounted) {

        Navigator.pop(

          context,

          widget.runningOrderId ?? response["orderId"],

        );

      }

    }

    // ============================
    // WAITER UPDATED ORDER
    // ============================

    else if (widget.runningOrderId != null) {

      await CommonStatusDialog.show(

        context: context,

        type: DialogType.success,

        title: "Order Updated",

        message:
        "Order has been updated successfully.",

      );

      if (mounted) {

        Navigator.pop(

          context,

          widget.runningOrderId,

        );

      }

    }

    // ============================
    // NEW WAITER ORDER
    // ============================

    else {

      final ok = await CommonStatusDialog.show(

        context: context,

        type: DialogType.success,

        title: "Order Placed",

        message:
        "Order has been placed successfully.",

      );

      if (ok == true && mounted) {

        Navigator.popUntil(

          context,

              (route) => route.isFirst,

        );

      }

    }

  }

  void decreaseQty(String key) {
    int currentQty =
        int.tryParse(widget.cartItems[key]!["quantity"].toString()) ?? 0;

    if (widget.runningOrderId != null &&
        widget.originalOrderQuantities.containsKey(key) &&
        (currentQty - 1) <
            widget.originalOrderQuantities[key]!) {
      showDialog(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text("Modify Existing Order?"),
            content: const Text(
                "This item was already placed. Do you want to decrease its quantity?"),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _actuallyDecrease(key);
                },
                child: const Text("OK"),
              ),
            ],
          );
        },
      );
    } else {
      _actuallyDecrease(key);
    }
  }

  void _actuallyDecrease(String key) {
    setState(() {
      if (widget.cartItems.containsKey(key)) {
        int currentQty =
            int.tryParse(widget.cartItems[key]!["quantity"].toString()) ?? 0;

        if (currentQty > 1) {
          widget.cartItems[key]!["quantity"] = currentQty - 1;
        } else {
          widget.cartItems.remove(key);
        }
      }
    });
  }

  Future<void> fetchUnavailableItems() async {
    try {
      final response = await _kitchenService.getUnavailableItems();

      if (

      response["status"] == true

      ) {
        setState(() {
          unavailableItemNames =

              (

                  response["data"]

                  as List

              )
                  .map<String>((item) {
                return item["itemName"]
                    .toString();
              })
                  .toSet();
        });
      }
    } catch (e) {
      debugPrint(

        "Error fetching unavailable items: $e",
      );
    }
  }

  @override
  Widget build(BuildContext context) {

    final theme = Theme.of(context);

    return Scaffold(

      backgroundColor:
      theme.scaffoldBackgroundColor,

      appBar: CommonAppBar(

        title:
        "Table ${widget.tableNumber} - Final Order",

      ),

      body: Stack(

        children: [

          Positioned(

            top: -120,

            right: -120,

            child: Container(

              width: 260,

              height: 260,

              decoration: BoxDecoration(

                color: const Color(0xff5B5CEB)

                    .withOpacity(.06),

                shape: BoxShape.circle,

              ),

            ),

          ),

          Positioned(

            left: -80,

            bottom: 120,

            child: Container(

              width: 180,

              height: 180,

              decoration: BoxDecoration(

                color: Colors.orange
                    .withOpacity(.05),

                shape: BoxShape.circle,

              ),

            ),

          ),

          Column(

            children: [

              Expanded(

                child: _buildOrderList(),

              ),

              _buildBottomSummary(),

            ],

          ),

        ],

      ),

    );

  }

  Widget _buildOrderList() {

    if (widget.cartItems.isEmpty) {

      return _buildEmptyState();

    }

    return ListView.builder(

      physics: const BouncingScrollPhysics(),

      padding: EdgeInsets.fromLTRB(

        isDesktop ? 140 : pagePadding.left,

        18,

        isDesktop ? 140 : pagePadding.right,

        160,

      ),

      itemCount: widget.cartItems.length,

      itemBuilder: (context, index) {

        final entry =
        widget.cartItems.entries.elementAt(index);

        return Padding(

          padding: const EdgeInsets.only(bottom: 14),

          child: _buildOrderCard(entry),

        );

      },

    );

  }

  Widget _buildEmptyState() {

    return Center(

      child: Padding(

        padding: const EdgeInsets.all(32),

        child: Column(

          mainAxisAlignment: MainAxisAlignment.center,

          children: [

            Container(

              width: 120,

              height: 120,

              decoration: BoxDecoration(

                color: Theme.of(context).colorScheme.primary.withOpacity(0.08),

                shape: BoxShape.circle,

              ),

              child: const Icon(

                Icons.shopping_cart_outlined,

                size: 64,

                color: Color(0xff5B5CEB),

              ),

            ),

            const SizedBox(height: 28),

            const Text(

              "Your cart is empty",

              style: TextStyle(

                fontSize: 24,

                fontWeight: FontWeight.bold,

              ),

            ),

            const SizedBox(height: 8),

            Text(

              "Go back and add delicious dishes.",

              textAlign: TextAlign.center,

              style: TextStyle(

                color: Theme.of(context).colorScheme.onSurfaceVariant,

                fontSize: 15,

              ),

            ),

            const SizedBox(height: 28),

            FilledButton.icon(

              onPressed: () {

                Navigator.pop(context, true);

              },

              icon: const Icon(Icons.restaurant_menu),

              label: const Text("Browse Menu"),

            ),

          ],

        ),

      ),

    );

  }

  Widget _buildOrderCard(

      MapEntry<String, dynamic> entry,

      ) {

    final theme = Theme.of(context);

    final isDark = theme.brightness == Brightness.dark;

    final item = entry.value;

    final int changeType =
        int.tryParse(
          item["changeType"].toString(),
        ) ??
            0;

    final key = entry.key;

    final bool unavailable =

    unavailableItemNames.contains(

      item["name"],

    );

    final int qty =

    (item["quantity"] as num).toInt();

    final double price =

    (item["price"] as num).toDouble();

    final double amount = qty * price;

    return Material(

      color: Colors.transparent,

      child: InkWell(

        borderRadius: BorderRadius.circular(22),

        onTap: () {},

        child: AnimatedContainer(

          duration: const Duration(

            milliseconds: 180,

          ),

          padding: const EdgeInsets.all(16),

          decoration: BoxDecoration(

            color: unavailable
                ? Colors.red.withOpacity(isDark ? 0.15 : 0.06)
                : theme.cardColor,

            borderRadius: BorderRadius.circular(22),

            border: Border.all(

              color: unavailable

                  ? Colors.red.shade100

                  : theme.dividerColor,

            ),

            boxShadow: [

              BoxShadow(

                color: Colors.black.withOpacity(.05),

                blurRadius: 14,

                offset: const Offset(0, 5),

              ),

            ],

          ),

          child: Column(

            children: [

              //------------------------------------------------

              Row(

                crossAxisAlignment:

                CrossAxisAlignment.start,

                children: [

                  //------------------------------------------------

                  Expanded(

                    child: Column(

                      crossAxisAlignment:

                      CrossAxisAlignment.start,

                      children: [

                        if (unavailable) ...[

                          _buildUnavailableBadge(),

                          const SizedBox(height: 8),

                        ],

                        Row(

                          crossAxisAlignment: CrossAxisAlignment.start,

                          children: [

                            Expanded(

                              child: Text(

                                item["name"],

                                maxLines: 2,

                                overflow: TextOverflow.ellipsis,

                                style: const TextStyle(

                                  fontSize: 18,

                                  fontWeight: FontWeight.w700,

                                  height: 1.2,

                                ),

                              ),

                            ),

                            if (changeType != 0) ...[
                              const SizedBox(width: 8),
                              _buildChangeBadge(changeType),
                            ],

                          ],

                        ),

                        const SizedBox(height: 6),

                        Container(

                          padding:

                          const EdgeInsets.symmetric(

                            horizontal: 10,

                            vertical: 5,

                          ),

                          decoration: BoxDecoration(

                            color: const Color(

                              0xffEEF2FF,

                            ),

                            borderRadius:

                            BorderRadius.circular(

                              20,

                            ),

                          ),

                          child: Text(

                            item["portionType"],

                            style: const TextStyle(

                              fontWeight:

                              FontWeight.w600,

                              fontSize: 11,

                              color: Color(

                                0xff5B5CEB,

                              ),

                            ),

                          ),

                        ),

                        const SizedBox(height: 10),

                        Text(

                          "₹${price.toStringAsFixed(2)} × $qty",

                          style: TextStyle(

                            color:

                            theme.colorScheme.onSurfaceVariant,

                            fontWeight:

                            FontWeight.w500,

                          ),

                        ),

                      ],

                    ),

                  ),

                  const SizedBox(width: 16),

                  //------------------------------------------------

                  _buildQtyStepper(

                    key,

                    qty,

                    unavailable,

                  ),

                ],

              ),

              const SizedBox(height: 16),

              Divider(

                color: theme.dividerColor,

                thickness: 1,

                height: 1,

              ),

              const SizedBox(height: 14),

              Row(

                children: [

                  Text(

                    "Amount",

                    style: TextStyle(

                      color: theme.colorScheme.onSurfaceVariant,

                      fontSize: 13,

                    ),

                  ),

                  const Spacer(),

                  Text(

                    "₹${amount.toStringAsFixed(2)}",

                    style: TextStyle(

                      color:

                      theme.colorScheme.primary,

                      fontWeight: FontWeight.bold,

                      fontSize: 20,

                    ),

                  ),

                ],

              ),

            ],

          ),

        ),

      ),

    );

  }

  Widget _buildChangeBadge(int changeType) {

    Color color;
    String text;

    switch (changeType) {

      case 1:
        color = Colors.green;
        text = "NEW";
        break;

      case 2:
        color = Colors.blue;
        text = "+QTY";
        break;

      case 3:
        color = Colors.orange;
        text = "-QTY";
        break;

      default:
        return const SizedBox.shrink();

    }

    return Container(

      padding: const EdgeInsets.symmetric(
        horizontal: 8,
        vertical: 4,
      ),

      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),

      child: Text(

        text,

        style: const TextStyle(
          color: Colors.white,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: .5,
        ),
      ),
    );
  }

  Widget _buildUnavailableBadge() {

    return Container(

      margin: const EdgeInsets.only(

        bottom: 10,

      ),

      padding: const EdgeInsets.symmetric(

        horizontal: 10,

        vertical: 4,

      ),

      decoration: BoxDecoration(

        color: Colors.red,

        borderRadius:

        BorderRadius.circular(20),

      ),

      child: const Row(

        mainAxisSize: MainAxisSize.min,

        children: [

          Icon(

            Icons.warning,

            color: Colors.white,

            size: 13,

          ),

          SizedBox(width:4),

          Text(

            "Unavailable",

            style: TextStyle(

              color: Colors.white,

              fontSize: 11,

              fontWeight: FontWeight.bold,

            ),

          ),

        ],

      ),

    );

  }

  Widget _buildQtyStepper(

      String key,

      int qty,

      bool unavailable,

      ) {

    return Container(

      decoration: BoxDecoration(

        color: Theme.of(context).colorScheme.primary.withOpacity(0.08),

        borderRadius:

        BorderRadius.circular(14),

      ),

      padding: const EdgeInsets.symmetric(

        horizontal: 6,

        vertical: 4,

      ),

      child: Row(

        mainAxisSize: MainAxisSize.min,

        children: [

          _stepperButton(

            Icons.remove,

                () {

              decreaseQty(key);

            },

          ),

          SizedBox(

            width: 30,

            child: Center(

              child: Text(

                qty.toString(),

                style: const TextStyle(

                  fontWeight:

                  FontWeight.bold,

                ),

              ),

            ),

          ),

          _stepperButton(

            Icons.add,

            unavailable

                ? null

                : () {

              increaseQty(key);

            },

          ),

        ],

      ),

    );

  }

  Widget _stepperButton(

      IconData icon,

      VoidCallback? onTap,

      ) {

    return InkWell(

      onTap: onTap,

      borderRadius:

      BorderRadius.circular(10),

      child: AnimatedContainer(

        duration: const Duration(

          milliseconds: 180,

        ),

        width: 28,

        height: 28,

        decoration: BoxDecoration(

          color: onTap == null

              ? Theme.of(context).colorScheme.primary.withOpacity(0.04)

              : Theme.of(context).cardColor,

          borderRadius:

          BorderRadius.circular(10),

        ),

        child: Icon(

          icon,

          size: 18,

          color:

          onTap == null

              ? Theme.of(context).disabledColor

              : const Color(0xff5B5CEB),

        ),

      ),

    );

  }

  Widget _buildBottomSummary() {

    final theme = Theme.of(context);


    return Container(

      decoration: BoxDecoration(

        color: theme.cardColor,

        borderRadius: const BorderRadius.only(

          topLeft: Radius.circular(28),

          topRight: Radius.circular(28),

        ),

        boxShadow: [

          BoxShadow(

            color: Colors.black.withOpacity(.08),

            blurRadius: 25,

            offset: const Offset(0, -5),

          ),

        ],

      ),

      child: SafeArea(

        top: false,

        child: Padding(

          padding: EdgeInsets.fromLTRB(

            isDesktop ? 140 : pagePadding.left,

            22,

            isDesktop ? 140 : pagePadding.right,

            18,

          ),

          child: Column(

            mainAxisSize: MainAxisSize.min,

            children: [

              Row(

                children: [

                  const Expanded(

                    child: Text(

                      "Total Amount",

                      style: TextStyle(

                        fontSize: 22,

                        fontWeight: FontWeight.bold,

                      ),

                    ),

                  ),

                  Text(

                    "₹${totalAmount.toStringAsFixed(2)}",

                    style: TextStyle(

                      fontSize: 24,

                      fontWeight: FontWeight.bold,

                      color:
                      theme.colorScheme.primary,

                    ),

                  ),

                ],

              ),

              const SizedBox(height: 24),

              _buildPrimaryButton(),

            ],

          ),

        ),

      ),

    );

  }

  Widget _buildPrimaryButton() {

    return SizedBox(

      width: double.infinity,

      height: 58,

      child: ElevatedButton.icon(

        style: ElevatedButton.styleFrom(

          elevation: 0,

          backgroundColor:

          const Color(0xff5B5CEB),

          foregroundColor: Colors.white,

          shape: RoundedRectangleBorder(

            borderRadius:

            BorderRadius.circular(18),

          ),

        ),

        onPressed:

        isPlacingOrder

            ? null

            : _onPlaceOrderPressed,

        icon: isPlacingOrder

            ? const SizedBox(

          width: 18,

          height: 18,

          child:

          CircularProgressIndicator(

            strokeWidth: 2,

            color: Colors.white,

          ),

        )

            : const Icon(

          Icons.check_circle,

        ),

        label: Text(

          isPlacingOrder

              ? "Processing..."

              : widget.isPendingApproval

              ? "Accept Order"

              : widget.runningOrderId == null

              ? "Place Order"

              : "Update Order",

          style: const TextStyle(

            fontSize: 17,

            fontWeight: FontWeight.bold,

          ),

        ),

      ),

    );

  }

  bool get isDesktop =>

      MediaQuery.of(context).size.width >= 1200;

  bool get isTablet =>

      MediaQuery.of(context).size.width >= 700 &&
          MediaQuery.of(context).size.width < 1200;

  bool get isMobile =>

      MediaQuery.of(context).size.width < 700;

  EdgeInsets get pagePadding {

    if (isDesktop) {

      return const EdgeInsets.symmetric(

        horizontal: 28,

      );

    }

    if (isTablet) {

      return const EdgeInsets.symmetric(

        horizontal: 22,

      );

    }

    return const EdgeInsets.symmetric(

      horizontal: 16,

    );

  }


}
