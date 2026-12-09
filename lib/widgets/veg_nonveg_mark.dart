import 'package:flutter/material.dart';

/// The standard Indian restaurant veg/non-veg symbol: a square outline
/// (green for veg, brown/maroon for non-veg) containing a filled green
/// dot (veg) or a filled brown/maroon triangle (non-veg).
class VegNonVegMark extends StatelessWidget {
  final bool isNonVeg;
  final double size;

  const VegNonVegMark({
    super.key,
    required this.isNonVeg,
    this.size = 14,
  });

  @override
  Widget build(BuildContext context) {
    final color =
        isNonVeg ? const Color(0xff8B0000) : const Color(0xff008000);

    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.16),
      decoration: BoxDecoration(
        border: Border.all(color: color, width: 1.3),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Center(
        child: isNonVeg
            ? CustomPaint(
          size: Size(size * 0.55, size * 0.55),
          painter: _TrianglePainter(color: color),
        )
            : Container(
          decoration: BoxDecoration(
            color: color,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}

class _TrianglePainter extends CustomPainter {
  final Color color;

  _TrianglePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final path = Path()
      ..moveTo(size.width / 2, 0)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();

    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _TrianglePainter oldDelegate) =>
      oldDelegate.color != color;
}
