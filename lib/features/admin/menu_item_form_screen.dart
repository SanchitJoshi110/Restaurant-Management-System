import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:restaurant_management/common_app_bar.dart';
import 'package:flutter/foundation.dart';
import 'package:file_picker/file_picker.dart';

import '../../core/session/user_session.dart';
import '../../globalFunctions.dart';
import '../../services/category_service.dart';
import '../../services/menu_service.dart';

/// Units a Raw Material item's stock quantity can be tracked in - kept as
/// a fixed list for now rather than a per-restaurant-managed table (same
/// simplification as the Recipe Editor's ingredient units).
const List<String> _kStockUnits = [
  "Pieces",
  "Grams",
  "Kilograms",
  "Millilitres",
  "Litres",
];

/// Add/edit form for a menu item. Pass [item] as null to add a new item,
/// or with an existing item's data to edit it.
class MenuItemFormScreen extends StatefulWidget {
  final Map<String, dynamic>? item;

  const MenuItemFormScreen({super.key, this.item});

  @override
  State<MenuItemFormScreen> createState() => _MenuItemFormScreenState();
}

class _MenuItemFormScreenState extends State<MenuItemFormScreen> {
  bool get isEditing => widget.item != null;

  final CategoryService _categoryService = CategoryService();
  final MenuService _menuService = MenuService();

  final nameController = TextEditingController();

  final TextEditingController dineInPriceController = TextEditingController();
  final TextEditingController takeawayPriceController = TextEditingController();
  final TextEditingController dineInPriceHController = TextEditingController();
  final TextEditingController takeawayPriceHController = TextEditingController();

  static final Map<double, String> taxOptions = {
    0: "0%",
    5: "GST 5%",
    18: "GST 18%",
    13: "VAT 13%",
  };
  double? selectedTaxPer;

  List categories = [];
  int? selectedCategory;
  bool isCategoryLoading = true;

  File? selectedImage;
  bool isLoading = false;

  bool hasHalfQuantity = false;
  bool isNonDiscounted = false;
  bool isNonVeg = false;

  // 'F' (Finished Goods, orderable on the real menu) or 'R' (Raw
  // Material, stock-only - used by Stock Management's recipes and
  // excluded from the ordering menu).
  String itemType = "F";

  // Stock unit (Raw Material only) - the unit its quantity is tracked in
  // on the Stock Management screen.
  String? selectedUnit;

  @override
  void initState() {
    super.initState();

    if (isEditing) {
      final item = widget.item!;

      nameController.text = item["itemName"] ?? "";
      dineInPriceController.text = item["dineinPrice"]?.toString() ?? "";
      takeawayPriceController.text = item["takeawayPrice"]?.toString() ?? "";
      dineInPriceHController.text = item["dineinPriceH"]?.toString() ?? "";
      takeawayPriceHController.text = item["takeawayPriceH"]?.toString() ?? "";

      hasHalfQuantity =
          item["dineinPriceH"] != null || item["takeawayPriceH"] != null;

      isNonDiscounted =
          item["discount"] == 0 || item["discount"] == "0";

      isNonVeg =
          item["isNonVeg"] == 1 || item["isNonVeg"] == "1";

      itemType = item["itemType"]?.toString() == "R" ? "R" : "F";

      selectedUnit = item["stockUnit"]?.toString();

      selectedCategory = item["categoryId"];

      selectedTaxPer = double.tryParse(item["taxPer"]?.toString() ?? "");
    }

    fetchCategories();
  }

