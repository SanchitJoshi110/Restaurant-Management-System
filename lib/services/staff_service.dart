import '../core/network/api_client.dart';
import '../core/session/user_session.dart';

class StaffService {
  final _dio = ApiClient.dio;

  Future<Map<String, dynamic>> getUsers({
    int? page,
    int? pageSize,
  }) async {
    final response = await _dio.post(
      "get_users.php",
      data: {
        "restaurantId": UserSession.restaurantId,
        if (page != null) "page": page,
        if (pageSize != null) "pageSize": pageSize,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> createUser({
    required int? restaurantId,
    required String name,
    required String password,
    required String role,
    required String mobile,
  }) async {
    final response = await _dio.post(
      "create_user.php",
      data: {
        "restaurantId": restaurantId,
        "name": name,
        "password": password,
        "role": role,
        "mobile": mobile,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }

  Future<Map<String, dynamic>> updateUser({
    required int userId,
    required String username,
    required String password,
    required String role,
    required String mobile,
  }) async {
    final response = await _dio.post(
      "update_user.php",
      data: {
        "restaurantId": UserSession.restaurantId,
        "userId": userId,
        "username": username,
        "password": password,
        "role": role,
        "mobile": mobile,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }

  Future<void> updateUserStatus({
    required int userId,
    required bool isActive,
  }) async {
    await _dio.post(
      "update_user_status.php",
      data: {
        "restaurantId": UserSession.restaurantId,
        "userId": userId,
        "isActive": isActive ? 1 : 0,
      },
    );
  }

  Future<Map<String, dynamic>> deleteUser(int userId) async {
    final response = await _dio.post(
      "delete_user.php",
      data: {
        "restaurantId": UserSession.restaurantId,
        "userId": userId,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }

  /// Replaces [userId]'s full shift list with [shifts] (each a 24hr
  /// "H:mm - H:mm" string).
  Future<Map<String, dynamic>> saveStaffShifts({
    required int userId,
    required List<String> shifts,
  }) async {
    final response = await _dio.post(
      "save_staff_shifts.php",
      data: {
        "userId": userId,
        "shifts": shifts,
      },
    );

    return Map<String, dynamic>.from(response.data);
  }

  /// Fetches [userId]'s shifts as a list of 24hr "H:mm - H:mm" strings.
  Future<Map<String, dynamic>> getStaffShifts(int userId) async {
    final response = await _dio.post(
      "get_staff_shifts.php",
      data: {"userId": userId},
    );

    return Map<String, dynamic>.from(response.data);
  }
}
