import 'dart:async';

import 'package:flutter/material.dart';
import 'package:restaurant_management/common_app_bar.dart';
import 'package:restaurant_management/core/session/user_session.dart';
import '../../services/category_service.dart';
import '../../services/menu_service.dart';
import '../../widgets/veg_nonveg_mark.dart';
import 'menu_item_form_screen.dart';

class ViewMenuScreen extends StatefulWidget {
  const ViewMenuScreen({super.key});

  @override
  State<ViewMenuScreen> createState() => _ViewMenuScreenState();
}

class _ViewMenuScreenState extends State<ViewMenuScreen> {
  final MenuService _menuService = MenuService();
  final CategoryService _categoryService = CategoryService();
  List items = [];
  bool isLoading = true;
  bool isLoadingMore = false;
  int currentPage = 1;
  static const int pageSize = 50;
  int totalItems = 0;
  bool get hasMoreItems => items.length < totalItems;

  final searchController = TextEditingController();
  String searchQuery = "";
  Timer? _searchDebounce;

  List categories = [];
  int? selectedCategoryId;

  @override
  void initState() {
    super.initState();
    loadMenu();
    fetchCategories();
  }

  Future<void> fetchCategories() async {
    final response = await _categoryService.getCategories();

    if (!mounted) return;

    if (response["status"] == true) {
      setState(() {
        categories = response["data"] ?? [];
      });
    }
  }

  void onCategoryChanged(int? categoryId) {
    setState(() {
      selectedCategoryId = categoryId;
    });
    loadMenu();
  }

  @override
  void dispose() {
    searchController.dispose();
    _searchDebounce?.cancel();
    super.dispose();
  }

