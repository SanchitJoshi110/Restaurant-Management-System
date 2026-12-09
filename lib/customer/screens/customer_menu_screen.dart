import 'dart:async';

import 'package:flutter/material.dart';
import 'package:restaurant_management/customer/models/customer_session.dart';
import 'package:restaurant_management/services/order_service.dart';

import '../../features/waiter/final_order_screen.dart';
import '../../services/menu_service.dart';
import '../../services/order_fetch_service.dart';
import '../../widgets/dialogs/common_status_dialog.dart';
import '../../widgets/veg_nonveg_mark.dart';
import '../services/customer_session_service.dart';
import 'customer_landing_screen.dart';

class CustomerMenuScreen extends StatefulWidget {

  final CustomerSession session;

  final int? orderId;

  const CustomerMenuScreen({

    super.key,

    required this.session,

    this.orderId,

  });

  @override
  State<CustomerMenuScreen> createState() => _CustomerMenuScreenState();
}

class _CustomerMenuScreenState extends State<CustomerMenuScreen> {

  final MenuService _menuService = MenuService();
  List<Map<String, dynamic>> menuItems = [];
  bool isMenuLoading = true;
  bool isLoadingOrder = true;
  final ScrollController categoryScrollController = ScrollController();

  final Map<String, Map<String, dynamic>> cart = {};

  Map<String, List<Map<String, dynamic>>> groupedItems = {};
  List<String> categories = [];
  String selectedCategory = "";

  final Map<String, GlobalKey> categoryKeys = {};

  final TextEditingController searchController = TextEditingController();
  final TextEditingController instructionController = TextEditingController();
  String searchQuery = "";

  int? runningOrderId;

  final OrderFetchService _orderFetchService = OrderFetchService();

  Map<String, int> originalOrderQuantities = {};

  Timer? _statusTimer;

  OrderService _orderService = OrderService();

  bool get isDesktop =>
      MediaQuery.of(context).size.width >= 1200;

  bool get isTablet =>
      MediaQuery.of(context).size.width >= 700 &&
          MediaQuery.of(context).size.width < 1200;

  bool get isMobile =>
      MediaQuery.of(context).size.width < 700;

  int _menuColumns() {

    final width = MediaQuery.of(context).size.width;

    if (width >= 1500) return 5;

    if (width >= 1200) return 4;

    if (width >= 900) return 3;

    if (width >= 600) return 2;

    return 1;

  }

  double _cardAspectRatio() {

    final width = MediaQuery.of(context).size.width;

    if (width >= 1200) return .86;

    if (width >= 900) return .82;

    if (width >= 600) return .80;

    return .92;

  }

  @override
  void initState() {
    super.initState();

    loadMenu();

    runningOrderId = widget.orderId;

    if (widget.orderId != null) {
      loadRunningOrder();

      startStatusPolling();
    }

    else {
      isLoadingOrder = false;
    }
  }

  @override
  void dispose() {
    _statusTimer?.cancel();

    super.dispose();
  }

  void startStatusPolling() {
    _statusTimer?.cancel();

    _statusTimer = Timer.periodic(

      const Duration(seconds: 5),

          (_) {
        checkOrderStatus();
      },

    );
  }

  Future<void> checkOrderStatus() async {
    if (runningOrderId == null) {
      return;
    }

    final orderToken =
        await CustomerSessionService().getOrderToken();

    final response =

    await _orderService.getCustomerOrderStatus(

      orderId: runningOrderId!,

      restaurantId: widget.session.restaurantId,

      orderToken: orderToken,

    );

    if (

    response["status"] != true ||

        !mounted

    ) {
      return;
    }

    if (

    response["orderStatus"] == "Completed"

    ) {
      _statusTimer?.cancel();

      await CustomerSessionService()
          .clearSession();

      await CommonStatusDialog.show(

        context: context,

        type: DialogType.success,

        title: "Thank You!",

        message:

        "Your dining session has been completed.\n\n"
            "We hope you enjoyed your meal.\n"
            "Thank you for choosing us.",

        buttonText: "Finish",

      );

      if (!mounted) {
        return;
      }

      Navigator.pushAndRemoveUntil(

        context,

        MaterialPageRoute(

          builder: (_) =>

              CustomerLandingScreen(

                restaurantId:

                widget.session.restaurantId,

              ),

        ),

            (route) => false,

      );
    }
  }

  dynamic getSelectedPrice(Map<String, dynamic> item,) {
    return item["dineInPrice"] ??
        item["takeawayPrice"];
  }


  double getSelectedPriceAsDouble(Map<String, dynamic> item,) {
    return double.tryParse(
      getSelectedPrice(item).toString(),
    ) ??
        0.0;
  }

