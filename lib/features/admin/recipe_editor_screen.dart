import 'dart:async';

import 'package:flutter/material.dart';

import '../../common_app_bar.dart';
import '../../core/session/user_session.dart';
import '../../services/menu_service.dart';

/// One row in the recipe being edited - a raw-material menu_items row plus
/// how much of it this Finished Goods item consumes.
class _IngredientRow {
  final int rawItemId;
  final String name;
  final String? image;
  final TextEditingController quantityController;
  String unit;

  _IngredientRow({
    required this.rawItemId,
    required this.name,
    required this.image,
    required String quantity,
    required this.unit,
  }) : quantityController = TextEditingController(text: quantity);
}

/// Standard units offered for a recipe row. Kept as a small fixed list for
/// now rather than a per-restaurant-managed table (that's a bigger, later
/// addition if it's ever needed).
const List<String> _kUnits = [
  "Pieces",
  "Grams",
  "Kilograms",
  "Millilitres",
  "Litres",
];

/// Edits the recipe (bill of materials) for one Finished Goods menu item -
/// which Raw Material items, and how much of each, it consumes.
class RecipeEditorScreen extends StatefulWidget {
  final int itemId;

  const RecipeEditorScreen({super.key, required this.itemId});

  @override
  State<RecipeEditorScreen> createState() => _RecipeEditorScreenState();
}

class _RecipeEditorScreenState extends State<RecipeEditorScreen> {
  final MenuService _menuService = MenuService();

  bool isLoading = true;
  bool isSaving = false;

  Map<String, dynamic>? item;
  final List<_IngredientRow> ingredients = [];

  final searchController = TextEditingController();
  Timer? _searchDebounce;
  List<Map<String, dynamic>> searchResults = [];
  bool isSearching = false;

  @override
  void initState() {
    super.initState();
    _loadRecipe();
  }

  @override
  void dispose() {
    searchController.dispose();
    _searchDebounce?.cancel();

    for (final row in ingredients) {
      row.quantityController.dispose();
    }

    super.dispose();
  }

  Future<void> _loadRecipe() async {
    try {
      final response =
          await _menuService.getMenuItemIngredients(widget.itemId);

      if (!mounted) return;

      if (response["status"] == true) {
        setState(() {
          item = Map<String, dynamic>.from(response["item"]);

          for (final row in List<Map<String, dynamic>>.from(
            response["data"],
          )) {
            ingredients.add(
              _IngredientRow(
                rawItemId: row["rawItemId"],
                name: row["rawItemName"] ?? "",
                image: row["rawItemImage"],
                quantity: row["quantity"].toString(),
                unit: row["unit"] ?? _kUnits.first,
              ),
            );
          }

          isLoading = false;
        });
      } else {
        setState(() => isLoading = false);
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
    }
  }

  void _onSearchChanged(String value) {
    _searchDebounce?.cancel();

    if (value.trim().isEmpty) {
      setState(() {
        searchResults = [];
        isSearching = false;
      });
      return;
    }

    _searchDebounce = Timer(const Duration(milliseconds: 300), () async {
      setState(() => isSearching = true);

      final response = await _menuService.getMenuPage(
        restaurantId: UserSession.restaurantId!,
        page: 1,
        pageSize: 20,
        search: value,
        itemType: "R",
      );

      if (!mounted) return;

      setState(() {
        searchResults = response["status"] == true
            ? List<Map<String, dynamic>>.from(response["data"] ?? [])
            : [];
        isSearching = false;
      });
    });
  }

  void _addIngredient(Map<String, dynamic> rawItem) {
    final int rawItemId = rawItem["itemId"];

    // Already added - just leave the existing row as-is rather than
    // creating a duplicate.
    if (ingredients.any((row) => row.rawItemId == rawItemId)) {
      searchController.clear();
      setState(() => searchResults = []);
      return;
    }

    setState(() {
      ingredients.add(
        _IngredientRow(
          rawItemId: rawItemId,
          name: rawItem["itemName"] ?? "",
          image: rawItem["image"],
          quantity: "1",
          unit: _kUnits.first,
        ),
      );

      searchController.clear();
      searchResults = [];
    });
  }

  void _removeIngredient(_IngredientRow row) {
    setState(() {
      ingredients.remove(row);
    });
    row.quantityController.dispose();
  }

  Future<void> _saveRecipe() async {
    setState(() => isSaving = true);

    final payload = ingredients.map((row) {
      return {
        "rawItemId": row.rawItemId,
        "quantity": double.tryParse(row.quantityController.text) ?? 0,
        "unit": row.unit,
      };
    }).toList();

    try {
      final response = await _menuService.saveMenuItemIngredients(
        itemId: widget.itemId,
        ingredients: payload,
      );

      if (!mounted) return;

      if (response["status"] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Recipe saved successfully")),
        );
        Navigator.pop(context, true);
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(response["message"] ?? "Couldn't save recipe"),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Couldn't save recipe, please try again."),
        ),
      );
    }

