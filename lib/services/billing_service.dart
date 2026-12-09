import '../core/network/api_client.dart';
import '../core/session/user_session.dart';

class BillingService {
  final _dio = ApiClient.dio;

  Future<Map<String, dynamic>> getCashierOrders() async {
    final response = await _dio.post(
      "get_cashier_orders.php",
      data: {
        "restaurantId": UserSession.restaurantId,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> generateBill({
    required List<int> orderIds,
    required int seriesId,
    required String paymentMethod,
    required String? customerName,
    required String? customerPhone,
    required double billAmt,
    required double discountPercent,
    required String billDate,
  }) async {
    final response = await _dio.post(
      "generate_bill.php",
      data: {
        "orderIds": orderIds,
        "restaurantId": UserSession.restaurantId,
        "seriesId": seriesId,
        "paymentMethod": paymentMethod,
        "customerName": customerName,
        "customerPhone": customerPhone,
        "billAmt": billAmt,
        "discountPercent": discountPercent,
        // The deliberate, password-gated "invoice business date" override
        // (see bill_preview_scree.dart) - every other bill/consumption
        // timestamp is stamped server-side from a trusted clock, never
        // this device's own, so there's nothing else to send here.
        "billDate": billDate,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }

  /// Read-only preview of generate_bill.php's tax/round-off breakdown,
  /// before the bill actually exists - lets the cashier see GST/VAT/
  /// CGST/SGST/Round Off ahead of tapping "Close Order".
  Future<Map<String, dynamic>> previewBill({
    required List<int> orderIds,
    required double discountPercent,
  }) async {
    try {
      final response = await _dio.post(
        "preview_bill.php",
        data: {
          "orderIds": orderIds,
          "discountPercent": discountPercent,
        },
      );

      return Map<String, dynamic>.from(response.data);
    } catch (e) {
      return {
        "status": false,
        "message": e.toString(),
      };
    }
  }

  Future<Map<String, dynamic>> getExistingCustomer(
      List<int> orderIds,
      ) async {
    final response = await _dio.post(
      "get_existing_customer.php",
      data: {
        "orderIds": orderIds,
        "restaurantId": UserSession.restaurantId,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> searchCustomerByPhone(String phone) async {
    final response = await _dio.post(
      "search_customer_by_phone.php",
      data: {
        "phone": phone,
        "restaurantId": UserSession.restaurantId,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }
}
