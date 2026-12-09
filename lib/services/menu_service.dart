import 'package:dio/dio.dart';

import '../core/network/api_client.dart';

class MenuService {
  final _dio = ApiClient.dio;

  // In-memory only (cleared on app restart) - lets a screen reopened a
  // moment after it was last shown display instantly instead of blocking
  // on a fresh network round trip. A background request still always runs
  // and always wins, so nothing stale is ever left on screen for longer
  // than that request takes.
  static const Duration _cacheFreshness = Duration(seconds: 45);

  static final Map<int, List<Map<String, dynamic>>> _menuCache = {};
  static final Map<int, DateTime> _menuCacheTime = {};

  static final Map<int, Map<String, dynamic>> _menuPageCache = {};
  static final Map<int, DateTime> _menuPageCacheTime = {};

  /// Cached full menu for [restaurantId] (as returned by [getMenu]), if
  /// fetched within the last [_cacheFreshness] - null when there's nothing
  /// cached yet or it's gone stale, in which case the caller should fall
  /// back to its normal loading-spinner flow.
  List<Map<String, dynamic>>? getCachedMenu(int restaurantId) {
    final fetchedAt = _menuCacheTime[restaurantId];

    if (fetchedAt == null ||
        DateTime.now().difference(fetchedAt) > _cacheFreshness) {
      return null;
    }

    return _menuCache[restaurantId];
  }

  /// Cached default (unfiltered, first-page) result for [restaurantId], as
  /// returned by [getMenuPage] - mirrors [getCachedMenu] for the admin's
  /// paginated menu list. Only the plain "just opened the screen" query is
  /// ever cached (see [getMenuPage]), so a search/filtered load always
  /// goes straight to the network as before.
  Map<String, dynamic>? getCachedMenuPage(int restaurantId) {
    final fetchedAt = _menuPageCacheTime[restaurantId];

    if (fetchedAt == null ||
        DateTime.now().difference(fetchedAt) > _cacheFreshness) {
      return null;
    }

    return _menuPageCache[restaurantId];
  }

  Future<List<Map<String, dynamic>>> getMenu({
    required int restaurantId,
  }) async {

    try {

      final response = await _dio.post(

        "get_menu.php",

        data: {

          "restaurantId": restaurantId,

          // Ordering screens only ever show Finished Goods - Raw
          // Material items are stock-only and never orderable.
          "itemType": "F",

        },

      );

      if (response.data["status"] == true) {

        final items = List<Map<String, dynamic>>.from(

          response.data["data"],

        );

        _menuCache[restaurantId] = items;
        _menuCacheTime[restaurantId] = DateTime.now();

        return items;

      }

      return [];

    } catch (e) {

      return [];

    }

  }

  /// Paginated menu fetch for the admin menu list. Returns the page's
  /// items alongside the total item count. Unlike [getMenu], this is not
  /// used by the waiter/customer ordering screens, which need the full
  /// menu in one call.
  Future<Map<String, dynamic>> getMenuPage({
    required int restaurantId,
    required int page,
    required int pageSize,
    String? search,
    int? categoryId,
    // 'F' (Finished Goods) or 'R' (Raw Material) - omitted entirely shows
    // both types, which is what the admin's general View/Edit Menu list
    // wants. Stock Management passes 'F'; the Recipe Editor's raw-material
    // search passes 'R'.
    String? itemType,
  }) async {

    try {

      final response = await _dio.post(

        "get_menu.php",

        data: {

          "restaurantId": restaurantId,

          "page": page,

          "pageSize": pageSize,

          if (search != null && search.trim().isNotEmpty)
            "search": search.trim(),

          if (categoryId != null) "categoryId": categoryId,

          if (itemType != null) "itemType": itemType,

        },

      );

      final result = Map<String, dynamic>.from(response.data);

      // Only cache the plain "just opened the screen" query - a search or
      // filtered/paged request isn't "the menu" for caching purposes and
      // always goes straight to the network.
      final bool isDefaultQuery = page == 1 &&
          (search == null || search.trim().isEmpty) &&
          categoryId == null &&
          itemType == null;

      if (isDefaultQuery && result["status"] == true) {
        _menuPageCache[restaurantId] = result;
        _menuPageCacheTime[restaurantId] = DateTime.now();
      }

      return result;

    } catch (e) {

      return {

        "status": false,

        "message": e.toString(),

      };
    }
  }

  /// [formData] is the multipart form (fields + optional image) built by
  /// the caller - only the HTTP call itself is centralized here.
  Future<Map<String, dynamic>> addMenuItem(FormData formData) async {
    final response = await _dio.post(
      "add_menu_item.php",
      data: formData,
      options: Options(contentType: "multipart/form-data"),
    );

    return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> updateMenuItem(FormData formData) async {
    final response = await _dio.post(
      "update_menu_item.php",
      data: formData,
      options: Options(contentType: "multipart/form-data"),
    );

    return Map<String, dynamic>.from(response.data);
  }

  /// Fetches one Finished Goods item's recipe - the item's own details
  /// (name/image/category) plus its current list of raw-material rows.
  Future<Map<String, dynamic>> getMenuItemIngredients(int itemId) async {
    final response = await _dio.get(
      "get_menu_item_ingredients.php",
      queryParameters: {"itemId": itemId},
    );

    return Map<String, dynamic>.from(response.data);
  }

  /// Replaces the full ingredient list for [itemId] with [ingredients]
  /// (each a `{"rawItemId": int, "quantity": num, "unit": String}` map).
  Future<Map<String, dynamic>> saveMenuItemIngredients({
    required int itemId,
    required List<Map<String, dynamic>> ingredients,
  }) async {
    final response = await _dio.post(
      "save_menu_item_ingredients.php",
      data: {
        "itemId": itemId,
        "ingredients": ingredients,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }

  /// Fetches Raw Material items and their tracked stock quantities for the
  /// Stock Management screen.
  Future<Map<String, dynamic>> getRawMaterialsStock({
    String? search,
    int? categoryId,
  }) async {
    final response = await _dio.post(
      "get_raw_materials_stock.php",
      data: {
        if (search != null && search.trim().isNotEmpty)
          "search": search.trim(),
        if (categoryId != null) "categoryId": categoryId,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }

  /// Bulk-updates raw material stock quantities. [items] is a list of
  /// `{"itemId": int, "currentStock": num}` maps.
  Future<Map<String, dynamic>> updateStock(
    List<Map<String, dynamic>> items,
  ) async {
    final response = await _dio.post(
      "update_stock.php",
      data: {"items": items},
    );

    return Map<String, dynamic>.from(response.data);
  }

  /// Fetches the stock transaction ledger - Purchase (stock added) and
  /// RawMaterial (consumed via a sale) rows, newest first.
  Future<Map<String, dynamic>> getStockLedger({
    String? search,
    int? itemId,
  }) async {
    final response = await _dio.post(
      "get_stock_ledger.php",
      data: {
        if (search != null && search.trim().isNotEmpty)
          "search": search.trim(),
        if (itemId != null) "itemId": itemId,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }

  /// Records a stock purchase (stock-in) for a raw material - adds
  /// [quantity] to its currentStock and logs a Purchase ledger row.
  Future<Map<String, dynamic>> addStockPurchase({
    required int itemId,
    required double quantity,
  }) async {
    final response = await _dio.post(
      "add_stock_purchase.php",
      data: {
        "itemId": itemId,
        "quantity": quantity,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }
}