    if (mounted) {
      setState(() => isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 900;

    return Scaffold(
      appBar: CommonAppBar(
        title: item?["itemName"]?.toString() ?? "Recipe Editor",
      ),

      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : isDesktop
              ? _buildDesktopBody()
              : _buildMobileBody(),
    );
  }

  Widget _buildDesktopBody() {
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: _buildBillOfMaterialsCard(),
          ),
          const SizedBox(width: 20),
          Expanded(
            flex: 2,
            child: _buildPresentationCard(),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileBody() {
    return Column(
      children: [
        Expanded(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(16),
            child: _buildIngredientsSection(),
          ),
        ),
        _buildSaveBar(),
      ],
    );
  }

  Widget _buildBillOfMaterialsCard() {
    final theme = Theme.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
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
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Bill of Materials",
                style: theme.textTheme.titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  "Ingredients: ${ingredients.length}",
                  style: TextStyle(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Text(
            "Manage required raw materials for this recipe.",
            style: theme.textTheme.bodySmall
                ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 18),
          _buildSearchField(),
          const SizedBox(height: 18),
          _buildIngredientList(),
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.end,
            children: [
              TextButton(
                onPressed: isSaving ? null : () => Navigator.pop(context),
                child: const Text("Cancel"),
              ),
              const SizedBox(width: 12),
              ElevatedButton.icon(
                onPressed: isSaving ? null : _saveRecipe,
                icon: isSaving
                    ? const SizedBox(
                        height: 16,
                        width: 16,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(Icons.save_outlined),
                label: const Text("Save Recipe"),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPresentationCard() {
    final theme = Theme.of(context);
    final image = item?["image"] as String?;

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
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: AspectRatio(
              aspectRatio: 1.3,
              child: image != null && image.isNotEmpty
                  ? Image.network(
                      image,
                      fit: BoxFit.cover,
                      cacheWidth: 500,
                      errorBuilder: (context, error, stackTrace) {
                        return const Center(
                          child: Icon(Icons.restaurant, size: 40),
                        );
                      },
                    )
                  : Container(
                      color: theme.colorScheme.primary.withOpacity(0.06),
                      child: const Center(
                        child: Icon(Icons.restaurant, size: 40),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildIngredientsSection() {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          "${ingredients.length} ingredient(s)",
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 12),
        _buildSearchField(),
        const SizedBox(height: 16),
        _buildIngredientList(),
      ],
    );
  }

  Widget _buildSearchField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: searchController,
          onChanged: _onSearchChanged,
          decoration: InputDecoration(
            hintText: "Search raw materials to add...",
            prefixIcon: const Icon(Icons.search),
            suffixIcon: isSearching
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      height: 16,
                      width: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : null,
            filled: true,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        if (searchResults.isNotEmpty)
          Container(
            margin: const EdgeInsets.only(top: 6),
            constraints: const BoxConstraints(maxHeight: 220),
            decoration: BoxDecoration(
              color: Theme.of(context).cardColor,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: Theme.of(context).dividerColor.withOpacity(0.2),
              ),
            ),
            child: ListView.builder(
              shrinkWrap: true,
              itemCount: searchResults.length,
              itemBuilder: (context, index) {
                final result = searchResults[index];
                return ListTile(
                  dense: true,
                  leading: const Icon(Icons.inventory_2_outlined),
                  title: Text(result["itemName"] ?? ""),
                  subtitle: Text(result["category"]?.toString() ?? ""),
                  onTap: () => _addIngredient(result),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildIngredientList() {
    final theme = Theme.of(context);

    if (ingredients.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(24),
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withOpacity(0.04),
          borderRadius: BorderRadius.circular(14),
        ),
        child: Text(
          "No ingredients added yet — search above to add one.",
          textAlign: TextAlign.center,
          style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
        ),
      );
    }

    return Column(
      children: ingredients.map((row) => _buildIngredientRow(row)).toList(),
    );
  }

  Widget _buildIngredientRow(_IngredientRow row) {
    final theme = Theme.of(context);

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withOpacity(0.04),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: theme.colorScheme.primary.withOpacity(0.1),
            backgroundImage:
                row.image != null && row.image!.isNotEmpty
                    ? NetworkImage(row.image!)
                    : null,
            child: row.image == null || row.image!.isEmpty
                ? Icon(
                    Icons.inventory_2_outlined,
                    size: 18,
                    color: theme.colorScheme.primary,
                  )
                : null,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              row.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          const SizedBox(width: 8),
          SizedBox(
            width: 60,
            child: TextField(
              controller: row.quantityController,
              keyboardType:
                  const TextInputType.numberWithOptions(decimal: true),
              textAlign: TextAlign.center,
              decoration: InputDecoration(
                isDense: true,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 8,
                  vertical: 8,
                ),
                filled: true,
                fillColor: theme.cardColor,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          DropdownButton<String>(
            value: row.unit,
            underline: const SizedBox.shrink(),
            items: _kUnits
                .map(
                  (unit) => DropdownMenuItem(
                    value: unit,
                    child: Text(unit, style: const TextStyle(fontSize: 13)),
                  ),
                )
                .toList(),
            onChanged: (value) {
              if (value == null) return;
              setState(() => row.unit = value);
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: Colors.red),
            onPressed: () => _removeIngredient(row),
          ),
        ],
      ),
    );
  }

  Widget _buildSaveBar() {
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
        child: SizedBox(
          width: double.infinity,
          height: 52,
          child: ElevatedButton.icon(
            onPressed: isSaving ? null : _saveRecipe,
            style: ElevatedButton.styleFrom(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
              ),
            ),
            icon: isSaving
                ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                : const Icon(Icons.save_outlined),
            label: const Text(
              "Save Changes",
              style: TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
        ),
      ),
    );
  }
}
