import 'package:flutter/material.dart';
import '../../common_app_bar.dart';
import '../../core/session/user_session.dart';
import '../../widgets/admin_card.dart';
import '../cashier/bill_summary_screen.dart';
import '../cashier/item_summary_screen.dart';
import 'ManageStaffScreen.dart';
import 'ReportSettingsScreen.dart';
import 'add_category_screen.dart';
import 'edit_category_order_screen.dart';
import 'menu_item_form_screen.dart';
import 'recipe_item_picker_screen.dart';
import 'stock_management_screen.dart';
import 'user_form_screen.dart';
import 'view_menu_screen.dart';
import '../auth/create_restaurant_screen.dart';

/// One entry in the admin nav (desktop sidebar item / mobile "Overview"
/// tile) - [content] is built lazily, only while this entry is selected.
/// [section] groups related items together in the sidebar/Overview grid
/// (null for Overview itself, which is never grouped).
class _AdminNavItem {
  final String title;
  final String subtitle;
  final IconData icon;
  final WidgetBuilder content;
  final String? section;

  const _AdminNavItem({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.content,
    this.section,
  });
}

/// Rollback switch for the grouped sidebar/Overview layout below - flip to
/// false to instantly revert to the original flat list/grid (both
/// implementations are kept side by side, nothing is deleted).
const bool _useGroupedAdminLayout = true;

/// Display order of sections in the grouped sidebar/Overview grid -
/// independent of _buildNavItems' own (unchanged, for rollback) order.
const List<String> _kAdminSectionOrder = [
  "Menu Management",
  "Inventory & Recipes",
  "Staff",
  "Reports",
  "Settings",
];

class AdminMenuScreen extends StatefulWidget {
  const AdminMenuScreen({super.key});

  @override
  State<AdminMenuScreen> createState() => _AdminMenuScreenState();
}

class _AdminMenuScreenState extends State<AdminMenuScreen> {
  int _selectedIndex = 0;

  // Mobile bottom nav only surfaces the most-used sections directly -
  // "Dashboard" is the full tile grid (below) giving access to everything
  // else, since a bottom bar can't hold 11 items. These map by title into
  // the same _navItems list built in build().
  static const List<String> _mobileBottomTabs = [
    "Overview",
    "Stock Management",
    "Recipe Editor",
  ];

  List<_AdminNavItem> _buildNavItems(BuildContext context) {
    return [
      _AdminNavItem(
        title: "Overview",
        subtitle: "Dashboard summary",
        icon: Icons.dashboard_outlined,
        content: (_) => _useGroupedAdminLayout
            ? _GroupedOverviewPane(
                items: _buildNavItems(context),
                onSelect: (title) =>
                    _selectByTitle(_buildNavItems(context), title),
              )
            : _OverviewPane(
                onSelect: (title) =>
                    _selectByTitle(_buildNavItems(context), title),
              ),
      ),
      _AdminNavItem(
        title: "Stock Management",
        subtitle: "Track and update raw material stock",
        icon: Icons.inventory_2_outlined,
        content: (_) => const StockManagementScreen(),
        section: "Inventory & Recipes",
      ),
      _AdminNavItem(
        title: "Recipe Editor",
        subtitle: "Assign raw materials to menu items",
        icon: Icons.menu_book_outlined,
        content: (_) => const RecipeItemPickerScreen(),
        section: "Inventory & Recipes",
      ),
      _AdminNavItem(
        title: "Manage Restaurant",
        subtitle: "Edit your restaurant's profile details",
        icon: Icons.storefront_outlined,
        content: (_) => const CreateRestaurantScreen(isEditMode: true),
        section: "Settings",
      ),
      _AdminNavItem(
        title: "Add Menu Item",
        subtitle: "Create new food & drink items",
        icon: Icons.add_box_outlined,
        content: (_) => const MenuItemFormScreen(),
        section: "Menu Management",
      ),
      _AdminNavItem(
        title: "View / Edit Menu",
        subtitle: "Manage existing menu items",
        icon: Icons.restaurant_outlined,
        content: (_) => const ViewMenuScreen(),
        section: "Menu Management",
      ),
      _AdminNavItem(
        title: "Edit Item Position",
        subtitle: "Organize menu display order",
        icon: Icons.reorder_outlined,
        content: (_) => const EditCategoryOrderScreen(),
        section: "Menu Management",
      ),
      _AdminNavItem(
        title: "Add Category",
        subtitle: "Create food categories",
        icon: Icons.category_outlined,
        content: (_) => const AddCategoryScreen(),
        section: "Menu Management",
      ),
      _AdminNavItem(
        title: "Create User",
        subtitle: "Add waiter, cashier or chef",
        icon: Icons.person_add_alt_1_outlined,
        content: (_) => const UserFormScreen(),
        section: "Staff",
      ),
      _AdminNavItem(
        title: "Manage Staff",
        subtitle: "View and manage employees",
        icon: Icons.groups_outlined,
        content: (_) => const ManageStaffScreen(),
        section: "Staff",
      ),
      _AdminNavItem(
        title: "Bill Summary",
        subtitle: "View bills, filterable by cashier",
        icon: Icons.receipt_long_outlined,
        content: (_) => const BillSummaryScreen(),
        section: "Reports",
      ),
      _AdminNavItem(
        title: "Item Summary",
        subtitle: "View item-wise sales totals",
        icon: Icons.bar_chart_outlined,
        content: (_) => ItemSummaryScreen(),
        section: "Reports",
      ),
      _AdminNavItem(
        title: "Invoice Styling",
        subtitle: "Customize invoice appearance",
        icon: Icons.palette_outlined,
        content: (_) => const ReportSettingsScreen(),
        section: "Settings",
      ),
    ];
  }

