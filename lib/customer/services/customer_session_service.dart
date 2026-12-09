import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/customer_session_storage.dart';

class CustomerSessionService {

  static const String _sessionKey = "customer_session";

  /// Save a new customer session
  Future<void> saveSession(
      CustomerSessionStorage session,
      ) async {

    final prefs = await SharedPreferences.getInstance();

    await prefs.setString(
      _sessionKey,
      jsonEncode(session.toJson()),
    );
  }

  /// Get current customer session
  Future<CustomerSessionStorage?> getSession() async {

    final prefs = await SharedPreferences.getInstance();

    final json = prefs.getString(_sessionKey);

    if (json == null) {
      return null;
    }

    return CustomerSessionStorage.fromJson(
      jsonDecode(json),
    );
  }

  /// Update the orderId and (optionally) the per-order token. When
  /// [orderToken] is null the previously stored token is preserved, so an
  /// order edit that doesn't re-issue a token keeps the original one.
  Future<void> updateOrderId(
      int orderId, {
      String? orderToken,
      }) async {

    final session = await getSession();

    if (session == null) {
      return;
    }

    final updatedSession = CustomerSessionStorage(

      restaurantId: session.restaurantId,

      tableId: session.tableId,

      tableNumber: session.tableNumber,

      customerName: session.customerName,

      orderId: orderId,

      orderToken: orderToken ?? session.orderToken,

    );

    await saveSession(updatedSession);

  }

  /// The per-order token for the current customer session, if any.
  Future<String?> getOrderToken() async {

    final session = await getSession();

    return session?.orderToken;

  }

  /// Clear customer session
  Future<void> clearSession() async {

    final prefs = await SharedPreferences.getInstance();

    await prefs.remove(_sessionKey);

  }

  /// Check whether a customer session exists
  Future<bool> hasSession() async {

    final prefs = await SharedPreferences.getInstance();

    return prefs.containsKey(_sessionKey);

  }

}