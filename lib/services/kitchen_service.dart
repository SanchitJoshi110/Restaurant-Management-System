import '../core/network/api_client.dart';
import '../core/session/user_session.dart';

class KitchenService {
  final _dio = ApiClient.dio;

  Future<Map<String, dynamic>> getKitchenTables() async {
    final response = await _dio.post(
      "get_kitchen_tables.php",
      data: {
        "restaurantId": UserSession.restaurantId,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> getUnavailableItems() async {
    final response = await _dio.get(
      "get_unavailable_items.php",
      queryParameters: {
        "restaurantId": UserSession.restaurantId,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }

  /// Finished-goods items that are still marked available but whose
  /// recipe needs more of some raw material than is currently in stock -
  /// distinct from the manually-marked unavailableItems list above.
  Future<Map<String, dynamic>> getLowStockItems() async {
    final response = await _dio.post(
      "get_low_stock_items.php",
      data: {
        "restaurantId": UserSession.restaurantId,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }

  /// Confirms a low-stock item is actually available despite the raw
  /// material shortfall (e.g. a stale stock entry) - suppresses it from
  /// getLowStockItems() until the stock situation actually changes.
  Future<Map<String, dynamic>> dismissLowStockItem(int itemId) async {
    final response = await _dio.post(
      "dismiss_low_stock_item.php",
      data: {
        "itemId": itemId,
        "restaurantId": UserSession.restaurantId,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }

  /// All menu items (with their current availability), not just the
  /// unavailable ones - used by the "manage availability" screen.
  Future<Map<String, dynamic>> getMenuAvailability() async {
    final response = await _dio.get(
      "get_menu_availability.php",
      queryParameters: {
        "restaurantId": UserSession.restaurantId,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }

  Future<void> updateMenuAvailability({
    required int itemId,
    required bool isAvailable,
  }) async {
    await _dio.post(
      "update_menu_availability.php",
      data: {
        "itemId": itemId,
        "isAvailable": isAvailable ? 1 : 0,
        "restaurantId": UserSession.restaurantId,
      },
    );
  }

  Future<Map<String, dynamic>> getOrderDetails({
    required bool isCounterOrder,
    required int orderId,
    required int tableId,
  }) async {
    final response = await _dio.get(
      "get_order_details.php",
      queryParameters: isCounterOrder
          ? {
        "orderId": orderId,
        "restaurantId": UserSession.restaurantId,
      }
          : {
        "tableId": tableId,
        "restaurantId": UserSession.restaurantId,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }

  Future<void> clearChefBadge({
    required bool isCounterOrder,
    required int orderId,
    required int tableId,
  }) async {
    await _dio.post(
      "clear_chef_badge.php",
      data: isCounterOrder
          ? {
        "orderId": orderId,
        "restaurantId": UserSession.restaurantId,
      }
          : {
        "tableId": tableId,
        "restaurantId": UserSession.restaurantId,
      },
    );
  }

  /// Clears a single order_items row's "new"/"+qty"/"-qty" badge for the
  /// chef, fired when the chef taps that specific item.
  Future<void> clearItemChefBadge(int orderItemId) async {
    await _dio.post(
      "clear_item_chef_badge.php",
      data: {
        "orderItemId": orderItemId,
        "restaurantId": UserSession.restaurantId,
      },
    );
  }

  Future<Map<String, dynamic>> updateKitchenStatus({
    required bool isCounterOrder,
    required int orderId,
    required int tableId,
    required String status,
  }) async {
    final response = await _dio.post(
      "update_kitchen_status.php",
      data: isCounterOrder
          ? {
        "orderId": orderId,
        "status": status,
        "restaurantId": UserSession.restaurantId,
      }
          : {
        "tableId": tableId,
        "status": status,
        "restaurantId": UserSession.restaurantId,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }
}
