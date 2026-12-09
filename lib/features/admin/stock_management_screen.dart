import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';

import '../../common_app_bar.dart';
import '../../globalFunctions.dart';
import '../../services/menu_service.dart';

/// Stock Management: a ledger of every stock-affecting transaction for
/// Raw Material items - Purchase (stock added by staff) and RawMaterial
/// (consumed automatically when a recipe'd Finished Goods item is sold).
/// Typing in the search bar suggests matching raw materials as you go
/// (same pattern as the Recipe Editor's ingredient search); picking one -
/// or pressing Enter to resolve the typed name - opens the Add Stock
/// dialog. The transaction list is keyboard-navigable (Up/Down arrows),
/// always keeps one row focused, and a bottom bar shows that row's raw
/// material's current available stock.
class StockManagementScreen extends StatefulWidget {
  const StockManagementScreen({super.key});

  @override
  State<StockManagementScreen> createState() => _StockManagementScreenState();
}

class _StockManagementScreenState extends State<StockManagementScreen> {
  final MenuService _menuService = MenuService();

  List<Map<String, dynamic>> ledger = [];
  bool isLoading = true;

  // All | Received | Used - client-side filter over the already-loaded
  // ledger (no need to re-fetch for this).
  String statusFilter = "All";

  List<Map<String, dynamic>> get filteredLedger {
    if (statusFilter == "Received") {
      return ledger.where((row) => row["DocType"] == "Purchase").toList();
    }
    if (statusFilter == "Used") {
      return ledger.where((row) => row["DocType"] == "RawMaterial").toList();
    }
    return ledger;
  }

  int? focusedIndex;
  final FocusNode _listFocusNode = FocusNode();

  final searchController = TextEditingController();
  Timer? _searchDebounce;
  List<Map<String, dynamic>> searchResults = [];
  bool isSearching = false;

  @override
  void initState() {
    super.initState();
    _loadLedger();
  }

  @override
  void dispose() {
    searchController.dispose();
    _searchDebounce?.cancel();
    _listFocusNode.dispose();
    super.dispose();
  }

  Future<void> _loadLedger() async {
    setState(() => isLoading = true);

    final response = await _menuService.getStockLedger();

    if (!mounted) return;

    if (response["status"] == true) {
      ledger = List<Map<String, dynamic>>.from(response["data"] ?? []);
    }

    setState(() {
      isLoading = false;
      // Always keep the top row focused once the ledger (re)loads.
      focusedIndex = filteredLedger.isEmpty ? null : 0;
    });
  }

  void _onFilterChanged(String value) {
    setState(() {
      statusFilter = value;
      focusedIndex = filteredLedger.isEmpty ? null : 0;
    });
  }

  /// Debounced type-ahead search, same 300ms pattern as the Recipe
  /// Editor's ingredient search.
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

      final response = await _menuService.getRawMaterialsStock(search: value);

      if (!mounted) return;

