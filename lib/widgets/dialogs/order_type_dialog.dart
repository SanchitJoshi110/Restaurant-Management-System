import 'package:flutter/material.dart';

class OrderTypeDialog {

  static Future<String?> show(
      BuildContext context,
      ) {

    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;

    return showDialog<String>(

      context: context,

      builder: (context) {

        return Dialog(

          insetPadding: const EdgeInsets.symmetric(
            horizontal: 24,
            vertical: 24,
          ),

          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),

          child: Container(

            constraints: const BoxConstraints(
              maxWidth: 420,
            ),

            padding: const EdgeInsets.all(24),

            decoration: BoxDecoration(

              color: theme.cardColor,

              borderRadius: BorderRadius.circular(24),

              boxShadow: [

                BoxShadow(

                  color: Colors.black.withOpacity(
                    isDark ? 0.35 : 0.08,
                  ),

                  blurRadius: 20,

                  offset: const Offset(0, 8),

                ),

              ],

            ),

            child: Column(

              mainAxisSize: MainAxisSize.min,

              crossAxisAlignment:
              CrossAxisAlignment.start,

              children: [

                // HEADER

                Row(

                  children: [

                    Container(

                      padding: const EdgeInsets.all(12),

                      decoration: BoxDecoration(

                        color: theme.colorScheme.primary
                            .withOpacity(0.1),

                        borderRadius:
                        BorderRadius.circular(14),

                      ),

                      child: Icon(

                        Icons.receipt_long,

                        color: theme.colorScheme.primary,

                      ),

                    ),

                    const SizedBox(width: 14),

                    Expanded(

                      child: Column(

                        crossAxisAlignment:
                        CrossAxisAlignment.start,

                        children: [

                          Text(

                            "Select Order Type",

                            style: theme
                                .textTheme.titleLarge
                                ?.copyWith(

                              fontWeight:
                              FontWeight.bold,

                            ),

                          ),

                          const SizedBox(height: 4),

                          Text(

                            "Choose how this order will be processed.",

                            style: theme
                                .textTheme.bodySmall
                                ?.copyWith(

                              color: theme.colorScheme.onSurfaceVariant,

                            ),

                          ),

                        ],

                      ),

                    ),

                  ],

                ),

                const SizedBox(height: 28),

                _buildOrderTypeCard(

                  context: context,

                  icon: Icons.restaurant,

                  title: "Dine-In",

                  subtitle:
                  "Create a Dine-In order",

                  color: Colors.green,

                  onTap: () {

                    Navigator.pop(
                      context,
                      "Dine-In",
                    );

                  },

                ),

                const SizedBox(height: 16),

                _buildOrderTypeCard(

                  context: context,

                  icon: Icons.takeout_dining,

                  title: "Takeaway",

                  subtitle:
                  "Create a Takeaway order",

                  color: Colors.orange,

                  onTap: () {

                    Navigator.pop(
                      context,
                      "Takeaway",
                    );

                  },

                ),

              ],

            ),

          ),

        );

      },

    );

  }

  static Widget _buildOrderTypeCard({

    required BuildContext context,

    required IconData icon,

    required String title,

    required String subtitle,

    required Color color,

    required VoidCallback onTap,

  }) {

    final theme = Theme.of(context);

    return InkWell(

      borderRadius: BorderRadius.circular(18),

      onTap: onTap,

      child: Container(

        padding: const EdgeInsets.all(16),

        decoration: BoxDecoration(

          borderRadius: BorderRadius.circular(18),

          border: Border.all(
            color: color.withOpacity(0.25),
          ),

          color: color.withOpacity(0.06),

        ),

        child: Row(

          children: [

            Container(

              padding: const EdgeInsets.all(12),

              decoration: BoxDecoration(

                color: color.withOpacity(0.12),

                borderRadius: BorderRadius.circular(14),

              ),

              child: Icon(

                icon,

                color: color,

              ),

            ),

            const SizedBox(width: 16),

            Expanded(

              child: Column(

                crossAxisAlignment:
                CrossAxisAlignment.start,

                children: [

                  Text(

                    title,

                    style: theme.textTheme.titleMedium?.copyWith(

                      fontWeight: FontWeight.bold,

                    ),

                  ),

                  const SizedBox(height: 4),

                  Text(

                    subtitle,

                    style: theme.textTheme.bodySmall?.copyWith(

                      color: Colors.grey,

                    ),

                  ),

                ],

              ),

            ),

            Icon(

              Icons.arrow_forward_ios_rounded,

              size: 16,

              color: theme.colorScheme.onSurfaceVariant,

            ),

          ],

        ),

      ),

    );

  }

}