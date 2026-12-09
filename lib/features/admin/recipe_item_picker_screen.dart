import 'dart:async';

import 'package:flutter/material.dart';

import '../../common_app_bar.dart';
import '../../core/session/user_session.dart';
import '../../services/category_service.dart';
import '../../services/menu_service.dart';
import 'recipe_editor_screen.dart';

/// Lists Finished Goods menu items so staff can open one to manage its
/// recipe (Raw Material ingredients) via [RecipeEditorScreen]. Deliberately
/// has no "create item" affordance - that's the existing "Add Menu Item"
/// screen's job.
class RecipeItemPickerScreen extends StatefulWidget {
  const RecipeItemPickerScreen({super.key});

  @override
  State<RecipeItemPickerScreen> createState() =>
      _RecipeItemPickerScreenState();
}

class _RecipeItemPickerScreenState extends State<RecipeItemPickerScreen> {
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
    _loadItems();
    _fetchCategories();
  }

  @override
  void dispose() {
    searchController.dispose();
    _searchDebounce?.cancel();
    super.dispose();
  }

  Future<void> _fetchCategories() async {
    final response = await _categoryService.getCategories();

    if (!mounted) return;

    if (response["status"] == true) {
      setState(() {
        categories = response["data"] ?? [];
      });
    }
  }

  void _onSearchChanged(String value) {
    setState(() {}); // refreshes the clear (x) icon as the user types

    _searchDebounce?.cancel();
    _searchDebounce = Timer(const Duration(milliseconds: 300), () {
      searchQuery = value.trim();
      _loadItems();
    });
  }

  void _onCategoryChanged(int? categoryId) {
    setState(() => selectedCategoryId = categoryId);
    _loadItems();
  }

  Future<void> _loadItems() async {
    setState(() {
      isLoading = true;
      currentPage = 1;
    });

    final response = await _menuService.getMenuPage(
      restaurantId: UserSession.restaurantId!,
      page: currentPage,
      pageSize: pageSize,
      search: searchQuery,
      categoryId: selectedCategoryId,
      itemType: "F",
    );

    if (response["status"] == true) {
      items = response["data"] ?? [];
      totalItems = response["totalItems"] ?? items.length;
    }

    if (!mounted) return;

    setState(() => isLoading = false);
  }

  Future<void> _loadMoreItems() async {
    if (isLoadingMore || !hasMoreItems) return;

    setState(() => isLoadingMore = true);

    final response = await _menuService.getMenuPage(
      restaurantId: UserSession.restaurantId!,
      page: currentPage + 1,
      pageSize: pageSize,
      search: searchQuery,
      categoryId: selectedCategoryId,
      itemType: "F",
    );

    if (response["status"] == true) {
      currentPage++;
      items.addAll(response["data"] ?? []);
      totalItems = response["totalItems"] ?? totalItems;
    }

    if (!mounted) return;

    setState(() => isLoadingMore = false);
  }

  void _openRecipeEditor(Map item) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => RecipeEditorScreen(itemId: item["itemId"]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 900;

    return Scaffold(
      appBar: CommonAppBar(
        title: "Recipe Editor",
        actions: isDesktop
            ? [
                IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: "Refresh",
                  onPressed: isLoading ? null : _loadItems,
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
                      ? const Center(
                          child: Text("No finished goods items found"),
                        )
                      : isDesktop
                          ? _buildGrid(width)
                          : _buildList(),
            ),

            if (hasMoreItems)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Center(
                  child: isLoadingMore
                      ? const CircularProgressIndicator()
                      : OutlinedButton(
                          onPressed: _loadMoreItems,
                          child: const Text("Load More"),
                        ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return TextField(
      controller: searchController,
      onChanged: _onSearchChanged,
      decoration: InputDecoration(
        hintText: "Search finished goods...",
        prefixIcon: const Icon(Icons.search),
        suffixIcon: searchController.text.isEmpty
            ? null
            : IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  searchController.clear();
                  _searchDebounce?.cancel();
                  setState(() => searchQuery = "");
                  _loadItems();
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
      onChanged: _onCategoryChanged,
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

  Widget _buildGrid(double width) {
    return GridView.builder(
      itemCount: items.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: width >= 1400
            ? 5
            : width >= 1100
                ? 4
                : 3,
        crossAxisSpacing: 18,
        mainAxisSpacing: 18,
        childAspectRatio: 0.8,
      ),
      itemBuilder: (context, index) => _buildItemCard(items[index]),
    );
  }

  Widget _buildList() {
    return RefreshIndicator(
      onRefresh: _loadItems,
      child: ListView.builder(
        itemCount: items.length,
        itemBuilder: (context, index) {
          return Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: _buildItemTile(items[index]),
          );
        },
      ),
    );
  }

  Widget _buildItemCard(Map item) {
    final theme = Theme.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(20),
      onTap: () => _openRecipeEditor(item),
      child: Container(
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
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: const BorderRadius.vertical(
                  top: Radius.circular(20),
                ),
                child: item["image"] != null &&
                        item["image"].toString().isNotEmpty
                    ? Image.network(
                        item["image"],
                        fit: BoxFit.cover,
                        cacheWidth: 400,
                        errorBuilder: (context, error, stackTrace) {
                          return const Center(
                            child: Icon(Icons.restaurant, size: 36),
                          );
                        },
                      )
                    : Container(
                        color: theme.colorScheme.primary.withOpacity(0.06),
                        child: const Center(
                          child: Icon(Icons.restaurant, size: 36),
                        ),
                      ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    (item["category"] ?? "").toString().toUpperCase(),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    item["itemName"] ?? "",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildItemTile(Map item) {
    final theme = Theme.of(context);

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: () => _openRecipeEditor(item),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: SizedBox(
                width: 56,
                height: 56,
                child: item["image"] != null &&
                        item["image"].toString().isNotEmpty
                    ? Image.network(
                        item["image"],
                        fit: BoxFit.cover,
                        cacheWidth: 112,
                        errorBuilder: (context, error, stackTrace) {
                          return const Icon(Icons.restaurant);
                        },
                      )
                    : Container(
                        color: theme.colorScheme.primary.withOpacity(0.06),
                        child: const Icon(Icons.restaurant),
                      ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item["itemName"] ?? "",
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    (item["category"] ?? "").toString(),
                    style: theme.textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}
