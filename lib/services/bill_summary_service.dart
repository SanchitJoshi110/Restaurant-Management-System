import '../core/network/api_client.dart';
import '../core/session/user_session.dart';

class BillSummaryService {

  final _dio = ApiClient.dio;

  Future<Map<String, dynamic>> getBills({

    required String fromDate,
    required String toDate,
    String billSearch = "",
    int page = 1,
    int pageSize = 50,
    int? cashierUserId,

  }) async {

    try {

      final response = await _dio.post(

        "get_bill_summary.php",

        data: {

          "fromDate": fromDate,

          "toDate": toDate,

          "restaurantId":
          UserSession.restaurantId,

          "billSearch": billSearch,

          "page": page,

          "pageSize": pageSize,

          if (cashierUserId != null) "cashierUserId": cashierUserId,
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