  void _selectByTitle(List<_AdminNavItem> items, String title) {
    final index = items.indexWhere((item) => item.title == title);
    if (index != -1) {
      setState(() => _selectedIndex = index);
    }
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 900;

    final navItems = _buildNavItems(context);

    if (_selectedIndex >= navItems.length) {
      _selectedIndex = 0;
    }

    return Scaffold(
      body: isDesktop
          ? Row(
              children: [
                _useGroupedAdminLayout
                    ? _GroupedSidebar(
                        items: navItems,
                        selectedIndex: _selectedIndex,
                        onSelect: (index) {
                          setState(() => _selectedIndex = index);
                        },
                      )
                    : _Sidebar(
                        items: navItems,
                        selectedIndex: _selectedIndex,
                        onSelect: (index) {
                          setState(() => _selectedIndex = index);
                        },
                      ),
                Expanded(
                  child: navItems[_selectedIndex].content(context),
                ),
              ],
            )
          : navItems[_selectedIndex].content(context),

      bottomNavigationBar: isDesktop
          ? null
          : NavigationBar(
              selectedIndex: _mobileBottomTabs.indexOf(
                navItems[_selectedIndex].title,
              ).clamp(0, _mobileBottomTabs.length - 1),
              onDestinationSelected: (tabIndex) {
                _selectByTitle(navItems, _mobileBottomTabs[tabIndex]);
              },
              destinations: const [
                NavigationDestination(
                  icon: Icon(Icons.dashboard_outlined),
                  label: "Dashboard",
                ),
                NavigationDestination(
                  icon: Icon(Icons.inventory_2_outlined),
                  label: "Stock",
                ),
                NavigationDestination(
                  icon: Icon(Icons.menu_book_outlined),
                  label: "Recipes",
                ),
              ],
            ),
    );
  }
}

