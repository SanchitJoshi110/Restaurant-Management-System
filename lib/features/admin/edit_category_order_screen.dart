import 'package:flutter/material.dart';
import '../../common_app_bar.dart';
import '../../services/category_service.dart';

class EditCategoryOrderScreen extends StatefulWidget {
  const EditCategoryOrderScreen({super.key});

  @override
  State<EditCategoryOrderScreen> createState() =>
      _EditCategoryOrderScreenState();
}

class _EditCategoryOrderScreenState
    extends State<EditCategoryOrderScreen> {

  List categories = [];
  bool isLoading = true;
  final CategoryService _categoryService = CategoryService();

  @override
  void initState() {
    super.initState();
    fetchCategories();
  }

  void showEditDialog(Map cat) {
    final controller = TextEditingController(text: cat["categName"]);

    showDialog(
      context: context,
      builder: (_) {
        return AlertDialog(
          title: const Text("Edit Category"),
          content: TextField(
            controller: controller,
            decoration: const InputDecoration(
              labelText: "Category Name",
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text("Cancel"),
            ),
            ElevatedButton(
              onPressed: () async {
                Navigator.pop(context);
                await updateCategory(
                  int.parse(cat["categId"].toString()),
                  controller.text,
                );
              },
              child: const Text("Update"),
            ),
          ],
        );
      },
    );
  }

  Future<void> updateCategory(int id, String name) async {
    try {
      final response = await _categoryService.updateCategory(
        id: id,
        name: name,
      );

      if (!mounted) return;

      if (response["status"] == true) {
        fetchCategories(); // refresh list

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Category Updated")),
        );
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
  }

  Future<void> fetchCategories() async {
    final response = await _categoryService.getCategories();

    setState(() {
      categories = response["data"];
      isLoading = false;
    });
  }

  Future<void> saveOrder() async {
    final reordered = [
      for (int i = 0; i < categories.length; i++)
        {
          "categId": categories[i]["categId"],
          "displayOrder": i + 1,
        },
    ];

    final response =
    await _categoryService.updateCategoryOrderBulk(reordered);

    if (!mounted) return;

    if (response["status"] == true) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Order Updated")),
      );

      // Only a route when opened via Navigator.push - when embedded as the
      // Admin dashboard's "Edit Item Position" pane there is nothing to
      // pop, and doing so blanks the dashboard instead.
      if (Navigator.canPop(context)) {
        Navigator.pop(context);
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(response["message"] ?? "Failed to save order")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return Scaffold(
      appBar: CommonAppBar(
        title: "Edit Category Order",

        actions: [

          // 🔄 REFRESH BUTTON (no pull-to-refresh here - this list is
          // drag-to-reorder, and a pull gesture would conflict with that)
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: "Refresh",
            onPressed: isLoading ? null : fetchCategories,
          ),

          // 💾 SAVE BUTTON
          Padding(
            padding: const EdgeInsets.only(right: 10),

            child: FilledButton.icon(
              onPressed: saveOrder,
              icon: const Icon(Icons.save_outlined),
              label: const Text("Save"),
            ),
          ),
        ],
      ),

      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(),
      )

          : Column(
        children: [

          // 📄 HEADER INFO
          Padding(
            padding: const EdgeInsets.fromLTRB(
                20, 20, 20, 10),

            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),

              decoration: BoxDecoration(
                color: theme.cardColor,
                borderRadius:
                BorderRadius.circular(20),

                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(
                        isDark ? 0.35 : 0.05),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),

              child: Row(
                children: [

                  // 🔷 ICON
                  Container(
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.primary
                          .withOpacity(0.1),

                      borderRadius:
                      BorderRadius.circular(14),
                    ),

                    child: Icon(
                      Icons.reorder,
                      color:
                      theme.colorScheme.primary,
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
                          "Manage Category Order",
                          style: theme
                              .textTheme.titleMedium
                              ?.copyWith(
                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          "Drag and reorder categories to change their display sequence.",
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
            ),
          ),

          // 📋 REORDERABLE LIST
          Expanded(
            child: ReorderableListView.builder(
              padding: const EdgeInsets.all(20),

              itemCount: categories.length,

              onReorder:
                  (oldIndex, newIndex) {
                setState(() {
                  if (newIndex > oldIndex) {
                    newIndex--;
                  }

                  final item =
                  categories.removeAt(
                      oldIndex);

                  categories.insert(
                      newIndex, item);
                });
              },

              itemBuilder: (context, index) {
                final cat = categories[index];

                return Container(
                  key: ValueKey(cat["categId"]),

                  margin:
                  const EdgeInsets.only(
                      bottom: 14),

                  decoration: BoxDecoration(
                    color: theme.cardColor,
                    borderRadius:
                    BorderRadius.circular(
                        18),

                    boxShadow: [
                      BoxShadow(
                        color: Colors.black
                            .withOpacity(
                            isDark
                                ? 0.35
                                : 0.05),

                        blurRadius: 8,
                        offset:
                        const Offset(0, 4),
                      ),
                    ],
                  ),

                  child: ListTile(
                    contentPadding:
                    const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 8,
                    ),

                    // 🔀 DRAG HANDLE
                    leading: Container(
                      padding:
                      const EdgeInsets.all(10),

                      decoration: BoxDecoration(
                        color: theme
                            .colorScheme.primary
                            .withOpacity(0.1),

                        borderRadius:
                        BorderRadius.circular(
                            12),
                      ),

                      child: Icon(
                        Icons.drag_handle,
                        color: theme
                            .colorScheme.primary,
                      ),
                    ),

                    // 📄 CATEGORY NAME
                    title: Text(
                      cat["categName"],
                      style: theme
                          .textTheme.titleSmall
                          ?.copyWith(
                        fontWeight:
                        FontWeight.w600,
                      ),
                    ),

                    subtitle: Text(
                      "Drag to reorder",
                      style: TextStyle(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),

                    // ✏ EDIT BUTTON
                    trailing: IconButton(
                      icon: Icon(
                        Icons.edit_outlined,
                        color: theme
                            .colorScheme.primary,
                      ),

                      onPressed: () {
                        showEditDialog(cat);
                      },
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

}