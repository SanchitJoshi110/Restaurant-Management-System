import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:restaurant_management/common_app_bar.dart';

import '../../core/session/user_session.dart';
import '../../services/menu_service.dart';
import '../../services/order_fetch_service.dart';
import '../../widgets/veg_nonveg_mark.dart';
import 'final_order_screen.dart';

// One flattened entry for the "All categories" list - either a category
// header or a menu item - so that view can be built lazily with
// ListView.builder instead of eagerly mapping every category/item into
// widgets up front. Built once in loadMenu(), not on every rebuild.
class _GroupedMenuEntry {
  final String? categoryHeader;
  final Map<String, dynamic>? item;

  const _GroupedMenuEntry.header(this.categoryHeader) : item = null;

  const _GroupedMenuEntry.item(this.item) : categoryHeader = null;
}

// The category-chip row, extracted so it doesn't rebuild along with the
// rest of the screen on every unrelated setState() (search typing, cart
// quantity changes, instruction panel). The parent builds this widget once
// per category-list change (see MenuScreen's _buildCategoryChipRowWidget())
// and reuses that same instance across other rebuilds, so Flutter skips
// rebuilding it entirely for those; it still updates its own highlighted
// chip independently via [selectedCategoryListenable] when the category
// changes.
class _CategoryChipRow extends StatelessWidget {
  final List<String> categories;
  final ScrollController scrollController;
  final ValueListenable<String> selectedCategoryListenable;
  final ValueChanged<String> onCategorySelected;

