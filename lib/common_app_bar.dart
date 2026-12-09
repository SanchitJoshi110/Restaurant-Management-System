import 'package:flutter/material.dart';

import 'Themes/theme_controller.dart';
import 'core/session/user_session.dart';
import 'core/session_manager.dart';
import 'features/auth/login_screen.dart';
import 'services/auth_service.dart';

class CommonAppBar extends StatelessWidget
    implements PreferredSizeWidget {

  final String title;
  final List<Widget>? actions;
  final Widget? leading;

  const CommonAppBar({
    super.key,
    required this.title,
    this.actions,
    this.leading,
  });

  @override
  Widget build(BuildContext context) {

    return AppBar(

        leading: leading ??
            (Scaffold.maybeOf(context)?.hasDrawer == true
                ? Builder(
              builder: (context) {

                return IconButton(

                  icon: const Icon(
                    Icons.menu,
                  ),

                  onPressed: () {

                    Scaffold.of(context)
                        .openDrawer();
                  },
                );
              },
            )
                : null),

      title: Column(

        crossAxisAlignment:
        CrossAxisAlignment.start,

        children: [

          Text(title),

          // Only shown once there's an actual logged-in session to
          // describe - unauthenticated screens (e.g. Create Restaurant)
          // have no restaurant yet, so this used to literally print
          // "null (null)" instead of just staying blank.
          if (UserSession.restaurantName != null &&
              UserSession.restaurantCode != null)
            Text(

              "${UserSession.restaurantName}"
                  " (${UserSession.restaurantCode})",

              style: const TextStyle(
                fontSize: 12,
              ),
            ),
        ],
      ),

      actions: [

        ...(actions ?? []),

        // Overrides the OS theme explicitly - present on every module's
        // top bar since this is the one widget they all share.
        ValueListenableBuilder<ThemeMode>(
          valueListenable: ThemeController.mode,
          builder: (context, _, __) {
            final isDark = ThemeController.isEffectivelyDark(context);

            return IconButton(
              tooltip: isDark ? "Switch to light mode" : "Switch to dark mode",
              icon: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined,
              ),
              onPressed: () => ThemeController.toggle(context),
            );
          },
        ),

        PopupMenuButton<String>(

          onSelected: (value) async {

            if (value == "logout") {

              await AuthService().logout();

              await SessionManager.clearSession();

              if (!context.mounted) {
                return;
              }

              Navigator.pushAndRemoveUntil(

                context,

                MaterialPageRoute(

                  builder: (_) =>
                  const LoginScreen(),
                ),

                    (route) => false,
              );
            }
          },

          itemBuilder: (_) => [

            const PopupMenuItem(

              value: "logout",

              child: Row(

                children: [

                  Icon(Icons.logout),

                  SizedBox(width: 8),

                  Text("Logout"),
                ],
              ),
            ),
          ],
        ),
      ],
    );
  }

  @override
  Size get preferredSize =>
      const Size.fromHeight(kToolbarHeight);
}