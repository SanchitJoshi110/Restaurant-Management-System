import 'package:flutter/material.dart';
import 'package:restaurant_management/common_app_bar.dart';
import '../../services/category_service.dart';

class AddCategoryScreen extends StatefulWidget {
  const AddCategoryScreen({super.key});

  @override
  State<AddCategoryScreen> createState() => _AddCategoryScreenState();
}

class _AddCategoryScreenState extends State<AddCategoryScreen> {
  final TextEditingController nameController = TextEditingController();
  bool isLoading = false;
  final CategoryService _categoryService = CategoryService();

  Future<void> addCategory() async {
    if (nameController.text.trim().isEmpty) return;

    setState(() => isLoading = true);

    try {
      final response = await _categoryService.addCategory(
        nameController.text.trim(),
      );

      if (!mounted) return;

      if (response["status"] == true) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Category Added")),
        );

        // Only a route when opened via Navigator.push - when embedded as
        // the Admin dashboard's "Add Category" pane there is nothing to
        // pop, and doing so blanks the dashboard instead.
        if (Navigator.canPop(context)) {
          Navigator.pop(context);
        } else {
          nameController.clear();
        }
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(response["message"])),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }

    if (!mounted) return;
    setState(() => isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 900;

    return Scaffold(
      appBar: const CommonAppBar(
        title: "Add Category",
        // title: const Text(
        //   "Add Category",
        //   style: TextStyle(fontWeight: FontWeight.w600),
        // ),
        // centerTitle: true,
      ),

      body: Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),

          child: Container(
            width: isDesktop ? 450 : double.infinity,
            padding: const EdgeInsets.all(28),

            decoration: BoxDecoration(
              color: theme.cardColor,
              borderRadius: BorderRadius.circular(24),

              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(
                      isDark ? 0.35 : 0.06),
                  blurRadius: 15,
                  offset: const Offset(0, 6),
                ),
              ],
            ),

            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                // 🔷 HEADER ICON
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primary
                        .withOpacity(0.1),
                    borderRadius: BorderRadius.circular(16),
                  ),

                  child: Icon(
                    Icons.category_outlined,
                    color: theme.colorScheme.primary,
                    size: 30,
                  ),
                ),

                const SizedBox(height: 20),

                // 📝 TITLE
                Text(
                  "Create New Category",
                  style: theme.textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 8),

                // 📄 SUBTITLE
                Text(
                  "Add a new category to organize restaurant menu items.",
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),

                const SizedBox(height: 30),

                // 🏷 INPUT FIELD
                TextField(
                  controller: nameController,
                  textInputAction: TextInputAction.done,
                  decoration: InputDecoration(
                    labelText: "Category Name",
                    hintText: "e.g. Beverages, Desserts",
                    prefixIcon: const Icon(Icons.edit_outlined),
                  ),
                ),

                const SizedBox(height: 28),

                // 🔘 BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 52,

                  child: ElevatedButton.icon(
                    onPressed: isLoading ? null : addCategory,

                    icon: isLoading
                        ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.5,
                        color: Colors.white,
                      ),
                    )
                        : const Icon(Icons.add),

                    label: Text(
                      isLoading
                          ? "Adding..."
                          : "Add Category",

                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

}