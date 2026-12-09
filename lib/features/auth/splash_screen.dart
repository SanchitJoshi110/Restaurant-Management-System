import 'package:flutter/material.dart';

import '../../core/session/user_session.dart';
import '../../core/session_manager.dart';
import '../../services/auth_service.dart';

import '../admin/admin_menu_screen.dart';
import '../cashier/cashier_dashboard_screen.dart';
import '../chef/chef_dashboard_screen.dart';
import '../waiter/table_dashboard_screen.dart';

import 'login_screen.dart';

class SplashScreen extends StatefulWidget {

  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() =>
      _SplashScreenState();
}

class _SplashScreenState
    extends State<SplashScreen> {

  @override
  void initState() {

    super.initState();

    checkLogin();
  }

  Future<void> checkLogin() async {

    final loggedIn =
    await SessionManager.restoreSession();

    if (!mounted) {
      return;
    }

    if (loggedIn) {

      // A saved token can be dead by the time the app is reopened (it
      // expires 24h after login server-side) - restoreSession() only
      // checked local storage, so confirm with the server before
      // trusting it, instead of landing on a dashboard that then fails
      // to load anything.
      final isValid = await AuthService().validateToken();

      if (!mounted) {
        return;
      }

      if (isValid) {

        Navigator.pushReplacement(

          context,

          MaterialPageRoute(

            builder: (_) => getDashboard(),
          ),
        );

        return;
      }

      await SessionManager.clearSession();

      if (!mounted) {
        return;
      }

      Navigator.pushReplacement(

        context,

        MaterialPageRoute(

          builder: (_) =>
          const LoginScreen(sessionExpired: true),
        ),
      );

    } else {

      Navigator.pushReplacement(

        context,

        MaterialPageRoute(

          builder: (_) =>
          const LoginScreen(),
        ),
      );
    }
  }

  Widget getDashboard() {

    switch (UserSession.role) {

      case "Waiter":

        return const TableDashboardScreen();

      case "Cashier":

        return const CashierDashboardScreen();

      case "Chef":

        return const ChefDashboardScreen();

      case "Admin":

        return const AdminMenuScreen();

      default:

        return const LoginScreen();
    }
  }

  @override
  Widget build(BuildContext context) {

    return const Scaffold(

      body: Center(

        child: CircularProgressIndicator(),
      ),
    );
  }
}