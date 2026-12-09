import 'package:dio/dio.dart';
import 'package:flutter/cupertino.dart';
import '../core/network/api_client.dart';
import '../core/session/user_session.dart';

class OrderService {
  final _dio = ApiClient.dio;

  /// Pulls the server's user-facing "message" out of a failed (non-2xx)
  /// response, e.g. a 403 "This table is being served by X." from the table
  /// ownership rule. Dio throws on 4xx, so without this the caller would only
  /// see a raw Dio error string instead of the real reason.
  String? _serverMessage(DioException e) {
    final data = e.response?.data;
    if (data is Map && data["message"] != null) {
      return data["message"].toString();
    }
    return null;
  }

  /// The server now derives every line's price from the menu by itemId
  /// (fix C1 / RMS-001), so the app never sends a price - a client-sent
  /// price is no longer trusted and must not be relied on. We strip it from
  /// the payload here, in one place, for every order endpoint.
  List<Map<String, dynamic>> _withoutPrice(
    List<Map<String, dynamic>> items,
  ) {
    return items.map((item) {
      final copy = Map<String, dynamic>.from(item);
      copy.remove("price");
      return copy;
    }).toList();
  }

  Future<Map<String, dynamic>> createOrder({
    required int tableId,
    required int waiterId,
    required List<Map<String, dynamic>> items,
    required String instruction,
    required String orderType,
    required bool isCounterOrder,
    String? customerName,
    // String? customerPhone,
  }) async {
    try {
      final response = await _dio.post(
        "create_order.php",
        data: {
          "tableId": tableId,
          "waiterId": waiterId,
          "items": _withoutPrice(items),
          "instruction": instruction,
          "orderType" : orderType,
          "customerName": customerName,
          // "customerPhone": customerPhone,
          "is_counter_order": isCounterOrder,
          "restaurantId": UserSession.restaurantId,
        },
      );

      return response.data;
    } on DioException catch (e) {

      return {
        "status": false,
        "message": _serverMessage(e) ?? "Could not create the order.",
      };
    } catch (e) {

      debugPrint("Create Order Error: $e");

      return {
        "status": false,
        "message": e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> updateOrder({
    required int orderId,
    required List<Map<String, dynamic>> items,
    required String instruction,
  }) async {
    try {
      final response = await _dio.post(
        "update_order.php",
        data: {
          "orderId": orderId,
          "items": _withoutPrice(items),
          "instruction": instruction,
          "restaurantId": UserSession.restaurantId,
          "updatedBy": "waiter",
        },
      );

      return Map<String, dynamic>.from(response.data);

    } on DioException catch (e) {

      return {
        "status": false,
        "message": _serverMessage(e) ?? "Could not update the order.",
      };
    } catch (e) {

      debugPrint("Update Order Error: $e");

      return {
        "status": false,
        "message": e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> updateCustomerOrder({

    required int orderId,

    required int restaurantId,

    required List<Map<String, dynamic>> items,

    required String instruction,

    required String? orderToken,

  }) async {

    try {

      final response = await _dio.post(

        "update_order.php",

        data: {
          "orderId": orderId,
          "restaurantId": restaurantId,
          "items": _withoutPrice(items),
          "instruction": instruction,
          "updatedBy": "customer",
          "orderToken": orderToken,
        },

      );

      return Map<String, dynamic>.from(response.data);

    } on DioException catch (e) {

      return {

        "status": false,

        "message": _serverMessage(e) ?? "Could not update the order.",

      };

    } catch (e) {

      return {

        "status": false,

        "message": e.toString(),

      };

    }

  }

  Future<Map<String, dynamic>> placeCustomerOrder({

    required int restaurantId,

    required int tableId,

    required List<Map<String, dynamic>> items,

    required String instruction,

    required String? customerName,

  }) async {


    final response = await _dio.post(

      "place_customer_order.php",

      data: {

        "restaurantId": restaurantId,

        "tableId": tableId,

        "customerName": customerName,

        "instruction": instruction,

        "items": _withoutPrice(items),

      },

    );

    return Map<String, dynamic>.from(

      response.data,

    );

  }

  Future<Map<String, dynamic>> acceptCustomerOrder({

    required int orderId,

    required int waiterId,

  }) async {

    try {

      final response = await _dio.post(

        "accept_customer_order.php",

        data: {

          "orderId": orderId,

          "waiterId": waiterId,

        },

      );

      return Map<String, dynamic>.from(

        response.data,

      );

    }

    on DioException catch (e) {

      return {

        "status": false,

        "message":

        e.response?.data["message"] ??

            e.message ??

            "Failed to accept order.",

      };

    }

    catch (e) {

      return {

        "status": false,

        "message": e.toString(),

      };

    }

  }

  Future<Map<String, dynamic>> getCustomerOrderStatus({

    required int orderId,

    required int restaurantId,

    required String? orderToken,

  }) async {

    try {

      final response = await _dio.post(

        "get_customer_order_status.php",

        data: {

          "orderId": orderId,

          "restaurantId": restaurantId,

          "orderToken": orderToken,

        },

      );

      return Map<String, dynamic>.from(

        response.data,

      );

    }

    catch (e) {

      return {

        "status": false,

        "message": e.toString(),

      };

    }

  }

}
