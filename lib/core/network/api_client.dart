import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

import '../../features/auth/login_screen.dart';
import '../constants/api_constants.dart';
import '../session_manager.dart';

/// The single shared Dio instance for the whole app. No other file should
/// construct a Dio() directly - service classes call ApiClient.dio, and
/// screens only ever call a method on a service class.
class ApiClient {
  ApiClient._();

  /// Lets the 401 handling below navigate to the login screen from
  /// outside the widget tree - Dio interceptors have no BuildContext.
  /// Attached to MaterialApp(navigatorKey: ...) in main.dart.
  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  static bool _handlingExpiredSession = false;

  static final Dio dio = Dio(
    BaseOptions(
      baseUrl: ApiConstants.baseUrl,
      headers: {"Content-Type": "application/json"},
      connectTimeout: const Duration(seconds: 15),
      receiveTimeout: const Duration(seconds: 15),
    ),
  )..interceptors.add(
      InterceptorsWrapper(
        onError: (error, handler) {
          if (error.response?.statusCode == 401) {
            _handleExpiredSession();
          }
          handler.next(error);
        },
      ),
    );

  /// A saved login token goes stale once the app has sat unused past the
  /// server's 24h expiry (auth_tokens.expiresAt) - restoreSession() only
  /// checks local storage, so the app can land straight on a dashboard
  /// with a dead token, after which every API call fails with 401 and
  /// each screen handles that differently (a stuck spinner, a silently
  /// empty list) with no explanation to the user. This catches that 401
  /// centrally, the moment it happens anywhere in the app, clears the
  /// stale session, and sends the user back to a clearly-labelled login
  /// screen instead. Guarded so several requests failing at once only
  /// triggers one redirect, not a stack of them.
  static Future<void> _handleExpiredSession() async {
    if (_handlingExpiredSession) return;
    _handlingExpiredSession = true;

    await SessionManager.clearSession();

    final navigator = navigatorKey.currentState;

    if (navigator != null) {
      await navigator.pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (_) => const LoginScreen(sessionExpired: true),
        ),
        (route) => false,
      );
    }

    _handlingExpiredSession = false;
  }

  /// Attaches the login token to every outgoing request. Call after login
  /// and after restoring a saved session.
  static void setAuthToken(String token) {
    dio.options.headers["Authorization"] = "Bearer $token";
  }

  /// Removes the login token, e.g. on logout.
  static void clearAuthToken() {
    dio.options.headers.remove("Authorization");
  }
}
