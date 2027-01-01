import 'dart:math';
import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

/// Original mark: eight-point star (two squares) holding a crescent.
class Logo extends StatelessWidget {
  const Logo({super.key, this.size = 56});
  final double size;
  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: Size.square(size), painter: _LogoPainter());
}

class _LogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size s) {
    final c = s.center(Offset.zero);
    final r = s.width / 2;
    final square = Path()
      ..addRect(Rect.fromCircle(center: c, radius: r / sqrt2));
    final turn = Matrix4.translationValues(c.dx, c.dy, 0)
      ..multiply(Matrix4.rotationZ(pi / 4))
      ..multiply(Matrix4.translationValues(-c.dx, -c.dy, 0));
    final star = Path.combine(
        PathOperation.union, square, square.transform(turn.storage));
    canvas.drawPath(star, Paint()..color = emerald);
    canvas.drawPath(
        star,
        Paint()
          ..color = gold
          ..style = PaintingStyle.stroke
          ..strokeWidth = r * .06);
    Path circle(Offset o, double radius) =>
        Path()..addOval(Rect.fromCircle(center: o, radius: radius));
    canvas.drawPath(
        Path.combine(PathOperation.difference, circle(c, r * .42),
            circle(c + Offset(r * .17, -r * .08), r * .35)),
        Paint()..color = gold);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
