import 'package:dio/dio.dart';

import '../core/network/api_client.dart';
import '../core/session/user_session.dart';

class TableService {
  final _dio = ApiClient.dio;

  /// Server's user-facing message from a failed (non-2xx) response, e.g. a
  /// 403 "This table is being served by X." from the table-ownership rule.
  String? _serverMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map && data["message"] != null) {
      return data["message"].toString();
    }
    return null;
  }

  Future<Map<String, dynamic>> getTables() async {
    final response = await _dio.post(
      "get_tables.php",
      data: {
        "restaurantId": UserSession.restaurantId,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }

  /// Tables available for the customer self-order flow (restaurantId is
  /// explicit rather than from UserSession, since customers aren't logged in).
  Future<Map<String, dynamic>> getAvailableTables(int restaurantId) async {
    final response = await _dio.post(
      "get_available_tables.php",
      data: {
        "restaurantId": restaurantId,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> checkRunningOrder({
    required int tableId,
    required String orderType,
  }) async {
    final response = await _dio.post(
      "check_running_order.php",
      data: {
        "tableId": tableId,
        "orderType": orderType,
        "restaurantId": UserSession.restaurantId,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> unlockTable(int tableId) async {
    try {
      final response = await _dio.post(
        "unlock_table.php",
        data: {
          "tableId": tableId,
          "restaurantId": UserSession.restaurantId,
        },
      );

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      return {
        "status": false,
        "message": _serverMessage(e) ?? "Could not unlock the table.",
      };
    }
  }

  Future<Map<String, dynamic>> markTableBilling(int tableId) async {
    try {
      final response = await _dio.post(
        "mark_table_billing.php",
        data: {
          "tableId": tableId,
          "restaurantId": UserSession.restaurantId,
        },
      );

      return Map<String, dynamic>.from(response.data);
    } on DioException catch (e) {
      // e.g. 403 table-ownership refusal, or "No active order on this table".
      return {
        "status": false,
        "message": _serverMessage(e) ?? "Could not send the table to billing.",
      };
    }
  }
}
