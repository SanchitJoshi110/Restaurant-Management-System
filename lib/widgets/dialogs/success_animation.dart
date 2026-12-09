import 'dart:math';
import 'package:flutter/material.dart';

class SuccessAnimation extends StatefulWidget {
  const SuccessAnimation({
    super.key,
    this.color = Colors.green,
    this.size = 90,
  });

  final Color color;
  final double size;

  @override
  State<SuccessAnimation> createState() => _SuccessAnimationState();
}

class _SuccessAnimationState extends State<SuccessAnimation>
    with TickerProviderStateMixin {

  late final AnimationController _iconController;
  late final AnimationController _particleController;

  late final Animation<double> _iconScale;

  final Random _random = Random();

  @override
  void initState() {
    super.initState();

    _iconController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );

    _particleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );

    _iconScale = CurvedAnimation(
      parent: _iconController,
      curve: Curves.elasticOut,
    );

    _iconController.forward();

    Future.delayed(
      const Duration(milliseconds: 150),
          () {
        if (mounted) {
          _particleController.forward();
        }
      },
    );
  }

  @override
  void dispose() {
    _iconController.dispose();
    _particleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {

    return SizedBox(
      width: widget.size + 80,
      height: widget.size + 80,
      child: AnimatedBuilder(

        animation: _particleController,

        builder: (_, __) {

          return CustomPaint(

            painter: _ParticlePainter(

              progress: _particleController.value,

              random: _random,

              color: widget.color,

            ),

            child: Center(

              child: ScaleTransition(

                scale: _iconScale,

                child: Container(

                  width: widget.size,

                  height: widget.size,

                  decoration: BoxDecoration(

                    color: widget.color.withOpacity(.12),

                    shape: BoxShape.circle,

                  ),

                  child: Icon(

                    Icons.check_rounded,

                    color: widget.color,

                    size: widget.size * .55,

                  ),

                ),

              ),

            ),

          );

        },

      ),
    );
  }
}

class _ParticlePainter extends CustomPainter {

  _ParticlePainter({

    required this.progress,

    required this.random,

    required this.color,

  });

  final double progress;
  final Random random;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {

    final center = Offset(
      size.width / 2,
      size.height / 2,
    );

    final paint = Paint()
      ..style = PaintingStyle.fill;

    const particleCount = 40;

    for (int i = 0; i < particleCount; i++) {

      final angle = (2 * pi / particleCount) * i;

      final distance =
          Curves.easeOut.transform(progress) * 75;

      final opacity =
      Curves.easeOut.transform(
        (1 - progress).clamp(0.0, 1.0),
      );

      const colors = [

        Color(0xFF4CAF50),

        Color(0xFFFFC107),

        Color(0xFF42A5F5),

        Color(0xFFFF7043),

        Color(0xFFAB47BC),

      ];

      paint.color =

          colors[i % colors.length]

              .withOpacity(opacity);

      final dx =
          center.dx +
              cos(angle) * distance;

      final dy =
          center.dy +
              sin(angle) * distance;

      canvas.drawCircle(

        Offset(dx, dy),

        5 * opacity,

        paint,

      );

      if (progress < .8) {

        final starDistance =
            progress * 80;

        final sx =
            center.dx +
                cos(angle + .12) *
                    starDistance;

        final sy =
            center.dy +
                sin(angle + .12) *
                    starDistance;

        final tp = TextPainter(

          text: TextSpan(

            text: i.isEven ? "✦" : "✧",

            style: TextStyle(

              color: Colors.amber.withOpacity(
                opacity,
              ),

              fontSize: 13,

            ),

          ),

          textDirection:
          TextDirection.ltr,

        );

        tp.layout();

        tp.paint(

          canvas,

          Offset(
            sx - 5,
            sy - 5,
          ),

        );
      }
    }
  }

  @override
  bool shouldRepaint(
      covariant _ParticlePainter oldDelegate) {

    return oldDelegate.progress != progress;
  }
}