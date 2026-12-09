import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_web_plugins/url_strategy.dart';
import 'package:restaurant_management/Themes/app_theme.dart';
import 'package:restaurant_management/Themes/theme_controller.dart';
import 'package:restaurant_management/core/network/api_client.dart';
import 'package:restaurant_management/customer/screens/customer_landing_screen.dart';
import 'package:restaurant_management/features/auth/splash_screen.dart';

void main() async {
  usePathUrlStrategy();
  WidgetsFlutterBinding.ensureInitialized();
  await ThemeController.load();
  runApp(const MyApp());
}

/// A customer QR code links straight to `?restaurant=<restaurantId>`
/// (web only) - if that query parameter is present, the app opens
/// directly on the customer flow,
/// skipping the staff login/session-restore entirely. Any other URL (or
/// any non-web platform) behaves exactly as before.
int? _customerRestaurantIdFromUrl() {
  if (!kIsWeb) return null;

  final param = Uri.base.queryParameters['restaurant'];
  if (param == null) return null;

  final id = int.tryParse(param);
  if (id == null || id <= 0) return null;

  return id;
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final customerRestaurantId = _customerRestaurantIdFromUrl();

    return ValueListenableBuilder<ThemeMode>(
      valueListenable: ThemeController.mode,
      builder: (context, mode, _) {
        return MaterialApp(
          navigatorKey: ApiClient.navigatorKey,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.lightTheme,
          darkTheme: AppTheme.darkTheme,
          themeMode: mode,
          home: customerRestaurantId != null
              ? CustomerLandingScreen(restaurantId: customerRestaurantId)
              : const SplashScreen(),
        );
      },
    );
  }
}