  Future<void> loadRunningOrder() async {
    cart.clear(); // 🔥 Important

    if (runningOrderId == null) {
      setState(() {
        isLoadingOrder = false;
      });

      return;
    }

    final orderToken =
        await CustomerSessionService().getOrderToken();

    final response =
    await _orderFetchService.getCustomerRunningOrder(

      orderId: runningOrderId!,

      restaurantId: widget.session.restaurantId,

      orderToken: orderToken,

    );

    if (response["status"] == true) {
      runningOrderId = response["orderId"];

      startStatusPolling();

      instructionController.text =
          response["instruction"]?.toString() ?? "";

      for (var item in response["items"]) {
        String portionType =

            item["portionType"]
                ?.toString() ??

                "FULL";

        String cartKey =

            "${item["itemId"]}_$portionType";

        String name =

        item["itemName"];

        int qty =

            int.tryParse(
              item["quantity"].toString(),
            ) ?? 0;

        double price =

            double.tryParse(
              item["price"].toString(),
            ) ?? 0.0;

        cart[cartKey] = {

          "itemId":
          item["itemId"],

          "name":
          name,

          "portionType":
          portionType,

          "price":
          price,

          "quantity":
          qty,
        };

        originalOrderQuantities[cartKey] = qty;
      }
    }

    if (mounted) {
      setState(() {
        isLoadingOrder = false;
      });
    }
  }

  Future<void> loadMenu() async {
    final data = await _menuService.getMenu(
      restaurantId: widget.session.restaurantId,);

    Map<String, List<Map<String, dynamic>>> tempMap = {};

    for (var item in data) {
      String category = item["category"]?.toString() ?? "Others";

      if (!tempMap.containsKey(category)) {
        tempMap[category] = [];
      }

      tempMap[category]!.add(item);

      categoryKeys.clear();

      for (var category in categories) {
        categoryKeys[category] = GlobalKey();
      }
    }

    setState(() {
      menuItems = data;
      groupedItems = tempMap;

      categories = ["All", ...tempMap.keys.toList()];
      selectedCategory = "All";

      categories.sort((a, b) {
        final listA = tempMap[a];
        final listB = tempMap[b];

        if (listA == null || listA.isEmpty) return 1;
        if (listB == null || listB.isEmpty) return -1;

        final orderA = listA[0]["displayOrder"] ?? 999;
        final orderB = listB[0]["displayOrder"] ?? 999;

        return orderA.compareTo(orderB);
      });

      isMenuLoading = false;
    });
  }

  List<Map<String, dynamic>> get filteredItems {
    return menuItems
        .where((item) =>
    item["category"]?.toString() == selectedCategory)
        .toList();
  }

  void addToCart(Map<String, dynamic> item, {
    String portionType = "FULL",
    int quantity = 1,
  }) {
    setState(() {
      String cartKey =

          "${item["itemId"]}_$portionType";

      double selectedPrice;

      if (portionType == "HALF") {
        selectedPrice = double.tryParse(

          (
              item["dineinPriceH"] ??
                  item["takeawayPriceH"]

          ).toString(),

        ) ?? 0.0;
      } else {
        selectedPrice =
            getSelectedPriceAsDouble(item);
      }

      if (cart.containsKey(cartKey)) {
        int currentQty =

            int.tryParse(
              cart[cartKey]!["quantity"]
                  .toString(),
            ) ??
                0;

        cart[cartKey]!["quantity"] =
            currentQty + quantity;
      } else {
        cart[cartKey] = {

          "itemId":
          item["itemId"],

          "name":
          item["itemName"],

          "portionType":
          portionType,

          "price":
          selectedPrice,

          "quantity":
          quantity,
        };
      }
    });
  }

