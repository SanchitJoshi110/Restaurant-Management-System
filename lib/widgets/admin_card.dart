import 'package:flutter/material.dart';

class AdminCard extends StatefulWidget {
  final String title;
  final String subtitle;
  final IconData icon;
  final VoidCallback onTap;

  const AdminCard({
    super.key,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.onTap,
  });

  @override
  State<AdminCard> createState() => _AdminCardState();
}

class _AdminCardState extends State<AdminCard> {

  bool _hovering = false;

  @override
  Widget build(BuildContext context) {

    final theme = Theme.of(context);
    final isDark =
        theme.brightness == Brightness.dark;

    return MouseRegion(

      cursor: SystemMouseCursors.click,

      onEnter: (_) {
        setState(() {
          _hovering = true;
        });
      },

      onExit: (_) {
        setState(() {
          _hovering = false;
        });
      },

      child: AnimatedScale(

        duration: const Duration(
          milliseconds: 180,
        ),

        scale: _hovering ? 1.02 : 1,

        curve: Curves.easeOut,

        child: AnimatedContainer(

          duration: const Duration(
            milliseconds: 180,
          ),

          curve: Curves.easeOut,

          transform: Matrix4.translationValues(
            0,
            _hovering ? -6 : 0,
            0,
          ),

          child: Material(

            color: Colors.transparent,

            child: InkWell(

              borderRadius:
              BorderRadius.circular(22),

              onTap: widget.onTap,

              child: AnimatedContainer(

                duration: const Duration(
                  milliseconds: 180,
                ),

                padding:
                const EdgeInsets.all(22),

                decoration: BoxDecoration(

                  color: theme.cardColor,

                  borderRadius:
                  BorderRadius.circular(22),

                  border: Border.all(

                    color: _hovering

                        ? theme.colorScheme.primary
                        .withOpacity(.25)

                        : Colors.transparent,
                  ),

                  boxShadow: [

                    BoxShadow(

                      color: Colors.black.withOpacity(

                        _hovering

                            ? (isDark ? .45 : .12)

                            : (isDark ? .35 : .05),
                      ),

                      blurRadius:
                      _hovering ? 24 : 10,

                      spreadRadius:
                      _hovering ? 2 : 0,

                      offset: Offset(
                        0,
                        _hovering ? 12 : 4,
                      ),
                    ),
                  ],
                ),

                child: Column(

                  crossAxisAlignment:
                  CrossAxisAlignment.start,

                  mainAxisAlignment:
                  MainAxisAlignment.spaceBetween,

                  children: [

                    AnimatedContainer(

                      duration:
                      const Duration(
                        milliseconds: 180,
                      ),

                      padding:
                      const EdgeInsets.all(15),

                      decoration: BoxDecoration(

                        color: theme
                            .colorScheme.primary
                            .withOpacity(
                            _hovering
                                ? .18
                                : .10),

                        borderRadius:
                        BorderRadius.circular(
                            16),
                      ),

                      child: AnimatedScale(

                        duration:
                        const Duration(
                          milliseconds: 180,
                        ),

                        scale:
                        _hovering ? 1.12 : 1,

                        child: Icon(

                          widget.icon,

                          size: 30,

                          color: theme
                              .colorScheme.primary,
                        ),
                      ),
                    ),

                    Column(

                      crossAxisAlignment:
                      CrossAxisAlignment.start,

                      children: [

                        Text(

                          widget.title,

                          style: theme
                              .textTheme
                              .titleMedium
                              ?.copyWith(

                            fontWeight:
                            FontWeight.bold,
                          ),
                        ),

                        const SizedBox(
                          height: 8,
                        ),

                        Text(

                          widget.subtitle,

                          style: theme
                              .textTheme
                              .bodyMedium
                              ?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}