  Future<void> fetchCategories() async {
    try {
      final response = await _categoryService.getCategories();

      if (response["status"] == true) {
        setState(() {
          categories = response["data"];
          isCategoryLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        isCategoryLoading = false;
      });
    }
  }

  Future<void> pickImage() async {
    try {
      // 📱 MOBILE (Android / iOS)
      if (!kIsWeb && (Platform.isAndroid || Platform.isIOS)) {
        final picked =
        await ImagePicker().pickImage(source: ImageSource.gallery);

        if (picked != null) {
          setState(() {
            selectedImage = File(picked.path);
          });
        }
      }

      // 💻 DESKTOP (Windows / macOS / Linux)
      else {
        FilePickerResult? result =
        await FilePicker.platform.pickFiles(
          type: FileType.image,
        );

        if (result != null && result.files.single.path != null) {
          setState(() {
            selectedImage = File(result.files.single.path!);
          });
        }
      }
    } catch (e) {
      if (!mounted){
        return;
      }
      globalFunctions.showAlertDialog(context, "Error", e.toString(), "OK");
    }
  }

  Future<void> _addItem() async {
    if (itemType == "R") {
      if (nameController.text.isEmpty) {
        globalFunctions.showAlertDialog(
            context, "Error", "Name is required", "OK");
        return;
      }

      if (selectedUnit == null) {
        globalFunctions.showAlertDialog(
            context, "Error", "Stock unit is required", "OK");
        return;
      }
    } else if (nameController.text.isEmpty || selectedCategory == null ||
        (
            dineInPriceController.text.isEmpty &&
                takeawayPriceController.text.isEmpty
        )
      )
    {
      globalFunctions.showAlertDialog(
          context,
          "Error",
          "Name, Category and at least one price are required",
          "OK"
      );
      return;
    }

    if (itemType == "F" &&
        hasHalfQuantity &&
        dineInPriceHController.text.isEmpty &&
        takeawayPriceHController.text.isEmpty)
    {
      globalFunctions.showAlertDialog(
          context,
          "Error",
          "At least one half price is required",
          "OK"
      );
      return;
    }

    setState(() => isLoading = true);

    FormData formData = FormData.fromMap({
      "restaurantId": UserSession.restaurantId,

      "name": nameController.text,

      "category": selectedCategory ?? "",

      "dineinPrice": dineInPriceController.text,

      "dineinPriceH": dineInPriceHController.text,

      "takeawayPrice": takeawayPriceController.text,

      "takeawayPriceH": takeawayPriceHController.text,

      "discount": isNonDiscounted ? "0" : "1",

      "isNonVeg": isNonVeg ? "1" : "0",

      "taxPer": selectedTaxPer?.toString() ?? "",

      "itemType": itemType,

      "unit": selectedUnit ?? "",

      if (selectedImage != null)
        "image": await MultipartFile.fromFile(
          selectedImage!.path,
          filename: selectedImage!.path.split('/').last,
        ),
    });

    try {
      final response = await _menuService.addMenuItem(formData);

      if (response["status"] == true) {
        if (!mounted) return;

        // When opened via Navigator.push (e.g. from View/Edit Menu), pop
        // back to the caller as before. When embedded directly as a
        // dashboard pane (e.g. Admin sidebar's "Add Menu Item"), there is
        // no route to pop - reset the form in place instead so the admin
        // can keep adding items without the app crashing on a pop with an
        // empty navigator stack.
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        } else {
          _resetFormAfterAdd();
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Item added successfully")),
          );
        }
      } else {
        if (!mounted) return;

        globalFunctions.showAlertDialog(
          context,
          "Error",
          response["message"],
          "OK",
        );
      }

    } catch (e) {
      if (!mounted) {
        return;
      }
      globalFunctions.showAlertDialog(context, "Error", e.toString(), "OK");
    }