      setState(() {
        searchResults = response["status"] == true
            ? List<Map<String, dynamic>>.from(response["data"] ?? [])
            : [];
        isSearching = false;
      });
    });
  }

  void _onSuggestionSelected(Map<String, dynamic> item) {
    searchController.clear();
    setState(() => searchResults = []);
    _openAddStockDialog(item);
  }

  /// Enter-key fallback: resolve the typed name to a Raw Material item,
  /// then open the Add Stock dialog for it (used when the admin types a
  /// full name and presses Enter instead of picking a suggestion).
  Future<void> _onSearchSubmitted(String value) async {
    final query = value.trim();

    if (query.isEmpty) {
      return;
    }

    _searchDebounce?.cancel();
    setState(() => isSearching = true);

    final response = await _menuService.getRawMaterialsStock(search: query);

    if (!mounted) return;

    setState(() {
      isSearching = false;
      searchResults = [];
    });

    if (response["status"] != true) {
      globalFunctions.showAlertDialog(
        context,
        "Error",
        response["message"]?.toString() ?? "Search failed",
        "OK",
      );
      return;
    }

    final matches = List<Map<String, dynamic>>.from(response["data"] ?? []);

    if (matches.isEmpty) {
      globalFunctions.showAlertDialog(
        context,
        "Not Found",
        "No raw material matches \"$query\"",
        "OK",
      );
      return;
    }

    if (matches.length == 1) {
      _openAddStockDialog(matches.first);
      return;
    }

    // Multiple matches - let the user pick which one before opening the
    // Add Stock dialog.
    final selected = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text("Select Item"),
        children: [
          for (final item in matches)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, item),
              child: Text(item["itemName"] ?? ""),
            ),
        ],
      ),
    );

    if (selected != null) {
      _openAddStockDialog(selected);
    }
  }

  Future<void> _openAddStockDialog(Map<String, dynamic> item) async {
    final added = await showDialog<bool>(
      context: context,
      builder: (context) => _AddStockDialog(item: item),
    );

    if (added == true) {
      searchController.clear();
      _loadLedger();
    }
  }

  KeyEventResult _handleKey(FocusNode node, KeyEvent event) {
    final rows = filteredLedger;

    if (event is! KeyDownEvent || rows.isEmpty) {
      return KeyEventResult.ignored;
    }

    if (event.logicalKey == LogicalKeyboardKey.arrowDown) {
      setState(() {
        focusedIndex = ((focusedIndex ?? -1) + 1).clamp(0, rows.length - 1);
      });
      return KeyEventResult.handled;
    }

    if (event.logicalKey == LogicalKeyboardKey.arrowUp) {
      setState(() {
        focusedIndex = ((focusedIndex ?? 1) - 1).clamp(0, rows.length - 1);
      });
      return KeyEventResult.handled;
    }

    if (event.logicalKey == LogicalKeyboardKey.enter ||
        event.logicalKey == LogicalKeyboardKey.numpadEnter) {
      final index = focusedIndex;
      if (index != null && index < rows.length) {
        _openAddStockDialog(rows[index]);
      }
      return KeyEventResult.handled;
    }

    return KeyEventResult.ignored;
  }

  static const List<int> _columnFlex = [1, 2, 3, 2, 2];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final rows = filteredLedger;
    final isDesktop = MediaQuery.of(context).size.width >= 900;

    final focusedRow = focusedIndex != null && focusedIndex! < rows.length
        ? rows[focusedIndex!]
        : null;

    return Scaffold(
      appBar: CommonAppBar(
        title: "Stock Ledger",
        actions: isDesktop
            ? [
                IconButton(
                  icon: const Icon(Icons.refresh),
                  tooltip: "Refresh",
                  onPressed: isLoading ? null : _loadLedger,
                ),
              ]
            : null,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    "Purchase and consumption history for raw materials",
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: theme.colorScheme.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _buildSearchField(),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: isDesktop
                ? _buildDesktopLedgerBox(theme, rows)
                : _buildMobileLedgerList(theme, rows),
          ),
          if (focusedRow != null) _buildAvailableStockBar(focusedRow),
        ],
      ),
    );
  }

  Widget _buildLedgerListView(List<Map<String, dynamic>> rows) {
    return ListView.separated(
      itemCount: rows.length,
      separatorBuilder: (_, __) => const Divider(height: 1),
      itemBuilder: (context, index) => _buildLedgerRow(rows[index], index),
    );
  }

  /// Desktop: the boxed, column-headered table - unchanged from before.
  Widget _buildDesktopLedgerBox(
    ThemeData theme,
    List<Map<String, dynamic>> rows,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          color: theme.colorScheme.primary.withOpacity(0.03),
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 14, 16, 10),
              child: Row(
                children: [
                  Text(
                    "Recent Transactions",
                    style: theme.textTheme.titleSmall
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  _buildFilterButton(theme),
                ],
              ),
            ),
            _buildColumnHeader(theme),
            const Divider(height: 1),
            Expanded(
              child: isLoading
                  ? const Center(child: CircularProgressIndicator())
                  : rows.isEmpty
                      ? const Center(
                          child: Text("No stock transactions yet"),
                        )
                      : Focus(
                          focusNode: _listFocusNode,
                          autofocus: true,
                          onKeyEvent: _handleKey,
                          child: _buildLedgerListView(rows),
                        ),
            ),
          ],
        ),
      ),
    );
  }

  /// Mobile: the boxed table doesn't fit well at phone widths (5 flexed
  /// columns get cramped) - instead, a plain "Recent Transactions" / Filter
  /// header sits directly on the page, and each transaction is its own
  /// card (colored left accent, status pill, item name, date, and the
  /// quantity change all on their own lines) - easier to scan and to tap.
  Widget _buildMobileLedgerList(
    ThemeData theme,
    List<Map<String, dynamic>> rows,
  ) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                "Recent Transactions",
                style: theme.textTheme.titleSmall
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
              const Spacer(),
              _buildFilterButton(theme),
            ],
          ),
          const SizedBox(height: 12),
          Expanded(
            child: isLoading
                ? const Center(child: CircularProgressIndicator())
                : rows.isEmpty
                    ? const Center(
                        child: Text("No stock transactions yet"),
                      )
                    : Focus(
                        focusNode: _listFocusNode,
                        autofocus: true,
                        onKeyEvent: _handleKey,
                        child: RefreshIndicator(
                          onRefresh: _loadLedger,
                          child: ListView.builder(
                            itemCount: rows.length,
                            itemBuilder: (context, index) =>
                                _buildMobileLedgerCard(rows[index], index),
                          ),
                        ),
                      ),
          ),
        ],
      ),
    );
  }

  Widget _buildMobileLedgerCard(Map<String, dynamic> row, int index) {
    final theme = Theme.of(context);

    final isPurchase = row["DocType"] == "Purchase";
    final quantity = double.tryParse(row["quantity"]?.toString() ?? "") ?? 0;
    final unit = _unitAbbrev((row["stockUnit"] ?? "").toString());
    final accent = isPurchase ? Colors.green : Colors.orange;

    final dateTime = DateTime.tryParse(row["DateTime"]?.toString() ?? "");
    final dateLabel = dateTime != null
        ? DateFormat("dd MMM yyyy, hh:mm a").format(dateTime)
        : "";

    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: theme.cardColor,
        elevation: 1,
        shadowColor: Colors.black.withOpacity(0.08),
        borderRadius: BorderRadius.circular(14),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: () => setState(() => focusedIndex = index),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(14),
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Container(width: 4, color: accent),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                "#${row["itemId"]}",
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.onSurfaceVariant,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(width: 8),
                              _buildStatusPill(isPurchase),
                              const Spacer(),
                              Text(
                                "${isPurchase ? "+" : "-"}${quantity.toStringAsFixed(quantity == quantity.roundToDouble() ? 0 : 2)} $unit",
                                style: theme.textTheme.titleSmall?.copyWith(
                                  fontWeight: FontWeight.bold,
                                  color: isPurchase
                                      ? Colors.green[800]
                                      : Colors.orange[800],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 8),
                          Text(
                            (row["itemName"] ?? "").toString().toUpperCase(),
                            style: theme.textTheme.titleMedium
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            dateLabel,
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildStatusPill(bool isPurchase) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: (isPurchase ? Colors.green : Colors.orange).withOpacity(0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isPurchase ? Icons.arrow_downward : Icons.arrow_upward,
            size: 13,
            color: isPurchase ? Colors.green[800] : Colors.orange[800],
          ),
          const SizedBox(width: 4),
          Text(
            isPurchase ? "Received" : "Used",
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.bold,
              color: isPurchase ? Colors.green[800] : Colors.orange[800],
            ),
          ),
        ],
      ),
    );
  }

  /// Short display form of a stock unit for the ledger's quantity-change
  /// text (e.g. "5 Pcs") - the full unit name is still what's stored and
  /// shown in the Add Stock dialog / Available Stock bar.
  String _unitAbbrev(String unit) {
    switch (unit) {
      case "Pieces":
        return "Pcs";
      case "Grams":
        return "g";
      case "Kilograms":
        return "kg";
      case "Millilitres":
        return "ml";
      case "Litres":
        return "L";
      default:
        return unit;
    }
  }

  Widget _buildFilterButton(ThemeData theme) {
    return PopupMenuButton<String>(
      initialValue: statusFilter,
      onSelected: _onFilterChanged,
      itemBuilder: (context) => const [
        PopupMenuItem(value: "All", child: Text("All")),
        PopupMenuItem(value: "Received", child: Text("Received")),
        PopupMenuItem(value: "Used", child: Text("Used")),
      ],
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            statusFilter == "All" ? "FILTER" : statusFilter.toUpperCase(),
            style: theme.textTheme.labelSmall?.copyWith(
              fontWeight: FontWeight.bold,
              color: theme.colorScheme.primary,
              letterSpacing: 0.5,
            ),
          ),
          const SizedBox(width: 4),
          Icon(
            Icons.filter_list,
            size: 16,
            color: theme.colorScheme.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildColumnHeader(ThemeData theme) {
    final style = theme.textTheme.labelSmall?.copyWith(
      fontWeight: FontWeight.bold,
      color: theme.colorScheme.onSurfaceVariant,
      letterSpacing: 0.5,
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          Expanded(flex: _columnFlex[0], child: Text("ID", style: style)),
          Expanded(
              flex: _columnFlex[1], child: Text("STATUS", style: style)),
          Expanded(
              flex: _columnFlex[2], child: Text("ITEM NAME", style: style)),
          Expanded(
              flex: _columnFlex[3],
              child: Text("DATE & TIME", style: style)),
          Expanded(
            flex: _columnFlex[4],
            child: Text(
              "QUANTITY CHANGE",
              textAlign: TextAlign.right,
              style: style,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: searchController,
          onChanged: _onSearchChanged,
          onSubmitted: _onSearchSubmitted,
          textInputAction: TextInputAction.search,
          decoration: InputDecoration(
            hintText: "Search raw material and press Enter to add stock...",
            prefixIcon: const Icon(Icons.search),
            suffixIcon: isSearching
                ? const Padding(
                    padding: EdgeInsets.all(12),
                    child: SizedBox(
                      width: 16,
                      height: 16,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  )
                : searchController.text.isEmpty
                    ? null
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          searchController.clear();
                          setState(() => searchResults = []);
                        },
                      ),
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
            constraints: const BoxConstraints(maxHeight: 260),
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
                  onTap: () => _onSuggestionSelected(result),
                );
              },
            ),
          ),
      ],
    );
  }

  Widget _buildLedgerRow(Map<String, dynamic> row, int index) {
    final theme = Theme.of(context);

    final isPurchase = row["DocType"] == "Purchase";
    final quantity = double.tryParse(row["quantity"]?.toString() ?? "") ?? 0;
    final unit = (row["stockUnit"] ?? "").toString();
    final isFocused = focusedIndex == index;

    final dateTime = DateTime.tryParse(row["DateTime"]?.toString() ?? "");
    final dateLabel = dateTime != null
        ? DateFormat("dd MMM yyyy, hh:mm a").format(dateTime)
        : "";

    return Material(
      color: isFocused
          ? theme.colorScheme.primary.withOpacity(0.08)
          : Colors.transparent,
      child: InkWell(
        hoverColor: theme.colorScheme.primary.withOpacity(0.05),
        onTap: () => setState(() => focusedIndex = index),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                flex: _columnFlex[0],
                child: Text(
                  (row["itemId"] ?? "").toString(),
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Expanded(
                flex: _columnFlex[1],
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: _buildStatusPill(isPurchase),
                ),
              ),
              Expanded(
                flex: _columnFlex[2],
                child: Text(
                  row["itemName"] ?? "",
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ),
              Expanded(
                flex: _columnFlex[3],
                child: Text(
                  dateLabel,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              Expanded(
                flex: _columnFlex[4],
                child: Text(
                  "${isPurchase ? "+" : "-"}${quantity.toStringAsFixed(quantity == quantity.roundToDouble() ? 0 : 2)} $unit",
                  textAlign: TextAlign.right,
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                    color:
                        isPurchase ? Colors.green[800] : Colors.orange[800],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildAvailableStockBar(Map<String, dynamic> focusedRow) {
    final theme = Theme.of(context);

    final unit = (focusedRow["stockUnit"] ?? "").toString();
    final currentStock =
        double.tryParse(focusedRow["currentStock"]?.toString() ?? "") ?? 0;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withOpacity(0.06),
        border: Border(top: BorderSide(color: theme.dividerColor)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(
              Icons.inventory_2_outlined,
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
                  "Available Stock",
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  (focusedRow["itemName"] ?? "").toString().toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleSmall
                      ?.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              color: theme.colorScheme.primary,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              "${currentStock.toStringAsFixed(currentStock == currentStock.roundToDouble() ? 0 : 2)} $unit",
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Add Stock dialog - item name at the top, a quantity field, and a
/// confirm button that records the purchase via [MenuService.addStockPurchase].
class _AddStockDialog extends StatefulWidget {
  final Map<String, dynamic> item;

  const _AddStockDialog({required this.item});

  @override
  State<_AddStockDialog> createState() => _AddStockDialogState();
}

class _AddStockDialogState extends State<_AddStockDialog> {
  final MenuService _menuService = MenuService();
  final quantityController = TextEditingController();
  bool isSaving = false;

  @override
  void initState() {
    super.initState();
    // Repaints the "New Total" preview as the admin types.
    quantityController.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    quantityController.dispose();
    super.dispose();
  }

  IconData get _icon {
    switch (widget.item["stockUnit"]) {
      case "Litres":
      case "Millilitres":
        return Icons.water_drop_outlined;
      case "Kilograms":
      case "Grams":
        return Icons.scale_outlined;
      default:
        return Icons.inventory_2_outlined;
    }
  }

  String _fmt(double value) =>
      value.toStringAsFixed(value == value.roundToDouble() ? 0 : 2);

  Future<void> _confirm() async {
    final quantity = double.tryParse(quantityController.text.trim());

    if (quantity == null || quantity <= 0) {
      globalFunctions.showAlertDialog(
        context,
        "Error",
        "Enter a valid quantity",
        "OK",
      );
      return;
    }

    setState(() => isSaving = true);

    final response = await _menuService.addStockPurchase(
      itemId: widget.item["itemId"],
      quantity: quantity,
    );

    if (!mounted) return;

    setState(() => isSaving = false);

    if (response["status"] == true) {
      Navigator.pop(context, true);
    } else {
      globalFunctions.showAlertDialog(
        context,
        "Error",
        response["message"]?.toString() ?? "Failed to add stock",
        "OK",
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final unit = (widget.item["stockUnit"] ?? "").toString();
    final currentStock =
        double.tryParse(widget.item["currentStock"]?.toString() ?? "") ?? 0;
    final enteredQty = double.tryParse(quantityController.text.trim()) ?? 0;
    final newTotal = currentStock + enteredQty;

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 420),
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(
                    "Add Stock",
                    style: theme.textTheme.titleLarge
                        ?.copyWith(fontWeight: FontWeight.bold),
                  ),
                  const Spacer(),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: isSaving ? null : () => Navigator.pop(context),
                    visualDensity: VisualDensity.compact,
                  ),
                ],
              ),
              const Divider(height: 24),

              // 🏷 ITEM INFO CARD
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 20,
                      backgroundColor: theme.colorScheme.primary,
                      child: Icon(_icon, color: Colors.white, size: 20),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        widget.item["itemName"] ?? "",
                        style: theme.textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              Text(
                "Quantity to Add",
                style: theme.textTheme.bodyMedium
                    ?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),

              // 🔢 QUANTITY INPUT
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.06),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: quantityController,
                        autofocus: true,
                        keyboardType: const TextInputType.numberWithOptions(
                          decimal: true,
                        ),
                        style: theme.textTheme.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                        decoration: const InputDecoration(
                          isDense: true,
                          border: InputBorder.none,
                          contentPadding: EdgeInsets.symmetric(vertical: 18),
                        ),
                        onSubmitted: (_) => isSaving ? null : _confirm(),
                      ),
                    ),
                    if (unit.isNotEmpty)
                      Text(
                        unit,
                        style: theme.textTheme.headlineSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // ℹ CURRENT / NEW TOTAL - stacked (not side-by-side) so
              // neither line ever collides with the other on a narrow
              // phone-width dialog.
              Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    size: 14,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      "Current stock: ${_fmt(currentStock)} $unit",
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
              if (enteredQty > 0) ...[
                const SizedBox(height: 4),
                Padding(
                  padding: const EdgeInsets.only(left: 18),
                  child: Text(
                    "New Total: ${_fmt(newTotal)} $unit",
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: theme.colorScheme.primary,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],

              const SizedBox(height: 24),

              // 🔘 ACTIONS
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  TextButton(
                    onPressed:
                        isSaving ? null : () => Navigator.pop(context),
                    child: const Text("Cancel"),
                  ),
                  const SizedBox(width: 8),
                  FilledButton.icon(
                    onPressed: isSaving ? null : _confirm,
                    icon: isSaving
                        ? const SizedBox(
                            width: 16,
                            height: 16,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Icon(Icons.add, size: 18),
                    label: const Text("Add Stock"),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
