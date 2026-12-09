import '../core/network/api_client.dart';
import '../core/session/user_session.dart';

class ReportSettingsService {
  final _dio = ApiClient.dio;

  Future<Map<String, dynamic>> getSettings() async {
    final response = await _dio.post(
      "get_report_settings.php",
      data: {
        "restaurantId": UserSession.restaurantId,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> updateSettings(
      List<Map<String, dynamic>> updatedSettings,
      ) async {
    final response = await _dio.post(
      "update_report_settings.php",
      data: {
        "restaurantId": UserSession.restaurantId,
        "settings": updatedSettings,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }
}
