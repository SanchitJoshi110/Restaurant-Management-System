import '../core/network/api_client.dart';
import '../core/session/user_session.dart';

class BillDetailService {

  final _dio = ApiClient.dio;

  Future<Map<String, dynamic>>
  getBillDetails(
      int docId,
      ) async {

    try {

      final response = await _dio.post(

        "get_bill_details.php",

        data: {

          "DocId": docId,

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
}
