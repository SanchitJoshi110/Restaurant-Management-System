import 'package:flutter/material.dart';
import 'package:restaurant_management/widgets/dialogs/success_animation.dart';
import 'package:restaurant_management/widgets/dialogs/warning_animation.dart';

import 'error_animation.dart';
import 'info_animation.dart';

enum DialogType {
  success,
  error,
  warning,
  info,
}

class CommonStatusDialog {
  static Future<bool?> show({
    required BuildContext context,
    required String title,
    required String message,

    DialogType type = DialogType.success,

    String buttonText = "Done",

    VoidCallback? onPressed,

    bool barrierDismissible = true,
  }) {
    Widget animationWidget;

    switch (type) {
      case DialogType.success:
        animationWidget = const SuccessAnimation();
        break;

      case DialogType.error:
        animationWidget = const ErrorAnimation();
        break;

      case DialogType.warning:
        animationWidget = const WarningAnimation();
        break;

      case DialogType.info:
        animationWidget = const InfoAnimation();
        break;
    }

    return showGeneralDialog(
      context: context,

      barrierDismissible: barrierDismissible,

      barrierLabel: "",

      barrierColor: Colors.black54,

      transitionDuration: const Duration(milliseconds: 280),

      pageBuilder: (_, __, ___) {
        return SafeArea(
          child: Center(
            child: Dialog(
              elevation: 12,

              insetPadding: const EdgeInsets.symmetric(
                horizontal: 24,
                vertical: 24,
              ),

              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),

              child: ConstrainedBox(
                constraints: const BoxConstraints(
                  maxWidth: 420,
                ),

                child: Padding(
                  padding: const EdgeInsets.all(28),

                  child: Column(
                    mainAxisSize: MainAxisSize.min,

                    children: [

                      animationWidget,

                      const SizedBox(height: 24),

                      Text(
                        title,

                        textAlign: TextAlign.center,

                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 12),

                      Text(
                        message,

                        textAlign: TextAlign.center,

                        style: TextStyle(
                          fontSize: 15,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                          height: 1.5,
                        ),
                      ),

                      const SizedBox(height: 28),

                      SizedBox(
                        width: double.infinity,
                        height: 50,

                        child: FilledButton(
                          onPressed: () {
                            Navigator.pop(context, true);

                            onPressed?.call();
                          },

                          child: Text(
                            buttonText,

                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },

      transitionBuilder:
          (
          context,
          animation,
          secondaryAnimation,
          child,
          ) {

        return FadeTransition(
          opacity: animation,

          child: ScaleTransition(
            scale: Tween<double>(
              begin: 0.85,
              end: 1.0,
            ).animate(
              CurvedAnimation(
                parent: animation,
                curve: Curves.easeOutBack,
              ),
            ),

            child: child,
          ),
        );
      },
    );
  }
}