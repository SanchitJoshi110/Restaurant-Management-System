import 'package:restaurant_management/core/network/api_client.dart';
import 'package:restaurant_management/core/session/user_session.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SessionManager {

  static Future<void> saveSession() async {

    final prefs =
    await SharedPreferences.getInstance();

    await prefs.setInt(
      "userId",
      UserSession.userId!,
    );

    await prefs.setString(
      "role",
      UserSession.role!,
    );

    await prefs.setString(
      "username",
      UserSession.username!,
    );

    await prefs.setInt(
      "restaurantId",
      UserSession.restaurantId!,
    );

    await prefs.setString(
      "restaurantName",
      UserSession.restaurantName!,
    );

    await prefs.setString(
      "restaurantCode",
      UserSession.restaurantCode!,
    );

    await prefs.setString(
      "token",
      UserSession.token!,
    );
  }

  static Future<bool> restoreSession() async {

    final prefs =
    await SharedPreferences.getInstance();

    final userId =
    prefs.getInt("userId");

    if (userId == null) {
      return false;
    }

    UserSession.userId =
        userId;

    UserSession.role =
        prefs.getString("role");

    UserSession.username =
        prefs.getString("username");

    UserSession.restaurantId =
        prefs.getInt("restaurantId");

    UserSession.restaurantName =
        prefs.getString("restaurantName");

    UserSession.restaurantCode =
        prefs.getString("restaurantCode");

    UserSession.token =
        prefs.getString("token");

    if (UserSession.token != null) {
      ApiClient.setAuthToken(UserSession.token!);
    }

    return true;
  }

  static Future<void> clearSession() async {

    final prefs =
    await SharedPreferences.getInstance();

    // Only the active-session keys - not prefs.clear(), which would also
    // wipe any "remember me" credentials saved below. Those are meant to
    // survive both a manual logout and the automatic redirect on an
    // expired session (see ApiClient), otherwise remembering them would be
    // pointless.
    await prefs.remove("userId");
    await prefs.remove("role");
    await prefs.remove("username");
    await prefs.remove("restaurantId");
    await prefs.remove("restaurantName");
    await prefs.remove("restaurantCode");
    await prefs.remove("token");

    UserSession.clear();

    ApiClient.clearAuthToken();
  }

  static Future<void> saveRememberedCredentials({
    required String username,
    required String password,
    required String restaurantCode,
    required String role,
  }) async {

    final prefs =
    await SharedPreferences.getInstance();

    await prefs.setBool("remember_me", true);
    await prefs.setString("remember_username", username);
    await prefs.setString("remember_password", password);
    await prefs.setString("remember_restaurantCode", restaurantCode);
    await prefs.setString("remember_role", role);
  }

  /// Called instead of saveRememberedCredentials() when the login screen's
  /// "Remember this device" checkbox is unchecked - forgets whatever was
  /// saved from a previous login rather than leaving stale autofilled
  /// credentials around for the next person on this device.
  static Future<void> clearRememberedCredentials() async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.remove("remember_me");
    await prefs.remove("remember_username");
    await prefs.remove("remember_password");
    await prefs.remove("remember_restaurantCode");
    await prefs.remove("remember_role");
  }

  static Future<Map<String, String>?> getRememberedCredentials() async {

    final prefs =
    await SharedPreferences.getInstance();

    if (prefs.getBool("remember_me") != true) {
      return null;
    }

    final username = prefs.getString("remember_username");
    final password = prefs.getString("remember_password");
    final restaurantCode = prefs.getString("remember_restaurantCode");
    final role = prefs.getString("remember_role");

    if (username == null ||
        password == null ||
        restaurantCode == null ||
        role == null) {
      return null;
    }

    return {
      "username": username,
      "password": password,
      "restaurantCode": restaurantCode,
      "role": role,
    };
  }
}