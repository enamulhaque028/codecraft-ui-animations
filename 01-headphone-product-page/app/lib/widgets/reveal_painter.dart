import 'dart:math';

import 'package:flutter/rendering.dart';

/// Fills the page with [from], then grows a circle of [to].
class RevealPainter extends CustomPainter {
  const RevealPainter({
    required this.from,
    required this.to,
    required this.center,
    required this.progress,
  });

  final Color from;
  final Color to;
  final Offset center;

  /// 0 = no circle, 1 = the circle covers the whole page.
  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = from);
    final radius = _farthestCorner(size) * progress;
    canvas.drawCircle(center, radius, Paint()..color = to);
  }

  /// How far it is from [center] to the corner farthest away.
  double _farthestCorner(Size size) {
    final x = max(center.dx, size.width - center.dx);
    final y = max(center.dy, size.height - center.dy);
    return Offset(x, y).distance;
  }

  @override
  bool shouldRepaint(RevealPainter old) =>
      old.progress != progress || old.from != from || old.to != to;
}
