import '../core/network/api_client.dart';
import '../core/session/user_session.dart';

class BillSeriesService {

  Future<List<Map<String, dynamic>>> getSeries() async {

    try {

      final response = await ApiClient.dio.get(

        "get_bill_series.php",

        queryParameters: {

          "restaurantId":
          UserSession.restaurantId,
        },
      );

      if (response.data["status"] == true) {

        return List<Map<String, dynamic>>.from(

          response.data["data"],
        );
      }

      return [];

    } catch (e) {

      return [];
    }
  }
}
