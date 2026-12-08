import 'package:flutter/material.dart';
import 'package:shot_it/core/constants/app_colors.dart';

class FiveLayerWavesPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    // Original SVG coordinate space: 390 x 192
    final double scaleX = size.width / 390.0;
    final double scaleY = size.height / 192.0;

    // Layer 1: d="M0 54C68 18 142 22 212 58C282 94 338 88 390 48V192H0V54Z" fill="#55BCEB" fill-opacity="0.4"
    final paint1 = Paint()
      ..color = AppColors.waveLayer1
      ..style = PaintingStyle.fill;
    final path1 = Path()
      ..moveTo(0 * scaleX, 54 * scaleY)
      ..cubicTo(
        68 * scaleX,
        18 * scaleY,
        142 * scaleX,
        22 * scaleY,
        212 * scaleX,
        58 * scaleY,
      )
      ..cubicTo(
        282 * scaleX,
        94 * scaleY,
        338 * scaleX,
        88 * scaleY,
        390 * scaleX,
        48 * scaleY,
      )
      ..lineTo(390 * scaleX, 192 * scaleY)
      ..lineTo(0 * scaleX, 192 * scaleY)
      ..close();
    canvas.drawPath(path1, paint1);

    // Layer 2: d="M0 78C78 44 150 104 228 76C302 50 350 42 390 70V192H0V78Z" fill="#36A9F4" fill-opacity="0.6"
    final paint2 = Paint()
      ..color = AppColors.waveLayer2
      ..style = PaintingStyle.fill;
    final path2 = Path()
      ..moveTo(0 * scaleX, 78 * scaleY)
      ..cubicTo(
        78 * scaleX,
        44 * scaleY,
        150 * scaleX,
        104 * scaleY,
        228 * scaleX,
        76 * scaleY,
      )
      ..cubicTo(
        302 * scaleX,
        50 * scaleY,
        350 * scaleX,
        42 * scaleY,
        390 * scaleX,
        70 * scaleY,
      )
      ..lineTo(390 * scaleX, 192 * scaleY)
      ..lineTo(0 * scaleX, 192 * scaleY)
      ..close();
    canvas.drawPath(path2, paint2);

    // Layer 3: d="M0 104C86 76 158 124 242 98C314 76 356 88 390 106V192H0V104Z" fill="#0877F2" fill-opacity="0.85"
    final paint3 = Paint()
      ..color = AppColors.waveLayer3
      ..style = PaintingStyle.fill;
    final path3 = Path()
      ..moveTo(0 * scaleX, 104 * scaleY)
      ..cubicTo(
        86 * scaleX,
        76 * scaleY,
        158 * scaleX,
        124 * scaleY,
        242 * scaleX,
        98 * scaleY,
      )
      ..cubicTo(
        314 * scaleX,
        76 * scaleY,
        356 * scaleX,
        88 * scaleY,
        390 * scaleX,
        106 * scaleY,
      )
      ..lineTo(390 * scaleX, 192 * scaleY)
      ..lineTo(0 * scaleX, 192 * scaleY)
      ..close();
    canvas.drawPath(path3, paint3);

    // Layer 4: d="M0 130C96 106 178 148 266 124C328 108 364 118 390 132V192H0V130Z" fill="#0755D8"
    final paint4 = Paint()
      ..color = AppColors.waveLayer4
      ..style = PaintingStyle.fill;
    final path4 = Path()
      ..moveTo(0 * scaleX, 130 * scaleY)
      ..cubicTo(
        96 * scaleX,
        106 * scaleY,
        178 * scaleX,
        148 * scaleY,
        266 * scaleX,
        124 * scaleY,
      )
      ..cubicTo(
        328 * scaleX,
        108 * scaleY,
        364 * scaleX,
        118 * scaleY,
        390 * scaleX,
        132 * scaleY,
      )
      ..lineTo(390 * scaleX, 192 * scaleY)
      ..lineTo(0 * scaleX, 192 * scaleY)
      ..close();
    canvas.drawPath(path4, paint4);

    // Layer 5: d="M0 158C104 140 192 172 282 152C336 140 368 148 390 160V192H0V158Z" fill="#061D63"
    final paint5 = Paint()
      ..color = AppColors.waveLayer5
      ..style = PaintingStyle.fill;
    final path5 = Path()
      ..moveTo(0 * scaleX, 158 * scaleY)
      ..cubicTo(
        104 * scaleX,
        140 * scaleY,
        192 * scaleX,
        172 * scaleY,
        282 * scaleX,
        152 * scaleY,
      )
      ..cubicTo(
        336 * scaleX,
        140 * scaleY,
        368 * scaleX,
        148 * scaleY,
        390 * scaleX,
        160 * scaleY,
      )
      ..lineTo(390 * scaleX, 192 * scaleY)
      ..lineTo(0 * scaleX, 192 * scaleY)
      ..close();
    canvas.drawPath(path5, paint5);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class FiveLayerWavesWidget extends StatelessWidget {
  final double height;

  const FiveLayerWavesWidget({super.key, this.height = 192});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      height: height,
      child: CustomPaint(painter: FiveLayerWavesPainter()),
    );
  }
}
