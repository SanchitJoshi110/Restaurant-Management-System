import '../core/network/api_client.dart';
import '../core/session/user_session.dart';

class OrderFetchService {

  final _dio = ApiClient.dio;

  Future<Map<String, dynamic>>
  getRunningOrder(
      int? orderId) async {

    try {

      final response =
      await _dio.post(

        "get_running_order.php",

        data: {

          "orderId": orderId,

          "restaurantId":
          UserSession.restaurantId,
        },
      );

      return response.data;

    } catch (e) {

      return {

        "status": false,

        "message": e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>>
  getOrderById(
      int orderId) async {

    try {

      final response =
      await _dio.post(

        "get_running_order.php",

        data: {

          "orderId": orderId,

          "restaurantId":
          UserSession.restaurantId,
        },
      );

      return response.data;

    } catch (e) {

      return {

        "status": false,

        "message": e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>>
  getMergedTableOrders(
      int tableId) async {

    try {

      final response =
      await _dio.post(

        "get_running_orders.php",

        data: {

          "tableId":
          tableId,

          "restaurantId":
          UserSession.restaurantId,
        },
      );

      return response.data;

    } catch (e) {

      return {

        "status": false,

        "message": e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> getCustomerRunningOrder({

    required int orderId,

    required int restaurantId,

    required String? orderToken,

  }) async {

    try {

      final response = await _dio.post(

        "get_running_order.php",

        data: {

          "orderId": orderId,

          "restaurantId": restaurantId,

          "orderToken": orderToken,

        },

      );

      return response.data;

    } catch (e) {

      return {

        "status": false,

        "message": e.toString(),

      };

    }

  }

}
