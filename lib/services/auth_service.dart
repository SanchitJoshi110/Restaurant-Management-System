import 'package:dio/dio.dart';

import '../core/network/api_client.dart';

class AuthService {
  final _dio = ApiClient.dio;

  Future<Map<String, dynamic>> login({
    required String restaurantCode,
    required String username,
    required String password,
    required String role,
  }) async {
    try {
      final response = await _dio.post(
        "login.php",
        data: {
          "restaurantCode": restaurantCode,
          "username": username,
          "password": password,
          "role": role,
        },
      );


      if (response.data is Map<String, dynamic>) {
        return response.data;
      } else {
        return {
          "status": false,
          "message": "Invalid response format"
        };
      }

    } catch (e) {
      return {
        "status": false,
        "message": e.toString()
      };
    }
  }

  /// Checks the saved token against the server - used on app start, before
  /// routing to a dashboard, so an expired token sends the user straight
  /// to Login instead of a dashboard that silently fails to load data.
  /// validateStatus accepts a 401 as a normal response instead of
  /// throwing, so this doesn't trip ApiClient's global 401 interceptor
  /// (which would otherwise race its own redirect against the splash
  /// screen's own navigation below).
  Future<bool> validateToken() async {
    try {
      final response = await _dio.get(
        "validate_token.php",
        options: Options(validateStatus: (status) => true),
      );
      return response.data is Map<String, dynamic> &&
          response.data["status"] == true;
    } catch (_) {
      return false;
    }
  }

  Future<void> logout() async {
    try {
      await _dio.post("logout.php");
    } catch (_) {
      // Best-effort: the local session is cleared regardless of whether
      // the server call succeeds.
    }
  }
}
