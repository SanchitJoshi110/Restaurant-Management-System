class UserSession {
  static int? userId;
  static String? role;
  static String? username;
  static int? restaurantId;
  static String? restaurantName;
  static String? restaurantCode;
  static String? token;

  static void setUser({
    required int id,
    required String userRole,
    required String userName,
    required int restaurantId,
    required String restaurantName,
    required String restaurantCode,
    required String token,
  }) {
    userId = id;
    role = userRole;
    username = userName;
    UserSession.restaurantId = restaurantId;
    UserSession.restaurantName = restaurantName;
    UserSession.restaurantCode = restaurantCode;
    UserSession.token = token;
  }

  static void clear() {

    userId = null;

    role = null;

    username = null;

    restaurantId = null;

    restaurantName = null;

    restaurantCode = null;

    token = null;
  }

  static bool get isLoggedIn => userId != null;
}