  void showAddItemSheet(
      Map<String, dynamic> item,
      ) {

    String selectedPortion = "FULL";

    int quantity = 1;

    final bool hasHalfPlate =

        (item["dineinPriceH"] != null &&
            item["dineinPriceH"]
                .toString()
                .isNotEmpty)

            ||

            (item["takeawayPriceH"] != null &&
                item["takeawayPriceH"]
                    .toString()
                    .isNotEmpty);

    showModalBottomSheet(

      context: context,

      isScrollControlled: true,

      backgroundColor: Colors.transparent,

      builder: (_) {

        return StatefulBuilder(

          builder: (context, setModalState) {

            double currentPrice;

            if (

            selectedPortion == "HALF"

                &&

                hasHalfPlate

            ) {

              currentPrice =

                  double.tryParse(

                    item["dineinPriceH"].toString(),

                  ) ??

                      0;

            }

            else {

              currentPrice =

                  getSelectedPriceAsDouble(item);

            }

            final double totalPrice =

                currentPrice * quantity;

            return SafeArea(

              child: AnimatedPadding(

                duration:

                const Duration(

                  milliseconds: 250,

                ),

                curve:

                Curves.easeOut,

                padding: EdgeInsets.only(

                  bottom:

                  MediaQuery.of(context)

                      .viewInsets

                      .bottom,

                ),

                child: Container(

                  decoration: BoxDecoration(

                    color: Theme.of(context).cardColor,

                    borderRadius:

                    BorderRadius.vertical(

                      top: Radius.circular(28),

                    ),

                  ),

                  child: SingleChildScrollView(

                    child: Padding(

                      padding: const EdgeInsets.fromLTRB(

                        20,

                        12,

                        20,

                        24,

                      ),

                      child: Column(

                        mainAxisSize:

                        MainAxisSize.min,

                        crossAxisAlignment:

                        CrossAxisAlignment.start,

                        children: [

                          //------------------------------------------------
                          // Handle
                          //------------------------------------------------

                          Center(

                            child: Container(

                              width: 46,

                              height: 5,

                              decoration: BoxDecoration(

                                color:

                                Theme.of(context).dividerColor,

                                borderRadius:

                                BorderRadius.circular(20),

                              ),

                            ),

                          ),

                          const SizedBox(height: 18),

                          //------------------------------------------------
                          // Header
                          //------------------------------------------------

                          _buildBottomSheetHeader(

                            item,

                          ),

                          const SizedBox(height: 20),

                          //------------------------------------------------
                          // Hero Image
                          //------------------------------------------------

                          _buildBottomSheetImage(

                            item,

                          ),

                          const SizedBox(height: 24),

                          //------------------------------------------------
                          // Portion Selector
                          //------------------------------------------------

                          _buildPortionSelector(

                            item: item,

                            hasHalfPlate: hasHalfPlate,

                            selectedPortion:
                            selectedPortion,

                            onChanged:

                                (portion) {

                              setModalState(() {

                                selectedPortion =
                                    portion;

                              });

                            },

                          ),

                          const SizedBox(height: 26),

                          //------------------------------------------------
                          // Quantity + Add Button
                          //------------------------------------------------

                          _buildBottomActionRow(

                            quantity: quantity,

                            totalPrice: totalPrice,

                            onMinus: () {

                              if (

                              quantity > 1

                              ) {

                                setModalState(() {

                                  quantity--;

                                });

                              }

                            },

                            onPlus: () {

                              setModalState(() {

                                quantity++;

                              });

                            },

                            onAdd: () {

                              Navigator.pop(context);

                              addToCart(

                                item,

                                portionType: selectedPortion,

                                quantity: quantity,

                              );

                            },

                          ),

                        ],

                      ),

                    ),

                  ),

                ),

              ),

            );

          },

        );

      },

    );

  }

  Future<void> handleAddItem(Map<String, dynamic> item,) async {
    showAddItemSheet(item);
  }

  void removeFromCart(Map<String, dynamic> item,) {
    String cartKey =
        "${item["itemId"]}_${item["portionType"] ?? "FULL"}";

    if (!cart.containsKey(cartKey)) {
      return;
    }

    _actuallyRemove(cartKey);
  }

  void _actuallyRemove(String cartKey,) {
    setState(() {
      int currentQty =

          int.tryParse(

            cart[cartKey]!["quantity"]
                .toString(),

          ) ?? 0;

      if (currentQty > 1) {
        cart[cartKey]!["quantity"] =
            currentQty - 1;
      } else {
        cart.remove(
          cartKey,
        );
      }
    });
  }

  List<Map<String, dynamic>> get searchedItems {
    if (searchQuery.isEmpty) return [];

    return menuItems.where((item) {
      final name = item["itemName"].toString().toLowerCase();
      return name.contains(searchQuery);
    }).toList();
  }