/// Persistent left sidebar shown on desktop/tablet widths - a logo/user
/// header, then the full nav list (every admin destination gets its own
/// entry, per the current design direction).
class _Sidebar extends StatelessWidget {
  final List<_AdminNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const _Sidebar({
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: 260,
      color: theme.scaffoldBackgroundColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: LinearGradient(
                      colors: [
                        theme.colorScheme.primary,
                        theme.colorScheme.primary.withOpacity(0.75),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Icon(
                    Icons.restaurant,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        UserSession.username ?? "Admin",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        UserSession.restaurantName ?? "",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
              itemCount: items.length,
              itemBuilder: (context, index) {
                final item = items[index];
                final selected = index == selectedIndex;

                return Padding(
                  padding: const EdgeInsets.only(bottom: 4),
                  child: Material(
                    color: selected
                        ? theme.colorScheme.primary
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                    child: InkWell(
                      borderRadius: BorderRadius.circular(12),
                      onTap: () => onSelect(index),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 12,
                        ),
                        child: Row(
                          children: [
                            Icon(
                              item.icon,
                              size: 20,
                              color: selected
                                  ? Colors.white
                                  : theme.colorScheme.onSurfaceVariant,
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Text(
                                item.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  color: selected
                                      ? Colors.white
                                      : theme.colorScheme.onSurface,
                                  fontWeight: selected
                                      ? FontWeight.w600
                                      : FontWeight.normal,
                                ),
                              ),
                            ),
                          ],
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
}

/// Same sidebar as [_Sidebar] (header, item styling, active highlight -
/// all identical), but items are visually grouped into labeled sections
/// (see [_kAdminSectionOrder]) instead of one flat list, so a specific
/// destination is faster to scan for as the nav list grows. Selected via
/// [_useGroupedAdminLayout] - [_Sidebar] itself is untouched, so flipping
/// that switch back reverts to the original flat sidebar exactly.
class _GroupedSidebar extends StatelessWidget {
  final List<_AdminNavItem> items;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  const _GroupedSidebar({
    required this.items,
    required this.selectedIndex,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      width: 260,
      color: theme.scaffoldBackgroundColor,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(12),
                    gradient: LinearGradient(
                      colors: [
                        theme.colorScheme.primary,
                        theme.colorScheme.primary.withOpacity(0.75),
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                  ),
                  child: const Icon(
                    Icons.restaurant,
                    color: Colors.white,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        UserSession.username ?? "Admin",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        UserSession.restaurantName ?? "",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),

          const Divider(height: 1),

          Expanded(
            child: ListView(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 12),
              children: _buildGroupedChildren(context, theme),
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _buildGroupedChildren(BuildContext context, ThemeData theme) {
    final children = <Widget>[];

    // Overview (section == null) always comes first, unlabeled.
    final overviewIndex = items.indexWhere((item) => item.section == null);
    if (overviewIndex != -1) {
      children.add(_buildTile(theme, items[overviewIndex], overviewIndex));
    }

    for (final section in _kAdminSectionOrder) {
      final sectionEntries = <MapEntry<int, _AdminNavItem>>[
        for (int i = 0; i < items.length; i++)
          if (items[i].section == section) MapEntry(i, items[i]),
      ];

      if (sectionEntries.isEmpty) continue;

      children.add(
        Padding(
          padding: const EdgeInsets.fromLTRB(14, 16, 14, 6),
          child: Text(
            section.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              color: theme.colorScheme.onSurfaceVariant,
              fontWeight: FontWeight.bold,
              letterSpacing: 0.8,
            ),
          ),
        ),
      );

      for (final entry in sectionEntries) {
        children.add(_buildTile(theme, entry.value, entry.key));
      }
    }

    return children;
  }

  Widget _buildTile(ThemeData theme, _AdminNavItem item, int index) {
    final selected = index == selectedIndex;

    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Material(
        color: selected ? theme.colorScheme.primary : Colors.transparent,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => onSelect(index),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 14,
              vertical: 12,
            ),
            child: Row(
              children: [
                Icon(
                  item.icon,
                  size: 20,
                  color: selected
                      ? Colors.white
                      : theme.colorScheme.onSurfaceVariant,
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    item.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: selected ? Colors.white : theme.colorScheme.onSurface,
                      fontWeight: selected ? FontWeight.w600 : FontWeight.normal,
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

/// The default "Overview" content - the old welcome banner plus a tile
/// grid covering every admin destination (kept so nothing is harder to
/// reach on mobile, where the bottom nav only has 3 shortcuts).
class _OverviewPane extends StatelessWidget {
  final ValueChanged<String> onSelect;

  const _OverviewPane({required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final width = MediaQuery.of(context).size.width;

    int crossAxisCount;

    if (width >= 1400) {
      crossAxisCount = 4;
    } else if (width >= 1000) {
      crossAxisCount = 3;
    } else if (width >= 700) {
      crossAxisCount = 2;
    } else {
      crossAxisCount = 1;
    }

    // Re-declared here (rather than reused from the parent) so this pane
    // stays a self-contained widget - the tap targets just need a title to
    // hand back to the parent's _selectByTitle.
    final tiles = <Map<String, dynamic>>[
      {
        "title": "Stock Management",
        "subtitle": "View finished goods & manage stock",
        "icon": Icons.inventory_2_outlined,
      },
      {
        "title": "Recipe Editor",
        "subtitle": "Assign raw materials to menu items",
        "icon": Icons.menu_book_outlined,
      },
      {
        "title": "Manage Restaurant",
        "subtitle": "Edit your restaurant's profile details",
        "icon": Icons.storefront_outlined,
      },
      {
        "title": "Add Menu Item",
        "subtitle": "Create new food & drink items",
        "icon": Icons.add_box_outlined,
      },
      {
        "title": "View / Edit Menu",
        "subtitle": "Manage existing menu items",
        "icon": Icons.restaurant_outlined,
      },
      {
        "title": "Edit Item Position",
        "subtitle": "Organize menu display order",
        "icon": Icons.reorder_outlined,
      },
      {
        "title": "Add Category",
        "subtitle": "Create food categories",
        "icon": Icons.category_outlined,
      },
      {
        "title": "Create User",
        "subtitle": "Add waiter, cashier or chef",
        "icon": Icons.person_add_alt_1_outlined,
      },
      {
        "title": "Manage Staff",
        "subtitle": "View and manage employees",
        "icon": Icons.groups_outlined,
      },
      {
        "title": "Bill Summary",
        "subtitle": "View bills, filterable by cashier",
        "icon": Icons.receipt_long_outlined,
      },
      {
        "title": "Item Summary",
        "subtitle": "View item-wise sales totals",
        "icon": Icons.bar_chart_outlined,
      },
      {
        "title": "Invoice Styling",
        "subtitle": "Customize invoice appearance",
        "icon": Icons.palette_outlined,
      },
    ];

    return Scaffold(
      appBar: const CommonAppBar(title: "Admin Dashboard"),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24),
                gradient: LinearGradient(
                  colors: [
                    theme.colorScheme.primary,
                    theme.colorScheme.primary.withOpacity(0.75),
                  ],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.restaurant_menu,
                    color: Colors.white,
                    size: 40,
                  ),
                  const SizedBox(height: 16),
                  Text(
                    "Restaurant Admin Panel",
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "Manage menu items, categories and restaurant operations.",
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),

            Text(
              "Management Options",
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),

            const SizedBox(height: 20),

            Expanded(
              child: GridView.count(
                crossAxisCount: crossAxisCount,
                crossAxisSpacing: 18,
                mainAxisSpacing: 18,
                childAspectRatio: width >= 700 ? 1.4 : 1.6,
                children: tiles.map((tile) {
                  return AdminCard(
                    title: tile["title"],
                    subtitle: tile["subtitle"],
                    icon: tile["icon"],
                    onTap: () => onSelect(tile["title"]),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Same content as [_OverviewPane] (welcome banner + tap-to-navigate
/// tiles, same [AdminCard] appearance), but tiles are split into labeled
/// sections (see [_kAdminSectionOrder]) instead of one flat grid under a
/// single "Management Options" heading. Tiles are derived directly from
/// [items] (the same list driving the sidebar) rather than a second
/// hardcoded list, so this can never drift out of sync with the nav.
/// Selected via [_useGroupedAdminLayout] - [_OverviewPane] itself is
/// untouched, so flipping that switch back reverts to the original flat
/// grid exactly.
class _GroupedOverviewPane extends StatelessWidget {
  final List<_AdminNavItem> items;
  final ValueChanged<String> onSelect;

  const _GroupedOverviewPane({required this.items, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final width = MediaQuery.of(context).size.width;

    int crossAxisCount;

    if (width >= 1400) {
      crossAxisCount = 4;
    } else if (width >= 1000) {
      crossAxisCount = 3;
    } else if (width >= 700) {
      crossAxisCount = 2;
    } else {
      crossAxisCount = 1;
    }

    return Scaffold(
      appBar: const CommonAppBar(title: "Admin Dashboard"),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(24),
                  gradient: LinearGradient(
                    colors: [
                      theme.colorScheme.primary,
                      theme.colorScheme.primary.withOpacity(0.75),
                    ],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.restaurant_menu,
                      color: Colors.white,
                      size: 40,
                    ),
                    const SizedBox(height: 16),
                    Text(
                      "Restaurant Admin Panel",
                      style: theme.textTheme.headlineSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      "Manage menu items, categories and restaurant operations.",
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withOpacity(0.9),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 30),

              for (final section in _kAdminSectionOrder)
                ..._buildSection(theme, section, crossAxisCount, width),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildSection(
    ThemeData theme,
    String section,
    int crossAxisCount,
    double width,
  ) {
    final sectionItems =
        items.where((item) => item.section == section).toList();

    if (sectionItems.isEmpty) return [];

    return [
      Text(
        section,
        style: theme.textTheme.titleLarge?.copyWith(
          fontWeight: FontWeight.bold,
        ),
      ),
      const SizedBox(height: 16),
      GridView.count(
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 18,
        mainAxisSpacing: 18,
        childAspectRatio: width >= 700 ? 1.4 : 1.6,
        children: sectionItems.map((item) {
          return AdminCard(
            title: item.title,
            subtitle: item.subtitle,
            icon: item.icon,
            onTap: () => onSelect(item.title),
          );
        }).toList(),
      ),
      const SizedBox(height: 28),
    ];
  }
}
