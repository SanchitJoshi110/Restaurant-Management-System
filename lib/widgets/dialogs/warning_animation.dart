import 'package:flutter/material.dart';

class WarningAnimation extends StatefulWidget {
  const WarningAnimation({
    super.key,
    this.color = Colors.orange,
    this.size = 90,
  });

  final Color color;
  final double size;

  @override
  State<WarningAnimation> createState() =>
      _WarningAnimationState();
}

class _WarningAnimationState
    extends State<WarningAnimation>
    with TickerProviderStateMixin {

  late final AnimationController _shakeController;

  late final AnimationController _pulseController;

  @override
  void initState() {
    super.initState();

    _shakeController = AnimationController(

      vsync: this,

      duration: const Duration(
        milliseconds: 500,
      ),

    );

    _pulseController = AnimationController(

      vsync: this,

      duration: const Duration(
        milliseconds: 700,
      ),

    );

    _shakeController.forward();

    Future.delayed(

      const Duration(milliseconds: 120),

          () {

        if (mounted) {

          _pulseController.forward();

        }

      },

    );

  }

  @override
  void dispose() {

    _shakeController.dispose();

    _pulseController.dispose();

    super.dispose();

  }

  @override
  Widget build(BuildContext context) {

    return SizedBox(

      width: widget.size + 60,

      height: widget.size + 60,

      child: AnimatedBuilder(

        animation: Listenable.merge([

          _shakeController,

          _pulseController,

        ]),

        builder: (_, __) {

          final pulse =

          Curves.easeOut.transform(

            _pulseController.value,

          );

          return Stack(

            alignment: Alignment.center,

            children: [

              Container(

                width:

                widget.size +

                    pulse * 18,

                height:

                widget.size +

                    pulse * 18,

                decoration: BoxDecoration(

                  shape: BoxShape.circle,

                  border: Border.all(

                    color: widget.color.withOpacity(

                      0.35 *

                          (1 - pulse),

                    ),

                    width: 4,

                  ),

                ),

              ),

              Transform.scale(
                scale: 1 + (_pulseController.value * 0.08),

                // offset: Offset(
                //
                //   shake,
                //
                //   0,
                //
                // ),

                child: Container(

                  width: widget.size,

                  height: widget.size,

                  decoration: BoxDecoration(

                    color: widget.color.withOpacity(

                      .12,

                    ),

                    shape: BoxShape.circle,

                  ),

                  child: Icon(

                    Icons.warning_amber_rounded,

                    color: widget.color,

                    size: widget.size * .55,

                  ),

                ),

              ),

            ],

          );

        },

      ),

    );

  }

}