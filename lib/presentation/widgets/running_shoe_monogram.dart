import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';

class RunningShoeMonogram extends StatelessWidget {
  final double size;

  const RunningShoeMonogram({
    super.key,
    this.size = 24.0,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RunningShoePainter(),
      ),
    );
  }
}

class _RunningShoePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Stitch SVG: viewBox="0 0 64 64"
    final double sx = size.width / 64.0;
    final double sy = size.height / 64.0;

    // Path 1: fill="#0755D8"
    // d="M10 40C10 28 20 18 34 18H52L46 28H33C25.5 28 21 32.5 21 38C21 41.5 23.5 44 27 44H50L44 52H24C15.5 52 10 47 10 40Z"
    final paint1 = Paint()
      ..color = AppColors.royalBlue
      ..style = PaintingStyle.fill;
    final path1 = Path()
      ..moveTo(10 * sx, 40 * sy)
      ..cubicTo(10 * sx, 28 * sy, 20 * sx, 18 * sy, 34 * sx, 18 * sy)
      ..lineTo(52 * sx, 18 * sy)
      ..lineTo(46 * sx, 28 * sy)
      ..lineTo(33 * sx, 28 * sy)
      ..cubicTo(25.5 * sx, 28 * sy, 21 * sx, 32.5 * sy, 21 * sx, 38 * sy)
      ..cubicTo(21 * sx, 41.5 * sy, 23.5 * sx, 44 * sy, 27 * sx, 44 * sy)
      ..lineTo(50 * sx, 44 * sy)
      ..lineTo(44 * sx, 52 * sy)
      ..lineTo(24 * sx, 52 * sy)
      ..cubicTo(15.5 * sx, 52 * sy, 10 * sx, 47 * sy, 10 * sx, 40 * sy)
      ..close();
    canvas.drawPath(path1, paint1);

    // Path 2: fill="#36A9F4"
    // d="M26 32L54 14L49 24L26 32Z"
    final paint2 = Paint()
      ..color = AppColors.lightCyan
      ..style = PaintingStyle.fill;
    final path2 = Path()
      ..moveTo(26 * sx, 32 * sy)
      ..lineTo(54 * sx, 14 * sy)
      ..lineTo(49 * sx, 24 * sy)
      ..lineTo(26 * sx, 32 * sy)
      ..close();
    canvas.drawPath(path2, paint2);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