  double get total {
    double sum = 0;

    cart.forEach((key, item) {
      double price =

          double.tryParse(
            item["price"].toString(),
          ) ?? 0.0;

      int quantity =

          int.tryParse(
            item["quantity"].toString(),
          ) ?? 0;

      sum += price * quantity;
    });

    return sum;
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: Theme.of(context).scaffoldBackgroundColor,

      body: SafeArea(

        child: Column(

          children: [

            _buildHeader(),

            _buildSearchAndCategories(),

            Expanded(

              child: isMenuLoading || isLoadingOrder

                  ? const Center(

                child: CircularProgressIndicator(),

              )

                  : _buildMenuBody(),

            ),

          ],

        ),

      ),

        bottomNavigationBar: cart.isEmpty
            ? null
            : SafeArea(
          child: SizedBox(
            height: 90,
            child: _buildCartBar(),
          ),
        ),

    );

  }

  Widget _buildBottomActionRow({

    required int quantity,

    required double totalPrice,

    required VoidCallback onMinus,

    required VoidCallback onPlus,

    required VoidCallback onAdd,

  }) {

    return Row(

      children: [

        //--------------------------------------
        // Quantity Stepper
        //--------------------------------------

        Container(

          decoration: BoxDecoration(

            color: Theme.of(context).colorScheme.primary.withOpacity(0.08),

            borderRadius: BorderRadius.circular(18),

            border: Border.all(

              color: Theme.of(context).dividerColor,

            ),

          ),

          child: Row(

            children: [

              _stepperIcon(

                icon: Icons.remove,

                onTap: onMinus,

              ),

              SizedBox(

                width: 44,

                child: Center(

                  child: AnimatedSwitcher(

                    duration: const Duration(

                      milliseconds: 180,

                    ),

                    child: Text(

                      "$quantity",

                      key: ValueKey(quantity),

                      style: const TextStyle(

                        fontSize: 22,

                        fontWeight: FontWeight.bold,

                      ),

                    ),

                  ),

                ),

              ),

              _stepperIcon(

                icon: Icons.add,

                onTap: onPlus,

              ),

            ],

          ),

        ),

        const SizedBox(width: 16),

        //--------------------------------------
        // Add Button
        //--------------------------------------

        Expanded(

          child: SizedBox(

            height: 58,

            child: ElevatedButton(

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

              onPressed: onAdd,

              child: Row(

                mainAxisAlignment: MainAxisAlignment.center,

                children: [

                  Container(

                    width: 34,
                    height: 34,

                    decoration: BoxDecoration(

                      color: Colors.white.withOpacity(.18),

                      borderRadius: BorderRadius.circular(10),

                    ),

                    child: const Icon(

                      Icons.shopping_cart_rounded,

                      color: Colors.white,
                      size: 20,

                    ),

                  ),

                  const SizedBox(width: 14),

                  const Text(

                    "Add to Cart",

                    style: TextStyle(

                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.bold,

                    ),

                  ),

                ],

              ),

            ),

          ),

        ),

      ],

    );

  }

  Widget _stepperIcon({

    required IconData icon,

    required VoidCallback onTap,

  }) {

    return Material(

      color: Colors.transparent,

      child: InkWell(

        borderRadius:

        BorderRadius.circular(14),

        onTap: onTap,

        child: Container(

          width: 44,

          height: 50,

          alignment: Alignment.center,

          child: Icon(

            icon,

            color: const Color(0xff5B5CEB),

            size: 22,

          ),

        ),

      ),

    );

  }


  Widget _buildPortionSelector({

    required Map<String, dynamic> item,

    required bool hasHalfPlate,

    required String selectedPortion,

    required ValueChanged<String> onChanged,

  }) {

    final String fullPrice =
    getSelectedPrice(item).toString();

    final String halfPrice =
    item["dineinPriceH"].toString();

    // No half-plate price was set for this item (e.g. beverages), so
    // there's no real portion choice to make - just show the amount.
    if (!hasHalfPlate) {
      return Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            "Amount",
            style: TextStyle(
              fontSize: 11,
              letterSpacing: 1.2,
              color: Theme.of(context).colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.w700,
            ),
          ),
          Text(
            "₹$fullPrice",
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      );
    }

    return Column(

      crossAxisAlignment: CrossAxisAlignment.start,

      children: [

        Text(

          "PORTION SIZE",

          style: TextStyle(

            fontSize: 11,

            letterSpacing: 1.2,

            color: Theme.of(context).colorScheme.onSurfaceVariant,

            fontWeight: FontWeight.w700,

          ),

        ),

        const SizedBox(height: 12),

        Container(

          decoration: BoxDecoration(

            color: Theme.of(context).colorScheme.primary.withOpacity(0.08),

            borderRadius:
            BorderRadius.circular(18),

          ),

          padding: const EdgeInsets.all(5),

          child: Row(

            children: [

              //------------------------------------------------
              // HALF
              //------------------------------------------------

              if (hasHalfPlate)

                Expanded(

                  child: _portionTile(

                    title: "Half Plate",

                    price: "₹$halfPrice",

                    selected:
                    selectedPortion == "HALF",

                    onTap: () {

                      onChanged("HALF");

                    },

                  ),

                ),

              if (hasHalfPlate)

                const SizedBox(width: 6),

              //------------------------------------------------
              // FULL
              //------------------------------------------------

              Expanded(

                child: _portionTile(

                  title: "Full Plate",

                  price: "₹$fullPrice",

                  selected:
                  selectedPortion == "FULL",

                  onTap: () {

                    onChanged("FULL");

                  },

                ),

              ),

            ],

          ),

        ),

      ],

    );

  }

  Widget _portionTile({

    required String title,

    required String price,

    required bool selected,

    required VoidCallback onTap,

  }) {

    return Material(

      color: Colors.transparent,

      child: InkWell(

        borderRadius:

        BorderRadius.circular(14),

        onTap: onTap,

        child: AnimatedContainer(

          duration: const Duration(

            milliseconds: 180,

          ),

          curve: Curves.easeOut,

          padding: const EdgeInsets.symmetric(

            vertical: 14,

          ),

          decoration: BoxDecoration(

            color: selected

                ? const Color(0xff5B5CEB)

                : Colors.transparent,

            borderRadius:

            BorderRadius.circular(14),

            boxShadow: selected

                ? [

              BoxShadow(

                color: const Color(
                  0xff5B5CEB,
                ).withOpacity(.25),

                blurRadius: 10,

                offset:
                const Offset(0,4),

              ),

            ]

                : null,

          ),

          child: Column(

            children: [

              Text(

                title,

                style: TextStyle(

                  fontWeight:

                  FontWeight.bold,

                  color: selected

                      ? Colors.white

                      : Theme.of(context).colorScheme.onSurface,

                ),

              ),

              const SizedBox(height: 4),

              Text(

                price,

                style: TextStyle(

                  fontSize: 13,

                  color: selected

                      ? Colors.white70

                      : Theme.of(context).colorScheme.onSurfaceVariant,

                ),

              ),

            ],

          ),

        ),

      ),

    );

  }

  Widget _buildBottomSheetImage(
      Map<String, dynamic> item,
      ) {

    final image =

        item["image"]?.toString() ?? "";

    return ClipRRect(

      borderRadius:

      BorderRadius.circular(18),

      child: AspectRatio(

        aspectRatio: 2.2,

        child: Stack(

          fit: StackFit.expand,

          children: [

            //------------------------------------------------

            if (image.isNotEmpty)

              Image.network(

                image,

                fit: BoxFit.cover,

                errorBuilder:

                    (_, __, ___) {

                  return _imagePlaceholder();

                },

              )

            else

              _imagePlaceholder(),

            //------------------------------------------------

            Container(

              decoration: const BoxDecoration(

                gradient: LinearGradient(

                  begin:
                  Alignment.bottomCenter,

                  end:
                  Alignment.topCenter,

                  colors: [

                    Color(0x99000000),

                    Colors.transparent,

                  ],

                ),

              ),

            ),

          ],

        ),

      ),

    );

  }

  Widget _imagePlaceholder() {

    return Container(

      color: Theme.of(context).colorScheme.surfaceContainerHighest,

      child: Center(

        child: Icon(

          Icons.restaurant,

          size: 60,

          color: Theme.of(context).colorScheme.onSurfaceVariant,

        ),

      ),

    );

  }

  Widget _buildBottomSheetHeader(
      Map<String, dynamic> item,
      ) {

    return Row(

      crossAxisAlignment: CrossAxisAlignment.start,

      children: [

        Expanded(

          child: Column(

            crossAxisAlignment:
            CrossAxisAlignment.start,

            children: [

              Row(

                crossAxisAlignment:
                CrossAxisAlignment.center,

                children: [

                  VegNonVegMark(
                    isNonVeg:
                    item["isNonVeg"].toString() == "1",
                    size: 16,
                  ),

                  const SizedBox(width: 8),

                  Expanded(
                    child: Text(

                      item["itemName"],

                      maxLines: 2,

                      overflow:
                      TextOverflow.ellipsis,

                      style: const TextStyle(

                        fontSize: 24,

                        fontWeight: FontWeight.bold,

                        height: 1.15,

                      ),

                    ),
                  ),

                ],

              ),

              const SizedBox(height: 6),

              Text(

                "Select portion and quantity",

                style: TextStyle(

                  fontSize: 14,

                  color: Theme.of(context).colorScheme.onSurfaceVariant,

                ),

              ),

            ],

          ),

        ),

        const SizedBox(width: 12),

        Material(

          color: Colors.transparent,

          child: InkWell(

            borderRadius:

            BorderRadius.circular(30),

            onTap: () {

              Navigator.pop(context);

            },

            child: Container(

              width: 38,

              height: 38,

              decoration: BoxDecoration(

                color: Theme.of(context).colorScheme.primary.withOpacity(0.08),

                shape: BoxShape.circle,

              ),

              child: const Icon(

                Icons.close,

                size: 20,

              ),

            ),

          ),

        ),

      ],

    );

  }



  Widget _buildHeader() {

    return Container(

      color: Theme.of(context).cardColor,

      padding: EdgeInsets.fromLTRB(

        horizontalPadding.left,

        18,

        horizontalPadding.right,

        14,

      ),

      child: Row(

        children: [

          Container(

            width: 48,

            height: 48,

            decoration: BoxDecoration(

              color: Theme.of(context).colorScheme.primary.withOpacity(0.08),

              borderRadius: BorderRadius.circular(14),

            ),

            child: Icon(

              Icons.restaurant_menu,

              color: Theme.of(context).colorScheme.primary,

            ),

          ),

          const SizedBox(width: 14),

          Expanded(

            child: Column(

              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [

                const Text(

                  "Menu",

                  style: TextStyle(

                    fontSize: 28,

                    fontWeight: FontWeight.w700,

                  ),

                ),

                const SizedBox(height: 3),

                Text(

                  "Table ${widget.session.tableNumber}",

                  style: TextStyle(

                    color: Theme.of(context).colorScheme.onSurfaceVariant,

                    fontSize: 14,

                  ),

                ),

              ],

            ),

          ),

          Container(

            width: 46,

            height: 46,

            decoration: BoxDecoration(

              color: Theme.of(context).colorScheme.primary.withOpacity(0.08),

              borderRadius: BorderRadius.circular(14),

            ),

            child: const Icon(

              Icons.search,

            ),

          ),

        ],

      ),

    );

  }

  Widget _buildSearchAndCategories() {

    return Container(

      color: Theme.of(context).cardColor,

      padding: EdgeInsets.fromLTRB(

        horizontalPadding.left,

        0,

        horizontalPadding.right,

        18,

      ),

      child: Column(

        children: [

          //----------------------------------------
          // SEARCH BAR
          //----------------------------------------

          TextField(

            controller: searchController,

            onChanged: (value) {

              setState(() {

                searchQuery =
                    value.trim().toLowerCase();

              });

            },

            decoration: InputDecoration(

              hintText: "Search your favourite dish",

              prefixIcon: const Icon(

                Icons.search,

              ),

              suffixIcon:

              searchQuery.isEmpty

                  ? null

                  : IconButton(

                icon: const Icon(

                  Icons.close,

                ),

                onPressed: () {

                  searchController.clear();

                  setState(() {

                    searchQuery = "";

                  });

                },

              ),

              filled: true,

              fillColor:

              Theme.of(context).colorScheme.primary.withOpacity(0.06),

              contentPadding:

              const EdgeInsets.symmetric(

                vertical: 0,

                horizontal: 18,

              ),

              border: OutlineInputBorder(

                borderRadius:

                BorderRadius.circular(18),

                borderSide: BorderSide.none,

              ),

              enabledBorder:

              OutlineInputBorder(

                borderRadius:

                BorderRadius.circular(18),

                borderSide: BorderSide.none,

              ),

              focusedBorder:

              OutlineInputBorder(

                borderRadius:

                BorderRadius.circular(18),

                borderSide: BorderSide(

                  color: Theme.of(context)

                      .colorScheme

                      .primary,

                ),

              ),

            ),

          ),

          const SizedBox(height: 18),

          //----------------------------------------
          // CATEGORY CHIPS
          //----------------------------------------

          SizedBox(

            height: 42,

            child: ListView.separated(

              scrollDirection: Axis.horizontal,

              physics:
              const BouncingScrollPhysics(),

              itemCount: categories.length,

              separatorBuilder: (_, __) {

                return const SizedBox(width: 10);

              },

              itemBuilder: (context, index) {

                final category =
                categories[index];

                final selected =
                    selectedCategory ==
                        category;

                return InkWell(

                  borderRadius:

                  BorderRadius.circular(30),

                  onTap: () {

                    setState(() {

                      selectedCategory =
                          category;

                    });

                  },

                  child: AnimatedContainer(

                    duration: const Duration(

                      milliseconds: 220,

                    ),

                    padding:
                    const EdgeInsets.symmetric(

                      horizontal: 18,

                      vertical: 10,

                    ),

                    decoration: BoxDecoration(

                      color: selected

                          ? Theme.of(context).colorScheme.primary

                          : Theme.of(context).cardColor,

                      borderRadius:

                      BorderRadius.circular(30),

                      border: Border.all(

                        color: selected

                            ? Theme.of(context).colorScheme.primary

                            : Theme.of(context).dividerColor,

                      ),

                    ),

                    child: Center(

                      child: Text(

                        category,

                        style: TextStyle(

                          fontWeight:

                          FontWeight.w600,

                          color: selected

                              ? Colors.white

                              : Theme.of(context).colorScheme.onSurface,

                        ),

                      ),

                    ),

                  ),

                );

              },

            ),

          ),

        ],

      ),

    );

  }

  Widget _buildMenuBody() {

    if (searchQuery.isNotEmpty) {

      return _buildSearchResults();

    }

    if (selectedCategory == "All") {

      return _buildGroupedMenu();

    }

    return _buildCategoryMenu();

  }

  Widget _buildGroupedMenu() {

    return CustomScrollView(

      physics: const BouncingScrollPhysics(),

      slivers: [

        ...groupedItems.entries.map((entry) {

          return SliverMainAxisGroup(

            slivers: [

              SliverToBoxAdapter(

                child: Padding(

                  padding: EdgeInsets.fromLTRB(

                    horizontalPadding.left,

                    22,

                    horizontalPadding.right,

                    12,

                  ),

                  child: Text(

                    entry.key,

                    style: const TextStyle(

                      fontSize: 22,

                      fontWeight: FontWeight.bold,

                    ),

                  ),

                ),

              ),

              SliverPadding(

                padding: EdgeInsets.symmetric(

                  horizontal: horizontalPadding.left,

                ),

                sliver: SliverGrid(

                  delegate: SliverChildBuilderDelegate(

                        (context, index) {

                      return _buildFoodCard(

                        entry.value[index],

                      );

                    },

                    childCount: entry.value.length,

                  ),

                  gridDelegate:

                  SliverGridDelegateWithFixedCrossAxisCount(

                    crossAxisCount: _menuColumns(),

                    crossAxisSpacing: 16,

                    mainAxisSpacing: 16,

                    childAspectRatio: _cardAspectRatio(),

                  ),

                ),

              ),

            ],

          );

        }).toList(),

        const SliverToBoxAdapter(

          child: SizedBox(height: 120),

        ),

      ],

    );

  }

  Widget _buildCategoryMenu() {

    final items =

        groupedItems[selectedCategory] ?? [];

    return GridView.builder(

      physics: const BouncingScrollPhysics(),

      padding: EdgeInsets.fromLTRB(

        horizontalPadding.left,

        18,

        horizontalPadding.right,

        120,

      ),

      itemCount: items.length,

      gridDelegate:

      SliverGridDelegateWithFixedCrossAxisCount(

        crossAxisCount: _menuColumns(),

        crossAxisSpacing: 16,

        mainAxisSpacing: 16,

        childAspectRatio: _cardAspectRatio(),

      ),

      itemBuilder: (_, index) {

        return _buildFoodCard(

          items[index],

        );

      },

    );

  }

  Widget _buildSearchResults() {

    return GridView.builder(

      physics: const BouncingScrollPhysics(),

      padding: EdgeInsets.fromLTRB(

        horizontalPadding.left,

        18,

        horizontalPadding.right,

        120,

      ),

      itemCount: searchedItems.length,

      gridDelegate:

      SliverGridDelegateWithFixedCrossAxisCount(

        crossAxisCount: _menuColumns(),

        crossAxisSpacing: 16,

        mainAxisSpacing: 16,

        childAspectRatio: _cardAspectRatio(),

      ),

      itemBuilder: (_, index) {

        return _buildFoodCard(

          searchedItems[index],

        );

      },

    );

  }

  EdgeInsets get horizontalPadding {

    if (isDesktop) {

      return const EdgeInsets.symmetric(

        horizontal: 26,

      );

    }

    if (isTablet) {

      return const EdgeInsets.symmetric(

        horizontal: 20,

      );

    }

    return const EdgeInsets.symmetric(

      horizontal: 16,

    );

  }

  Widget _buildFoodCard(
      Map<String, dynamic> item,
      ) {

    final bool available =
        item["isAvailable"].toString() == "1";

    final image =
        item["image"]?.toString() ?? "";

    final price =
    getSelectedPrice(item).toString();

    return Material(

      color: Theme.of(context).cardColor,

      elevation: 2,

      shadowColor: Colors.black12,

      borderRadius: BorderRadius.circular(22),

      child: InkWell(

        borderRadius: BorderRadius.circular(22),

        onTap: available

            ? () {

          handleAddItem(item);

        }

            : null,

        child: Column(

          crossAxisAlignment:
          CrossAxisAlignment.start,

          children: [

            //--------------------------------------------------
            // IMAGE
            //--------------------------------------------------

            Expanded(

              flex: 10,

              child: Stack(

                children: [

                  Positioned.fill(

                    child: ClipRRect(

                      borderRadius:

                      const BorderRadius.vertical(

                        top: Radius.circular(22),

                      ),

                      child: image.isEmpty

                          ? Container(

                        color: Theme.of(context).colorScheme.surfaceContainerHighest,

                        child: const Center(

                          child: Icon(

                            Icons.restaurant,

                            size: 70,

                          ),

                        ),

                      )

                          : Image.network(

                        image,

                        fit: BoxFit.cover,

                      ),

                    ),

                  ),

                  //----------------------------------------------

                  if (!available)

                    Positioned.fill(

                      child: Container(

                        decoration: BoxDecoration(

                          color: Colors.black45,

                          borderRadius:

                          const BorderRadius.vertical(

                            top: Radius.circular(22),

                          ),

                        ),

                      ),

                    ),

                  //----------------------------------------------

                  Positioned(

                    top: 12,

                    right: 12,

                    child: Container(

                      padding:

                      const EdgeInsets.symmetric(

                        horizontal: 10,

                        vertical: 5,

                      ),

                      decoration: BoxDecoration(

                        color: available

                            ? Colors.green

                            : Colors.red,

                        borderRadius:

                        BorderRadius.circular(30),

                      ),

                      child: Text(

                        available

                            ? "AVAILABLE"

                            : "SOLD OUT",

                        style: const TextStyle(

                          color: Colors.white,

                          fontSize: 10,

                          fontWeight:

                          FontWeight.bold,

                        ),

                      ),

                    ),

                  ),

                ],

              ),

            ),

            //--------------------------------------------------
            // DETAILS
            //--------------------------------------------------

            Expanded(

              flex: 8,

              child: Padding(

                padding: const EdgeInsets.all(16),

                child: Column(

                  crossAxisAlignment:

                  CrossAxisAlignment.start,

                  children: [

                    //--------------------------------------------

                    Row(

                      crossAxisAlignment:
                      CrossAxisAlignment.center,

                      children: [

                        VegNonVegMark(
                          isNonVeg:
                          item["isNonVeg"].toString() == "1",
                        ),

                        const SizedBox(width: 6),

                        Expanded(
                          child: Text(

                            item["itemName"],

                            maxLines: 1,

                            overflow:

                            TextOverflow.ellipsis,

                            style: const TextStyle(

                              fontSize: 18,

                              fontWeight:

                              FontWeight.bold,

                            ),

                          ),
                        ),

                      ],

                    ),

                    const SizedBox(height: 6),

                    //--------------------------------------------

                    Text(

                      item["category"],

                      style: TextStyle(

                        color: Theme.of(context).colorScheme.onSurfaceVariant,

                      ),

                    ),

                    const Spacer(),

                    //--------------------------------------------

                    Row(

                      children: [

                        Text(

                          "₹$price",

                          style: const TextStyle(

                            fontSize: 22,

                            fontWeight:

                            FontWeight.bold,

                          ),

                        ),

                        const Spacer(),

                        _buildAddButton(item),

                      ],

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

  Widget _buildAddButton(
      Map<String, dynamic> item,
      ) {

    final bool available =
        item["isAvailable"].toString() == "1";

    return SizedBox(

      height: 42,

      child: ElevatedButton.icon(

        style: ElevatedButton.styleFrom(

          elevation: 0,

          padding: const EdgeInsets.symmetric(

            horizontal: 18,

          ),

          backgroundColor: available

              ? Theme.of(context)

              .colorScheme

              .primary

              : Theme.of(context).disabledColor,

          foregroundColor: Colors.white,

          shape: RoundedRectangleBorder(

            borderRadius:

            BorderRadius.circular(14),

          ),

        ),

        onPressed: available

            ? () {

          handleAddItem(item);

        }

            : null,

        icon: const Icon(

          Icons.add,

          size: 18,

        ),

        label: const Text(

          "Add",

        ),

      ),

    );

  }

  Widget _buildCartBar() {

    if (cart.isEmpty) {
      return const SizedBox.shrink();
    }

    return SafeArea(

      top: false,

      child: Container(

        height: 76,

        margin: const EdgeInsets.fromLTRB(
          16,
          8,
          16,
          12,
        ),

        decoration: BoxDecoration(

          color: const Color(0xff5B5CEB),

          borderRadius: BorderRadius.circular(18),

          boxShadow: [

            BoxShadow(

              color: Colors.black.withOpacity(.15),

              blurRadius: 15,

              offset: const Offset(0, 6),

            ),

          ],

        ),

        child: Material(

          color: Colors.transparent,

          child: InkWell(

            borderRadius: BorderRadius.circular(18),

            onTap: () async {

              final int? orderId = await Navigator.push<int>(
                context,
                
                MaterialPageRoute(

                  builder: (_) =>
                    FinalOrderScreen(

                    tableNumber:
                    widget.session.tableNumber!,

                    tableId:
                    widget.session.tableId!,

                    cartItems: cart,

                    totalAmount: total,

                    instruction:
                    instructionController.text.trim(),

                    orderType: "Dine-In",

                    isCounterOrder: false,

                    customerName:
                    widget.session.customerName,

                    // customerPhone:
                    // widget.session.phoneNumber,

                    runningOrderId: runningOrderId,

                    originalOrderQuantities: originalOrderQuantities,

                    isCustomerOrder: true,

                    restaurantId: widget.session.restaurantId,

                  ),

                ),
              );

              if (orderId != null) {

                runningOrderId = orderId;

                await loadRunningOrder();

                if (mounted) {
                  setState(() {});
                }

              }
            },

            child: Padding(

              padding: const EdgeInsets.symmetric(

                horizontal: 18,

              ),

              child: Row(

                children: [

                  CircleAvatar(

                    radius: 22,

                    backgroundColor: Colors.white24,

                    child: const Icon(

                      Icons.shopping_cart,

                      color: Colors.white,

                    ),

                  ),

                  const SizedBox(width: 14),

                  Expanded(

                    child: Column(

                      mainAxisAlignment:
                      MainAxisAlignment.center,

                      crossAxisAlignment:
                      CrossAxisAlignment.start,

                      children: [

                        Text(

                          "${cart.length} Items",

                          style: const TextStyle(

                            color: Colors.white70,

                            fontSize: 12,

                          ),

                        ),

                        const SizedBox(height: 2),

                        Text(

                          "₹${total.toStringAsFixed(2)}",

                          style: const TextStyle(

                            color: Colors.white,

                            fontSize: 18,

                            fontWeight: FontWeight.bold,

                          ),

                        ),

                      ],

                    ),

                  ),

                  const Row(

                    children: [

                      Text(

                        "View",

                        style: TextStyle(

                          color: Colors.white,

                          fontWeight: FontWeight.w600,

                        ),

                      ),

                      SizedBox(width: 6),

                      Icon(

                        Icons.arrow_forward_ios,

                        color: Colors.white,

                        size: 16,

                      ),

                    ],

                  ),

                ],

              ),

            ),

          ),

        ),

      ),

    );

  }

}