    if (mounted) {
      setState(() => isLoading = false);
    }
  }

  void _resetFormAfterAdd() {
    setState(() {
      nameController.clear();
      dineInPriceController.clear();
      takeawayPriceController.clear();
      dineInPriceHController.clear();
      takeawayPriceHController.clear();
      selectedCategory = null;
      selectedTaxPer = null;
      selectedImage = null;
      hasHalfQuantity = false;
      isNonDiscounted = false;
      isNonVeg = false;
      itemType = "F";
      selectedUnit = null;
    });
  }

  Future<void> _updateItem() async {
    if (itemType == "R") {
      if (nameController.text.trim().isEmpty) {
        globalFunctions.showAlertDialog(
          context,
          "Error",
          "Name is required",
          "OK",
        );

        return;
      }

      if (selectedUnit == null) {
        globalFunctions.showAlertDialog(
          context,
          "Error",
          "Stock unit is required",
          "OK",
        );

        return;
      }
    } else {
      if (nameController.text.trim().isEmpty || selectedCategory == null) {
        globalFunctions.showAlertDialog(
          context,
          "Error",
          "Name and category are required",
          "OK",
        );

        return;
      }

      if (dineInPriceController.text.trim().isEmpty &&
          takeawayPriceController.text.trim().isEmpty) {

        if (
        hasHalfQuantity &&
            dineInPriceHController.text.trim().isEmpty &&
            takeawayPriceHController.text.trim().isEmpty
        ) {
          globalFunctions.showAlertDialog(
            context,
            "Error",
            "Enter at least one half price",
            "OK",
          );

          return;
        }

        globalFunctions.showAlertDialog(
          context,
          "Error",
          "At least one price is required",
          "OK",
        );

        return;
      }
    }

    setState(() {
      isLoading = true;
    });

    try {
      FormData formData = FormData.fromMap({
        "id": widget.item!["itemId"],

        "restaurantId": UserSession.restaurantId,

        "name": nameController.text.trim(),

        "category": selectedCategory ?? "",

        "dineinPrice": dineInPriceController.text.trim(),

        "dineinPriceH":
        hasHalfQuantity ? dineInPriceHController.text.trim() : "",

        "takeawayPrice": takeawayPriceController.text.trim(),

        "takeawayPriceH":
        hasHalfQuantity ? takeawayPriceHController.text.trim() : "",

        "discount": isNonDiscounted ? "0" : "1",

        "isNonVeg": isNonVeg ? "1" : "0",

        "taxPer": selectedTaxPer?.toString() ?? "",

        "itemType": itemType,

        "unit": selectedUnit ?? "",

        if (selectedImage != null)
          "image": await MultipartFile.fromFile(
            selectedImage!.path,
            filename: selectedImage!.path.split("/").last,
          ),
      });

      final response = await _menuService.updateMenuItem(formData);

      if (response["status"] == true) {
        if (!mounted) return;
        Navigator.pop(context, true);
      } else {
        if (!mounted) return;

        globalFunctions.showAlertDialog(
          context,
          "Error",
          response["message"],
          "OK",
        );
      }
    } catch (e) {
      if (!mounted) return;

      globalFunctions.showAlertDialog(
        context,
        "Error",
        e.toString(),
        "OK",
      );
    }

    if (mounted) {
      setState(() {
        isLoading = false;
      });
    }
  }

  void _cancel() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else if (!isEditing) {
      _resetFormAfterAdd();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 900;

    final String? existingImageUrl =
        isEditing ? widget.item!["image"] as String? : null;

    final formColumn = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 🍔 NAME FIELD
        TextField(
          controller: nameController,
          decoration: const InputDecoration(
            labelText: "Item Name",
            hintText: "e.g. Gourmet Cheeseburger",
            prefixIcon: Icon(Icons.fastfood_outlined),
          ),
        ),

        const SizedBox(height: 22),

        // 🧱 ITEM TYPE / DIETARY TYPE
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: _radioGroup(
                theme: theme,
                title: "Item Type",
                options: [
                  _RadioOption(
                    label: "Finished Goods",
                    selected: itemType == "F",
                    onTap: () => setState(() => itemType = "F"),
                  ),
                  _RadioOption(
                    label: "Raw Material",
                    selected: itemType == "R",
                    onTap: () => setState(() => itemType = "R"),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: _radioGroup(
                theme: theme,
                title: "Dietary Type",
                options: [
                  _RadioOption(
                    label: "Veg",
                    selected: !isNonVeg,
                    onTap: () => setState(() => isNonVeg = false),
                  ),
                  _RadioOption(
                    label: "Non-Veg",
                    selected: isNonVeg,
                    onTap: () => setState(() => isNonVeg = true),
                  ),
                ],
              ),
            ),
          ],
        ),

        const SizedBox(height: 22),

        // 🏷 CATEGORY (Finished Goods) / STOCK UNIT (Raw Material) + TAX
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: itemType == "F"
                  ? (isCategoryLoading
                      ? const Center(
                          child: Padding(
                            padding: EdgeInsets.all(12),
                            child: CircularProgressIndicator(),
                          ),
                        )
                      : DropdownButtonFormField<int>(
                          value: selectedCategory,
                          isExpanded: true,
                          items: categories
                              .map<DropdownMenuItem<int>>((cat) {
                            return DropdownMenuItem<int>(
                              value: cat["categId"],
                              child: Text(cat["categName"]),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setState(() => selectedCategory = value);
                          },
                          decoration: const InputDecoration(
                            labelText: "Category",
                            prefixIcon: Icon(Icons.category_outlined),
                          ),
                        ))
                  : DropdownButtonFormField<String>(
                      value: _kStockUnits.contains(selectedUnit)
                          ? selectedUnit
                          : null,
                      isExpanded: true,
                      items: _kStockUnits
                          .map((u) => DropdownMenuItem(
                                value: u,
                                child: Text(u),
                              ))
                          .toList(),
                      onChanged: (value) {
                        setState(() => selectedUnit = value);
                      },
                      decoration: const InputDecoration(
                        labelText: "Stock Unit",
                        prefixIcon: Icon(Icons.straighten_outlined),
                      ),
                    ),
            ),
            const SizedBox(width: 20),
            Expanded(
              child: DropdownButtonFormField<double>(
                value: selectedTaxPer,
                isExpanded: true,
                items: taxOptions.entries
                    .map((e) => DropdownMenuItem(
                          value: e.key,
                          child: Text(e.value),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() => selectedTaxPer = value);
                },
                decoration: const InputDecoration(
                  labelText: "Tax Type",
                  prefixIcon: Icon(Icons.receipt_long_outlined),
                ),
              ),
            ),
          ],
        ),

        if (itemType == "F") ...[
          const SizedBox(height: 22),

          // 💰 PRICE BOX
          _priceBox(theme),

          const SizedBox(height: 16),

          // ⚙️ HALF QUANTITY / NON-DISCOUNTED TOGGLES
          _optionsBox(theme, [
            _toggleTile(
              theme: theme,
              title: "Half Quantity Option",
              subtitle: "Allow half-portions to be ordered.",
              value: hasHalfQuantity,
              onChanged: (v) => setState(() => hasHalfQuantity = v),
            ),
            if (hasHalfQuantity)
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: dineInPriceHController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: "Dine-In Price (Half)",
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextField(
                        controller: takeawayPriceHController,
                        keyboardType: TextInputType.number,
                        decoration: const InputDecoration(
                          labelText: "Takeaway Price (Half)",
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            _toggleTile(
              theme: theme,
              title: "Non-Discounted Item",
              subtitle: "Cashier POS discounts will not apply to this item.",
              value: isNonDiscounted,
              onChanged: (v) => setState(() => isNonDiscounted = v),
              isLast: true,
            ),
          ]),
        ],
      ],
    );

    final imagePanel = itemType == "F"
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Item Image",
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.w600),
                  ),
                  TextButton(
                    onPressed: pickImage,
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(0, 0),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text("Change Photo"),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: pickImage,
                child: Container(
                  height: 190,
                  width: double.infinity,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary.withOpacity(0.04),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(
                      color: theme.colorScheme.primary.withOpacity(0.25),
                    ),
                  ),
                  child: selectedImage != null

                      // ✅ NEWLY PICKED IMAGE PREVIEW
                      ? ClipRRect(
                          borderRadius: BorderRadius.circular(20),
                          child: Image.file(
                            selectedImage!,
                            fit: BoxFit.cover,
                          ),
                        )

                      // 🖼 EXISTING IMAGE PREVIEW (edit mode)
                      : existingImageUrl != null
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(20),
                              child: Image.network(
                                existingImageUrl,
                                fit: BoxFit.cover,
                                cacheWidth: 700,
                                cacheHeight: 360,
                              ),
                            )

                          // 📤 EMPTY STATE
                          : Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_photo_alternate_outlined,
                                  size: 45,
                                  color: theme.colorScheme.primary,
                                ),
                                const SizedBox(height: 12),
                                Text(
                                  "Select Item Image",
                                  style: theme.textTheme.titleSmall?.copyWith(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  "Tap to upload menu item photo",
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: theme.colorScheme.onSurfaceVariant,
                                  ),
                                ),
                              ],
                            ),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                "High-quality square images (1024x1024 recommended) "
                "look best on the digital menu.",
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          )
        : null;

    return Scaffold(
      appBar: CommonAppBar(
        title: isEditing ? "Edit Menu Item" : "Add Menu Item",
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),

        child: Container(
          padding: const EdgeInsets.all(28),

          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(24),

            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(isDark ? 0.35 : 0.06),
                blurRadius: 15,
                offset: const Offset(0, 6),
              ),
            ],
          ),

          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              // 🔷 HEADER ICON
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.1),
                  borderRadius: BorderRadius.circular(16),
                ),

                child: Icon(
                  Icons.restaurant_menu,
                  color: theme.colorScheme.primary,
                  size: 30,
                ),
              ),

              const SizedBox(height: 20),

              // 📝 TITLE
              Text(
                isEditing ? "Update Menu Item" : "Create Menu Item",
                style: theme.textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              // 📄 SUBTITLE
              Text(
                "Add food items, pricing, categories, and images for "
                "restaurant menu management. Changes will immediately "
                "reflect on the POS.",
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),

              const SizedBox(height: 30),

              if (isDesktop && imagePanel != null)
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(flex: 3, child: formColumn),
                    const SizedBox(width: 28),
                    SizedBox(width: 280, child: imagePanel),
                  ],
                )
              else ...[
                formColumn,
                if (imagePanel != null) ...[
                  const SizedBox(height: 28),
                  imagePanel,
                ],
              ],

              const SizedBox(height: 30),

              // 🔘 SUBMIT BUTTON
              SizedBox(
                width: double.infinity,
                height: 52,

                child: ElevatedButton.icon(
                  onPressed: isLoading
                      ? null
                      : (isEditing ? _updateItem : _addItem),

                  icon: isLoading
                      ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: Colors.white,
                    ),
                  )
                      : Icon(isEditing ? Icons.save_outlined : Icons.add),

                  label: Text(
                    isLoading
                        ? (isEditing ? "Updating Item..." : "Adding Item...")
                        : (isEditing ? "Update Item" : "Add Menu Item"),

                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 16,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // ❌ CANCEL
              Center(
                child: TextButton(
                  onPressed: isLoading ? null : _cancel,
                  child: const Text("Cancel"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _radioGroup({
    required ThemeData theme,
    required String title,
    required List<_RadioOption> options,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(fontWeight: FontWeight.w600),
        ),
        const SizedBox(height: 8),
        for (final option in options)
          InkWell(
            onTap: option.onTap,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                children: [
                  Icon(
                    option.selected
                        ? Icons.radio_button_checked
                        : Icons.radio_button_off,
                    size: 18,
                    color: option.selected
                        ? theme.colorScheme.primary
                        : theme.colorScheme.outline,
                  ),
                  const SizedBox(width: 8),
                  Text(option.label),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _priceBox(ThemeData theme) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      child: IntrinsicHeight(
        child: Row(
          children: [
            Expanded(
              child: _priceField(
                theme,
                "DINE-IN PRICE (FULL)",
                dineInPriceController,
              ),
            ),
            const SizedBox(width: 16),
            VerticalDivider(
              width: 1,
              color: theme.colorScheme.outlineVariant,
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _priceField(
                theme,
                "TAKEAWAY PRICE (FULL)",
                takeawayPriceController,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _priceField(
    ThemeData theme,
    String label,
    TextEditingController controller,
  ) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: theme.textTheme.labelSmall?.copyWith(
            fontWeight: FontWeight.bold,
            color: theme.colorScheme.onSurfaceVariant,
            letterSpacing: 0.4,
          ),
        ),
        const SizedBox(height: 6),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: const InputDecoration(
            isDense: true,
            border: InputBorder.none,
            contentPadding: EdgeInsets.zero,
            prefixText: "₹ ",
            hintText: "0.00",
          ),
          style: theme.textTheme.titleMedium,
        ),
      ],
    );
  }

  Widget _optionsBox(ThemeData theme, List<Widget> children) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      decoration: BoxDecoration(
        border: Border.all(color: theme.colorScheme.outlineVariant),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(children: children),
    );
  }

  Widget _toggleTile({
    required ThemeData theme,
    required String title,
    required String subtitle,
    required bool value,
    required ValueChanged<bool> onChanged,
    bool isLast = false,
  }) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Switch(value: value, onChanged: onChanged),
            ],
          ),
        ),
        if (!isLast) Divider(height: 1, color: theme.colorScheme.outlineVariant),
      ],
    );
  }
}

class _RadioOption {
  final String label;
  final bool selected;
  final VoidCallback onTap;

  const _RadioOption({
    required this.label,
    required this.selected,
    required this.onTap,
  });
}