  void onSearchChanged(String value) {
    setState(() {}); // refreshes the clear (x) icon as the user types

    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 400), () {
      searchQuery = value.trim();
      loadMenu();
    });
  }

  Future<void> loadMenu() async {
    final restaurantId = UserSession.restaurantId!;

    // Only the plain "just opened the screen" query (no search/category
    // filter) is ever cached - a filtered/searched load always shows the
    // spinner and goes straight to the network exactly as before.
    final bool isDefaultQuery =
        searchQuery.trim().isEmpty && selectedCategoryId == null;

    final cached =
        isDefaultQuery ? _menuService.getCachedMenuPage(restaurantId) : null;

    if (cached != null) {
      // Show the cached page instantly, no spinner - the network request
      // below still always runs and will quietly replace this the moment
      // it lands, so nothing stale lingers past that round trip.
      setState(() {
        currentPage = 1;
        items = cached["data"] ?? [];
        totalItems = cached["totalItems"] ?? items.length;
        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = true;
        currentPage = 1;
      });
    }

    final response = await _menuService.getMenuPage(
      restaurantId: restaurantId,
      page: currentPage,
      pageSize: pageSize,
      search: searchQuery,
      categoryId: selectedCategoryId,
    );

    if (response["status"] == true) {
      items = response["data"] ?? [];
      totalItems = response["totalItems"] ?? items.length;
    }

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });
  }

  Future<void> loadMoreMenu() async {
    if (isLoadingMore || !hasMoreItems) return;

    setState(() {
      isLoadingMore = true;
    });

    final response = await _menuService.getMenuPage(
      restaurantId: UserSession.restaurantId!,
      page: currentPage + 1,
      pageSize: pageSize,
      search: searchQuery,
      categoryId: selectedCategoryId,
    );

    if (response["status"] == true) {
      currentPage++;
      items.addAll(response["data"] ?? []);
      totalItems = response["totalItems"] ?? totalItems;
    }

    if (!mounted) return;

    setState(() {
      isLoadingMore = false;
    });
  }

  /// Groups the already category-sorted [items] (server sorts by
  /// `displayOrder` then item name) into ordered `category name -> items`
  /// buckets, so the UI can render one section per category.
  Map<String, List> _groupByCategory() {
    final grouped = <String, List>{};

    for (final item in items) {
      final category = (item["category"] as String?) ?? "Uncategorized";
      grouped.putIfAbsent(category, () => []).add(item);
    }

    return grouped;
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 900;

    final grouped = _groupByCategory();

    return Scaffold(
      appBar: CommonAppBar(
        title: "Menu Items",
        actions: isDesktop
            ? [
                IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: "Refresh",
                  onPressed: isLoading ? null : loadMenu,
                ),
              ]
            : null,
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [
            isDesktop
                ? Row(
                    children: [
                      Expanded(flex: 2, child: _buildSearchBar()),
                      const SizedBox(width: 12),
                      Expanded(child: _buildCategoryDropdown()),
                    ],
                  )
                : Column(
                    children: [
                      _buildSearchBar(),
                      const SizedBox(height: 12),
                      _buildCategoryDropdown(),
                    ],
                  ),

            const SizedBox(height: 16),

            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : items.isEmpty
                      ? const Center(child: Text("No menu items found"))
                      : RefreshIndicator(
                        onRefresh: loadMenu,
                        child: ListView.builder(
                          itemCount: grouped.length,
                          itemBuilder: (_, index) {
                            final category = grouped.keys.elementAt(index);
                            final categoryItems = grouped[category]!;

                            return Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                _buildCategoryHeader(
                                  category,
                                  categoryItems.length,
                                ),
                                const SizedBox(height: 10),
                                isDesktop
                                    ? GridView.builder(
                                        shrinkWrap: true,
                                        physics:
                                            const NeverScrollableScrollPhysics(),
                                        itemCount: categoryItems.length,
                                        gridDelegate:
                                            SliverGridDelegateWithFixedCrossAxisCount(
                                          crossAxisCount: width >= 1400
                                              ? 5
                                              : width >= 1100
                                                  ? 4
                                                  : 3,
                                          crossAxisSpacing: 18,
                                          mainAxisSpacing: 18,
                                          childAspectRatio: 0.82,
                                        ),
                                        itemBuilder: (_, i) =>
                                            _buildItemCard(categoryItems[i]),
                                      )
                                    : Column(
                                        children: categoryItems
                                            .map((item) =>
                                                _buildItemTile(item))
                                            .toList(),
                                      ),
                                const SizedBox(height: 20),
                              ],
                            );
                          },
                        ),
                      ),
            ),

            if (hasMoreItems) _buildLoadMoreButton(),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: searchController,
      onChanged: onSearchChanged,
      decoration: InputDecoration(
        hintText: "Search menu items...",
        prefixIcon: const Icon(Icons.search),
        suffixIcon: searchController.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  searchController.clear();
                  _searchDebounce?.cancel();
                  setState(() {
                    searchQuery = "";
                  });
                  loadMenu();
                },
              ),
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget _buildCategoryDropdown() {
    return DropdownButtonFormField<int?>(
      value: selectedCategoryId,
      isExpanded: true,
      onChanged: onCategoryChanged,
      decoration: InputDecoration(
        hintText: "All Categories",
        prefixIcon: const Icon(Icons.category_outlined),
        filled: true,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
      ),
      items: [
        const DropdownMenuItem<int?>(
          value: null,
          child: Text("All Categories"),
        ),
        ...categories.map<DropdownMenuItem<int?>>((cat) {
          return DropdownMenuItem<int?>(
            value: cat["categId"],
            child: Text(cat["categName"]),
          );
        }),
      ],
    );
  }

  Widget _buildCategoryHeader(String category, int count) {
    final theme = Theme.of(context);

    return Row(
      children: [
        Text(
          category,
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.bold,
          ),
        ),
        const SizedBox(width: 8),
        Text(
          "($count)",
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }

  Widget _buildLoadMoreButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Center(
        child: isLoadingMore
            ? const CircularProgressIndicator()
            : OutlinedButton(
          onPressed: loadMoreMenu,
          child: const Text("Load More"),
        ),
      ),
    );
  }

  Widget _buildItemTile(item) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.05),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),

      child: ListTile(
        contentPadding: const EdgeInsets.all(12),

        leading: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 60,
            height: 60,
            color: Theme.of(context).colorScheme.surfaceContainerHighest,
            child: item["image"] != null
                ? Image.network(
              item["image"],
              fit: BoxFit.cover,
              cacheWidth: 120,
              cacheHeight: 120,
            )
                : const Icon(Icons.fastfood),
          ),
        ),

        title: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            VegNonVegMark(
              isNonVeg: item["isNonVeg"].toString() == "1",
            ),
            const SizedBox(width: 6),
            Expanded(
              child: Text(
                item["itemName"],
                style: const TextStyle(
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ],
        ),

        subtitle: Padding(
          padding: const EdgeInsets.only(top: 6),

          child: Column(
            crossAxisAlignment:
            CrossAxisAlignment.start,

            children: [

              // 📂 CATEGORY

              Text(
                item["category"] ?? "",
                style: const TextStyle(
                  fontWeight: FontWeight.w500,
                ),
              ),

              const SizedBox(height: 8),

              // 🍽 DINE-IN PRICE

              SizedBox(
                height: 22,

                child: Align(
                  alignment: Alignment.centerLeft,

                  child: (
                      item["dineinPrice"] != null &&
                          item["dineinPrice"]
                              .toString()
                              .isNotEmpty
                  )

                      ? Text(
                    "Dine-In : ₹${item["dineinPrice"]}",

                    style: const TextStyle(
                      fontWeight:
                      FontWeight.w600,
                    ),
                  )

                      : const SizedBox(),
                ),
              ),

              // 🥡 TAKEAWAY PRICE

              SizedBox(
                height: 22,

                child: Align(
                  alignment: Alignment.centerLeft,

                  child: (
                      item["takeawayPrice"] != null &&
                          item["takeawayPrice"]
                              .toString()
                              .isNotEmpty
                  )

                      ? Text(
                    "Takeaway : ₹${item["takeawayPrice"]}",

                    style: const TextStyle(
                      fontWeight:
                      FontWeight.w600,
                    ),
                  )

                      : const SizedBox(),
                ),
              ),

              if (
              item["dineinPriceH"] != null ||
                  item["takeawayPriceH"] != null
              )

                const SizedBox(height: 6),

              if (
              item["dineinPriceH"] != null &&
                  item["dineinPriceH"].toString().isNotEmpty
              )

                Text(
                  "Half Dine-In : ₹${item["dineinPriceH"]}",

                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.orange,
                  ),
                ),

              if (
              item["takeawayPriceH"] != null &&
                  item["takeawayPriceH"].toString().isNotEmpty
              )

                Text(
                  "Half Takeaway : ₹${item["takeawayPriceH"]}",

                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    color: Colors.orange,
                  ),
                ),
            ],
          ),
        ),

        trailing: IconButton(

          icon: Icon(
            Icons.edit,
            color: theme.colorScheme.primary,
          ),

          onPressed: () async {

            await Navigator.push(

              context,

              MaterialPageRoute(

                builder: (_) => MenuItemFormScreen(
                  item: item,
                ),
              ),
            );

            loadMenu();
          },
        ),
      ),
    );
  }

  Widget _buildItemCard(item) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Container(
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

          // 🍽 IMAGE
          Expanded(
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
              child: Container(
                width: double.infinity,
                color: Theme.of(context).colorScheme.surfaceContainerHighest,

                child: item["image"] != null
                    ? Image.network(
                  item["image"],
                  fit: BoxFit.cover,
                  // Grid card image, not the small list thumbnail - sized
                  // generously enough for its larger rendered card height.
                  cacheWidth: 400,
                  cacheHeight: 400,
                )
                    : const Center(
                  child: Icon(
                    Icons.fastfood,
                    size: 50,
                  ),
                ),
              ),
            ),
          ),

          // 📄 DETAILS
          Padding(
            padding: const EdgeInsets.all(14),

            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [

                Row(
                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,

                  children: [

                    VegNonVegMark(
                      isNonVeg: item["isNonVeg"].toString() == "1",
                    ),

                    const SizedBox(width: 6),

                    Expanded(
                      child: Text(
                        item["itemName"],
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,

                        style:
                        theme.textTheme.titleMedium
                            ?.copyWith(
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),

                    IconButton(

                      icon: Icon(
                        Icons.edit,
                        color: theme.colorScheme.primary,
                      ),

                      onPressed: () async {

                        await Navigator.push(

                          context,

                          MaterialPageRoute(

                            builder: (_) =>
                                MenuItemFormScreen(
                                  item: item,
                                ),
                          ),
                        );

                        loadMenu();
                      },
                    ),
                  ],
                ),

                const SizedBox(height: 8),

                // 🏷 CATEGORY
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary
                        .withOpacity(0.08),
                    borderRadius: BorderRadius.circular(20),
                  ),

                  child: Text(
                    item["category"],
                    style: TextStyle(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ),

                const SizedBox(height: 12),

                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [

                    if (item["dineinPrice"] != null)

                      Text(
                        "Dine-In : ₹${item["dineinPrice"]}",
                        style: const TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),

                    if (item["takeawayPrice"] != null)

                      Padding(
                        padding: const EdgeInsets.only(top: 4),

                        child: Text(
                          "Takeaway : ₹${item["takeawayPrice"]}",
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),

                    if (
                    item["dineinPriceH"] != null ||
                        item["takeawayPriceH"] != null
                    )

                      const Padding(
                        padding: EdgeInsets.only(top: 8),
                        child: Divider(),
                      ),

                    if (
                    item["dineinPriceH"] != null &&
                        item["dineinPriceH"]
                            .toString()
                            .isNotEmpty
                    )

                      Padding(
                        padding: const EdgeInsets.only(top: 4),

                        child: Text(
                          "Half Dine-In : ₹${item["dineinPriceH"]}",
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.orange,
                          ),
                        ),
                      ),

                    if (
                    item["takeawayPriceH"] != null &&
                        item["takeawayPriceH"]
                            .toString()
                            .isNotEmpty
                    )

                      Padding(
                        padding: const EdgeInsets.only(top: 4),

                        child: Text(
                          "Half Takeaway : ₹${item["takeawayPriceH"]}",
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            color: Colors.orange,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}