  const _CategoryChipRow({
    required this.categories,
    required this.scrollController,
    required this.selectedCategoryListenable,
    required this.onCategorySelected,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      height: 36,

      child: Scrollbar(
        controller: scrollController,
        thumbVisibility: true,
        trackVisibility: true,

        // Horizontal ListViews only respond to click-drag by default -
        // there's no visible affordance on desktop and the mouse wheel
        // (vertical scroll) does nothing, unlike on a phone where swiping
        // just works. Translating vertical wheel scroll into horizontal
        // movement here, plus the Scrollbar above, makes it usable with a
        // mouse too.
        child: Listener(
          onPointerSignal: (event) {
            if (event is PointerScrollEvent) {
              scrollController.jumpTo(
                (scrollController.offset + event.scrollDelta.dy).clamp(
                  0.0,
                  scrollController.position.maxScrollExtent,
                ),
              );
            }
          },

          child: ValueListenableBuilder<String>(
            valueListenable: selectedCategoryListenable,
            builder: (context, selectedCategory, _) {
              return ListView.separated(
                controller: scrollController,
                scrollDirection: Axis.horizontal,
                physics: const BouncingScrollPhysics(),
                itemCount: categories.length,
                separatorBuilder: (_, __) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final category = categories[index];
                  final selected = category == selectedCategory;

                  return ChoiceChip(
                    label: Text(category),
                    selected: selected,
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w600,
                      color:
                          selected ? Colors.white : theme.colorScheme.primary,
                    ),
                    selectedColor: theme.colorScheme.primary,
                    backgroundColor:
                        theme.colorScheme.primary.withOpacity(.08),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(22),
                    ),
                    onSelected: (_) {
                      onCategorySelected(category);
                    },
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

class MenuScreen extends StatefulWidget {
  final int tableNumber, tableId;
  final String orderType;
  final int? orderId;
  final bool isCounterOrder;
  final String? customerName;
  final String? customerPhone;
  final bool isPendingApproval;

  const MenuScreen({
    super.key,
    required this.tableNumber,
    required this.tableId,
    required this.orderType,
    this.orderId,
    this.isCounterOrder = false,
    this.customerName,
    this.customerPhone,
    this.isPendingApproval = false,
  });

  @override
  State<MenuScreen> createState() => _MenuScreenState();
}

class _MenuScreenState extends State<MenuScreen> {

  final MenuService _menuService = MenuService();
  List<Map<String, dynamic>> menuItems = [];
  bool isMenuLoading = true;
  final ScrollController categoryScrollController = ScrollController();

  final Map<String, Map<String, dynamic>> cart = {};

  Map<String, int> originalOrderQuantities = {};

  final OrderFetchService _orderFetchService = OrderFetchService();

  bool isLoadingOrder = true;
  int? runningOrderId;

  Map<String, List<Map<String, dynamic>>> groupedItems = {};

  // Flattened mirror of groupedItems (header, then that category's items,
  // repeated) - rebuilt in loadMenu() alongside groupedItems, so
  // _buildGroupedMenu() can render it lazily with ListView.builder.
  List<_GroupedMenuEntry> flatGroupedMenu = [];

  List<String> categories = [];
  String selectedCategory = "";

  // Lets _CategoryChipRow update its own highlighted chip independently of
  // the parent's rebuild cycle (see _buildCategoryChipRowWidget()).
  final ValueNotifier<String> _selectedCategoryNotifier =
      ValueNotifier<String>("");

  // Built once per category-list change (inside _applyMenuData()) and
  // reused as-is on every other rebuild, so search typing/cart
  // changes/etc. don't rebuild the category chip row.
  Widget? _categoryChipRow;

  final Map<String, GlobalKey> categoryKeys = {};

  final TextEditingController searchController = TextEditingController();
  final TextEditingController instructionController = TextEditingController();
  String searchQuery = "";
  Timer? _searchDebounce;

  bool instructionExpanded = false;

  @override
  void initState() {
    super.initState();
    loadMenu();

    debugPrint("MenuScreen OrderId = ${widget.orderId}");
    runningOrderId = widget.orderId;

    if (widget.orderId != null) {
      loadRunningOrder();
    } else {
      setState(() {
        isLoadingOrder = false;
      });
    }
  }

  @override
  void dispose() {
    _selectedCategoryNotifier.dispose();
    _searchDebounce?.cancel();
    super.dispose();
  }

  dynamic getSelectedPrice(Map<String, dynamic> item,) {
    return widget.orderType == "Takeaway"

        ? (
        item["takeawayPrice"]
            ?? item["dineinPrice"]
    )

        : (
        item["dineinPrice"]
            ?? item["takeawayPrice"]
    );
  }

  double getSelectedPriceAsDouble(Map<String, dynamic> item,) {
    return double.tryParse(
      getSelectedPrice(item).toString(),
    ) ?? 0.0;
  }

  Future<void> loadMenu() async {
    final restaurantId = UserSession.restaurantId!;

    final cached = _menuService.getCachedMenu(restaurantId);

    if (cached != null) {
      // Show the cached menu instantly, no spinner - the network request
      // below still always runs and will quietly replace this the moment
      // it lands, so nothing stale lingers past that round trip.
      _applyMenuData(cached);
    }

    final data = await _menuService.getMenu(
        restaurantId: restaurantId);

    if (!mounted) return;

    _applyMenuData(data);
  }

  void _applyMenuData(List<Map<String, dynamic>> data) {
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

    final flatMenu = <_GroupedMenuEntry>[];

    for (final entry in tempMap.entries) {
      flatMenu.add(_GroupedMenuEntry.header(entry.key));

      for (final item in entry.value) {
        flatMenu.add(_GroupedMenuEntry.item(item));
      }
    }

    setState(() {
      menuItems = data;
      groupedItems = tempMap;
      flatGroupedMenu = flatMenu;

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

      _selectedCategoryNotifier.value = selectedCategory;
      _categoryChipRow = _buildCategoryChipRowWidget();
    });
  }

  Widget _buildCategoryChipRowWidget() {
    return _CategoryChipRow(
      categories: categories,
      scrollController: categoryScrollController,
      selectedCategoryListenable: _selectedCategoryNotifier,
      onCategorySelected: (category) {
        setState(() {
          selectedCategory = category;
        });

        _selectedCategoryNotifier.value = category;
      },
    );
  }

  List<Map<String, dynamic>> get filteredItems {
    return menuItems
        .where((item) =>
    item["category"]?.toString() == selectedCategory)
        .toList();
  }

  Future<void> loadRunningOrder() async {
    cart.clear(); // 🔥 Important

    if (widget.orderId == null) {
      setState(() {
        isLoadingOrder = false;
      });

      return;
    }

    final response =
    await _orderFetchService.getRunningOrder(widget.orderId);

    if (response["status"] == true) {
      runningOrderId = response["orderId"];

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

          "itemId": item["itemId"],

          "name": name,

          "portionType": portionType,

          "price": price,

          "quantity": qty,

          // "isNew": item["isNew"] == 1,

          "changeType": item["changeType"] ?? 0,
        };

        originalOrderQuantities[cartKey] = qty;
      }
    }

    setState(() {
      isLoadingOrder = false;
    });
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
              widget.orderType == "Takeaway"

                  ? (
                  item["takeawayPriceH"]
                      ?? item["dineinPriceH"]
              )

                  : (
                  item["dineinPriceH"]
                      ?? item["takeawayPriceH"]
              )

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

              currentPrice = double.tryParse(

                (

                    widget.orderType == "Takeaway"

                        ? item["takeawayPriceH"]

                        : item["dineinPriceH"]

                ).toString(),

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

                                portionType:

                                selectedPortion,

                                quantity:

                                quantity,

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

        "${item["itemId"]}_"
        "${item["portionType"] ?? "FULL"}";

    if (
    !cart.containsKey(cartKey)
    ) {
      return;
    }

    int currentQty =

        int.tryParse(

          cart[cartKey]!["quantity"]
              .toString(),

        ) ?? 0;

    if (

    runningOrderId != null &&

        originalOrderQuantities
            .containsKey(cartKey) &&

        currentQty <=
            originalOrderQuantities[
            cartKey]!

    ) {
      showDialog(

        context: context,

        builder: (context) {
          return AlertDialog(

            title: const Text(
              "Modify Existing Order?",
            ),

            content: const Text(

              "This item was already placed. Do you want to decrease its quantity?",
            ),

            actions: [

              TextButton(

                onPressed: () {
                  Navigator.pop(
                    context,
                  );
                },

                child: const Text(
                  "Cancel",
                ),
              ),

              TextButton(

                onPressed: () {
                  Navigator.pop(
                    context,
                  );

                  _actuallyRemove(
                    cartKey,
                  );
                },

                child: const Text(
                  "OK",
                ),
              ),
            ],
          );
        },
      );
    } else {
      _actuallyRemove(
        cartKey,
      );
    }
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

      appBar: CommonAppBar(

        title:
        "Table ${widget.tableNumber} - ${widget.orderType}",

        actions: [
          IconButton(
            tooltip: "Refresh Menu",
            icon: const Icon(Icons.refresh),
            onPressed: isMenuLoading ? null : loadMenu,
          ),
        ],

      ),

      body: (isLoadingOrder || isMenuLoading)

          ? const Center(

        child:
        CircularProgressIndicator(),

      )

          : SafeArea(

        child: Column(

          children: [

            //--------------------------------------------------
            // SEARCH + CATEGORY
            //--------------------------------------------------

            _buildSearchSection(),

            //--------------------------------------------------
            // MENU
            //--------------------------------------------------

            Expanded(

              child: _buildMenuBody(),

            ),

          ],

        ),

      ),

      //------------------------------------------------------
      // FLOATING CART
      //------------------------------------------------------

      bottomNavigationBar:

      _buildBottomCart(),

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

  Widget _buildPortionSelector({

    required Map<String, dynamic> item,

    required bool hasHalfPlate,

    required String selectedPortion,

    required ValueChanged<String> onChanged,

  }) {

    final bool isTakeaway =
        widget.orderType == "Takeaway";

    final String fullPrice =
    getSelectedPrice(item).toString();

    final String halfPrice =
    isTakeaway
        ? item["takeawayPriceH"].toString()
        : item["dineinPriceH"].toString();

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

  Widget _buildMenuBody() {

    if (searchQuery.isNotEmpty) {

      return _buildSearchList();

    }

    if (selectedCategory == "All") {

      return _buildGroupedMenu();

    }

    return _buildCategoryMenu();

  }

  Widget _buildSearchSection() {

    final theme = Theme.of(context);

    final width = MediaQuery.of(context).size.width;

    final bool isDesktop = width >= 1200;

    return Container(

      padding: EdgeInsets.fromLTRB(

        isDesktop ? 24 : 16,

        16,

        isDesktop ? 24 : 16,

        12,

      ),

      decoration: BoxDecoration(

        color: theme.scaffoldBackgroundColor,

        boxShadow: [

          BoxShadow(

            color: Colors.black.withOpacity(.04),

            blurRadius: 8,

            offset: const Offset(0, 3),

          ),

        ],

      ),

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          //-----------------------------------------
          // SEARCH
          //-----------------------------------------

          SizedBox(

            height: 46,

            child: TextField(

              controller: searchController,

              onChanged: (value) {

                setState(() {}); // refreshes the clear (x) icon as the user types

                _searchDebounce?.cancel();

                _searchDebounce = Timer(
                  const Duration(milliseconds: 300),
                  () {

                    if (!mounted) return;

                    setState(() {

                      searchQuery =
                          value.toLowerCase();

                    });

                  },
                );

              },

              decoration: InputDecoration(

                hintText: "Search menu items",

                prefixIcon: const Icon(

                  Icons.search,

                ),

                suffixIcon:

                searchController.text.isEmpty

                    ? null

                    : IconButton(

                  icon: const Icon(

                    Icons.close,

                  ),

                  onPressed: () {

                    _searchDebounce?.cancel();

                    searchController.clear();

                    setState(() {

                      searchQuery = "";

                    });

                  },

                ),

                filled: true,

                fillColor: Theme.of(context).colorScheme.primary.withOpacity(0.06),

                contentPadding:

                const EdgeInsets.symmetric(

                  horizontal: 16,

                ),

                border: OutlineInputBorder(

                  borderRadius:

                  BorderRadius.circular(14),

                  borderSide: BorderSide.none,

                ),

              ),

            ),

          ),

          const SizedBox(height: 14),

          //-----------------------------------------
          // CATEGORY CHIPS
          //-----------------------------------------
          // Built once per category-list change and reused as-is on other
          // rebuilds (search typing, cart changes, etc.) - see
          // _buildCategoryChipRowWidget().

          _categoryChipRow ?? const SizedBox(height: 36),

        ],

      ),

    );

  }

  Widget _buildMenuItem(
      Map<String, dynamic> item,
      ) {

    final theme = Theme.of(context);

    final width =
        MediaQuery.of(context).size.width;

    final bool isDesktop = width >= 1100;

    final bool isAvailable =
        item["isAvailable"].toString() == "1";

    final double price =
    getSelectedPriceAsDouble(item);

    return Container(

      margin: EdgeInsets.symmetric(

        horizontal: isDesktop ? 24 : 16,

        vertical: 6,

      ),

      decoration: BoxDecoration(

        color: theme.cardColor,

        borderRadius: BorderRadius.circular(16),

        border: Border.all(

          color: theme.dividerColor,

        ),

        boxShadow: [

          BoxShadow(

            color: Colors.black.withOpacity(.03),

            blurRadius: 6,

            offset: const Offset(0, 2),

          ),

        ],

      ),

      child: Padding(

        padding: const EdgeInsets.all(10),

        child: Row(

          crossAxisAlignment:
          CrossAxisAlignment.start,

          children: [

            //----------------------------------------
            // IMAGE
            //----------------------------------------

            ClipRRect(

              borderRadius:
              BorderRadius.circular(10),

              child: Container(

                width: 62,

                height: 62,

                color: theme.colorScheme.surfaceContainerHighest,

                child: item["image"] != null

                    ? Image.network(

                  item["image"],

                  fit: BoxFit.cover,

                  cacheWidth: 124,

                  cacheHeight: 124,

                )

                    : const Icon(

                  Icons.fastfood,

                ),

              ),

            ),

            const SizedBox(width: 12),

            //----------------------------------------
            // DETAILS
            //----------------------------------------

            Expanded(

              child: Column(

                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [

                  //--------------------------------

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

                          style: theme
                              .textTheme
                              .titleSmall
                              ?.copyWith(

                            fontWeight:
                            FontWeight.bold,

                          ),

                        ),
                      ),

                    ],

                  ),

                  const SizedBox(height: 4),

                  Text(

                    "₹${price.toStringAsFixed(2)}",

                    style: TextStyle(

                      color:
                      theme.colorScheme.primary,

                      fontWeight:
                      FontWeight.w700,

                    ),

                  ),

                  const SizedBox(height: 8),

                  Wrap(

                    spacing: 6,

                    children: [

                      if (item["halfPrice"] != null)

                        _buildPriceChip("HALF"),

                      if (item["fullPrice"] != null)

                        _buildPriceChip("FULL"),

                      if (!isAvailable)

                        Container(

                          padding:
                          const EdgeInsets.symmetric(

                            horizontal: 8,

                            vertical: 2,

                          ),

                          decoration: BoxDecoration(

                            color: Colors.red.shade50,

                            borderRadius:
                            BorderRadius.circular(20),

                          ),

                          child: const Text(

                            "UNAVAILABLE",

                            style: TextStyle(

                              color: Colors.red,

                              fontWeight:
                              FontWeight.bold,

                              fontSize: 10,

                            ),

                          ),

                        ),

                    ],

                  ),

                ],

              ),

            ),

            //----------------------------------------
            // BUTTON
            //----------------------------------------

            const SizedBox(width: 10),

            SizedBox(

              width: 42,

              height: 42,

              child: ElevatedButton(

                style:
                ElevatedButton.styleFrom(

                  padding: EdgeInsets.zero,

                  elevation: 0,

                  shape:
                  RoundedRectangleBorder(

                    borderRadius:
                    BorderRadius.circular(12),

                  ),

                ),

                onPressed:

                isAvailable

                    ? () {

                  handleAddItem(item);

                }

                    : null,

                child: const Icon(

                  Icons.add,

                  size: 20,

                ),

              ),

            ),

          ],

        ),

      ),

    );

  }

  Widget _buildPriceChip(
      String text,
      ) {

    return Container(

      padding: const EdgeInsets.symmetric(

        horizontal: 7,

        vertical: 2,

      ),

      decoration: BoxDecoration(

        color: Theme.of(context).colorScheme.primary.withOpacity(0.08),

        borderRadius: BorderRadius.circular(20),

      ),

      child: Text(

        text,

        style: const TextStyle(

          fontSize: 9,

          fontWeight: FontWeight.bold,

        ),

      ),

    );

  }

  Widget _buildSearchList() {

    return ListView.builder(

      physics: const BouncingScrollPhysics(),

      padding: const EdgeInsets.only(

        top: 8,

        bottom: 90,

      ),

      itemCount: searchedItems.length,

      itemBuilder: (context, index) {

        return _buildMenuItem(

          searchedItems[index],

        );

      },

    );

  }

  Widget _buildGroupedMenu() {

    return ListView.builder(

      physics: const BouncingScrollPhysics(),

      padding: const EdgeInsets.only(

        top: 8,

        bottom: 90,

      ),

      itemCount: flatGroupedMenu.length,

      itemBuilder: (context, index) {

        final entry = flatGroupedMenu[index];

        if (entry.categoryHeader != null) {

          return _buildCategoryHeader(
            entry.categoryHeader!,
          );

        }

        return _buildMenuItem(
          entry.item!,
        );

      },

    );

  }

  Widget _buildCategoryMenu() {

    final items =
        groupedItems[selectedCategory] ?? [];

    return ListView.builder(

      physics: const BouncingScrollPhysics(),

      padding: const EdgeInsets.only(

        top: 8,

        bottom: 90,

      ),

      itemCount: items.length,

      itemBuilder: (_, index) {

        return _buildMenuItem(

          items[index],

        );

      },

    );

  }

  Widget _buildCategoryHeader(

      String title,

      ) {

    return Padding(

      padding: const EdgeInsets.fromLTRB(

        20,

        18,

        20,

        10,

      ),

      child: Row(

        children: [

          Container(

            width: 4,

            height: 20,

            decoration: BoxDecoration(

              color:
              Theme.of(context)
                  .colorScheme
                  .primary,

              borderRadius:
              BorderRadius.circular(20),

            ),

          ),

          const SizedBox(width: 10),

          Text(

            title,

            style: Theme.of(context)

                .textTheme

                .titleMedium

                ?.copyWith(

              fontWeight:
              FontWeight.bold,

            ),

          ),

        ],

      ),

    );

  }

  Widget _buildBottomCart() {

    final theme = Theme.of(context);

    final width =
        MediaQuery.of(context).size.width;

    final bool isDesktop = width >= 1000;

    return SafeArea(

      top: false,

      child: Container(

        padding: EdgeInsets.fromLTRB(

          isDesktop ? 24 : 16,

          12,

          isDesktop ? 24 : 16,

          16,

        ),

        decoration: BoxDecoration(

          color: theme.cardColor,

          borderRadius: const BorderRadius.only(

            topLeft: Radius.circular(24),

            topRight: Radius.circular(24),

          ),

          boxShadow: [

            BoxShadow(

              color: Colors.black.withOpacity(.08),

              blurRadius: 18,

              offset: const Offset(0, -5),

            ),

          ],

        ),

        child: Column(

          mainAxisSize: MainAxisSize.min,

          children: [

            //------------------------------------------
            // TOTAL + CART
            //------------------------------------------

            Row(

              children: [

                Expanded(

                  child: Column(

                    crossAxisAlignment:
                    CrossAxisAlignment.start,

                    children: [

                      Text(

                        "Grand Total",

                        style: TextStyle(

                          color: Theme.of(context).colorScheme.onSurfaceVariant,

                          fontSize: 12,

                        ),

                      ),

                      const SizedBox(height: 4),

                      Text(

                        "₹${total.toStringAsFixed(2)}",

                        style: theme
                            .textTheme
                            .headlineSmall
                            ?.copyWith(

                          fontWeight:
                          FontWeight.bold,

                        ),

                      ),

                    ],

                  ),

                ),

                SizedBox(

                  height: 52,

                  child: ElevatedButton(

                    style:
                    ElevatedButton.styleFrom(

                      elevation: 0,

                      padding:
                      const EdgeInsets.symmetric(

                        horizontal: 18,

                      ),

                      shape:
                      RoundedRectangleBorder(

                        borderRadius:
                        BorderRadius.circular(14),

                      ),

                    ),

                    onPressed:

                    cart.isEmpty

                        ? null

                        : () async {

                      final result =
                      await Navigator.push(

                        context,

                        MaterialPageRoute(

                          builder: (_) =>
                              FinalOrderScreen(

                                tableNumber:
                                widget.tableNumber,

                                cartItems: cart,

                                totalAmount: total,

                                tableId: widget.tableId,

                                runningOrderId:
                                runningOrderId,

                                originalOrderQuantities:
                                originalOrderQuantities,

                                instruction:
                                instructionController
                                    .text
                                    .trim(),

                                orderType:
                                widget.orderType,

                                restaurantId:
                                UserSession.restaurantId!,

                                isCounterOrder:
                                widget.isCounterOrder,

                                customerName:
                                widget.customerName,

                                isCustomerOrder: false,

                                isPendingApproval: widget.isPendingApproval,

                              ),

                        ),

                      );

                      if (result == true) {

                        await loadRunningOrder();

                        if (mounted) {
                          setState(() {});
                        }

                      }

                      if (result != null) {

                        setState(() {

                          runningOrderId =
                              result;

                        });

                      }

                    },

                    child: Row(

                      mainAxisSize:
                      MainAxisSize.min,

                      children: [

                        const Icon(

                          Icons.shopping_cart,

                        ),

                        const SizedBox(width: 8),

                        const Text(

                          "View Cart",

                        ),

                        if (cart.isNotEmpty) ...[

                          const SizedBox(width: 10),

                          Container(

                            padding:
                            const EdgeInsets.all(7),

                            decoration:
                            const BoxDecoration(

                              color: Colors.white,

                              shape:
                              BoxShape.circle,

                            ),

                            child: Text(

                              "${cart.length}",

                              style: TextStyle(

                                color:
                                theme.colorScheme.primary,

                                fontWeight:
                                FontWeight.bold,

                                fontSize: 12,

                              ),

                            ),

                          ),

                        ],

                      ],

                    ),

                  ),

                ),

              ],

            ),

            const SizedBox(height: 12),

            //------------------------------------------
            // SPECIAL INSTRUCTION
            //------------------------------------------

            _buildInstructionTile(),

          ],

        ),

      ),

    );

  }

  Widget _buildInstructionTile() {

    return AnimatedContainer(

      duration:
      const Duration(milliseconds: 250),

      decoration: BoxDecoration(

        color: Theme.of(context).colorScheme.primary.withOpacity(0.06),

        borderRadius:
        BorderRadius.circular(14),

      ),

      child: Column(

        children: [

          ListTile(

            dense: true,

            leading: const Icon(

              Icons.edit_note,

            ),

            title: const Text(

              "Special Instruction",

            ),

            trailing: AnimatedRotation(

              turns:
              instructionExpanded ? .5 : 0,

              duration:
              const Duration(milliseconds: 250),

              child: const Icon(

                Icons.expand_more,

              ),

            ),

            onTap: () {

              setState(() {

                instructionExpanded =
                !instructionExpanded;

              });

            },

          ),

          if (instructionExpanded)

            Padding(

              padding:
              const EdgeInsets.fromLTRB(

                16,

                0,

                16,

                16,

              ),

              child: TextField(

                controller:
                instructionController,

                maxLines: 3,

                decoration: const InputDecoration(

                  hintText:
                  "Example: Less spicy, No onion...",

                ),

              ),

            ),

        ],

      ),

    );

  }
}
