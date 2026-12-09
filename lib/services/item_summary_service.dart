import '../core/network/api_client.dart';
import '../core/session/user_session.dart';

class ItemSummaryService {

  final _dio = ApiClient.dio;

  Future<Map<String, dynamic>>
  getItemSummary({

    required String fromDate,

    required String toDate,

    int page = 1,

    int pageSize = 50,

  }) async {

    try {

      final response = await _dio.post(

        "get_item_summary.php",

        data: {

          "fromDate": fromDate,

          "toDate": toDate,

          "restaurantId":
          UserSession.restaurantId,

          "page": page,

          "pageSize": pageSize,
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
