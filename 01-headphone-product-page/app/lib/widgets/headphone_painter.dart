import 'package:flutter/rendering.dart';

const _white = Color(0xFFFFFFFF);
const _black = Color(0xFF000000);

/// Draws the Loma One. All numbers are on a 320 x 340 drawing board.
class HeadphonePainter extends CustomPainter {
  const HeadphonePainter({required this.body, required this.pad});

  static const board = Size(320, 340);

  final Color body;
  final Color pad;

  // Light from the top left, shade at the bottom right.
  static final _faceLight = RadialGradient(
    center: const Alignment(-.36, -.56),
    radius: .9,
    colors: [
      _white.withValues(alpha: .62),
      _white.withValues(alpha: .08),
      _black.withValues(alpha: .34),
    ],
    stops: const [0, .38, 1],
  );

  // The dish curves inwards, so its light comes from the other side.
  static final _dishLight = RadialGradient(
    center: const Alignment(.36, .64),
    radius: .95,
    colors: [
      _white.withValues(alpha: .36),
      _white.withValues(alpha: 0),
      _black.withValues(alpha: .36),
    ],
    stops: const [0, .45, 1],
  );

  static final _bandLight = LinearGradient(
    colors: [
      _black.withValues(alpha: .2),
      _white.withValues(alpha: .4),
      _white.withValues(alpha: 0),
      _black.withValues(alpha: .32),
    ],
    stops: const [0, .35, .7, 1],
  );

  static const _steel = LinearGradient(
    colors: [Color(0xFF8B8F98), Color(0xFFFBFCFF), Color(0xFF777B85)],
    stops: [0, .4, 1],
  );

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / board.width, size.height / board.height);
    _farCup(canvas);
    _band(canvas);
    _nearCup(canvas);
  }

  void _farCup(Canvas canvas) {
    _oval(canvas, 259, 222, 40, 63, body);
    _oval(canvas, 259, 222, 40, 63, _black.withValues(alpha: .26));
    _oval(canvas, 243, 224, 38, 60, pad);
    _litOval(canvas, 243, 224, 38, 60, _faceLight, opacity: .5);
    _oval(canvas, 238, 225, 20, 38, _black.withValues(alpha: .5));
    _steelRod(canvas, const Rect.fromLTWH(249, 120, 11, 50));
  }

  void _band(Canvas canvas) {
    final cushion = Path()
      ..moveTo(112, 140)
      ..cubicTo(112, 48, 240, 36, 244, 134);
    final band = Path()
      ..moveTo(97, 140)
      ..cubicTo(88, 14, 262, -4, 255, 134);
    final shine = Path()
      ..moveTo(93, 118)
      ..cubicTo(96, 34, 196, 12, 232, 62);

    canvas.drawPath(cushion, _stroke(17)..color = pad);
    canvas.drawPath(band, _stroke(25)..color = body);
    canvas.drawPath(
      band,
      _stroke(25)
        ..shader = _bandLight.createShader(
          const Rect.fromLTRB(95, 38, 256, 140),
        ),
    );
    canvas.drawPath(
      shine,
      _stroke(3)..color = _white.withValues(alpha: .5),
    );
  }

  void _nearCup(Canvas canvas) {
    _steelRod(canvas, const Rect.fromLTWH(91, 134, 13, 42));

    // Cushion
    _oval(canvas, 132, 240, 62, 80, pad);
    _ring(canvas, 136, 240, 58, 76, 3, .14);

    // Shell: a dark edge, then the lit face, then the dish
    _oval(canvas, 112, 238, 67, 84, body);
    _oval(canvas, 112, 238, 67, 84, _black.withValues(alpha: .3));
    _oval(canvas, 99, 236, 66, 83, body);
    _litOval(canvas, 99, 236, 66, 83, _faceLight);
    _oval(canvas, 95, 236, 46, 60, body);
    _litOval(canvas, 95, 236, 46, 60, _dishLight);
    _ring(canvas, 95, 236, 46, 60, 1.5, .45);

    // The "L" and the power light
    final letter = Path()
      ..moveTo(86, 216)
      ..lineTo(86, 250)
      ..arcToPoint(
        const Offset(92, 256),
        radius: const Radius.circular(6),
        clockwise: false,
      )
      ..lineTo(106, 256);
    canvas.drawPath(
      letter,
      _stroke(7)
        ..shader = _steel.createShader(
          const Rect.fromLTRB(86, 216, 106, 256),
        ),
    );
    canvas.drawCircle(const Offset(125, 306), 3, Paint()..color = _white);
  }

  Paint _stroke(double width) => Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = width
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void _oval(
    Canvas canvas,
    double x,
    double y,
    double rx,
    double ry,
    Color color,
  ) {
    canvas.drawOval(
      Rect.fromLTRB(x - rx, y - ry, x + rx, y + ry),
      Paint()..color = color,
    );
  }

  void _ring(
    Canvas canvas,
    double x,
    double y,
    double rx,
    double ry,
    double width,
    double opacity,
  ) {
    canvas.drawOval(
      Rect.fromLTRB(x - rx, y - ry, x + rx, y + ry),
      _stroke(width)..color = _white.withValues(alpha: opacity),
    );
  }

  /// A circle stretched into an oval, so the light stretches with it.
  void _litOval(
    Canvas canvas,
    double x,
    double y,
    double rx,
    double ry,
    Gradient light, {
    double opacity = 1,
  }) {
    canvas.save();
    canvas.translate(x, y);
    canvas.scale(rx, ry);
    canvas.drawCircle(
      Offset.zero,
      1,
      Paint()
        ..color = _black.withValues(alpha: opacity)
        ..shader = light.createShader(const Rect.fromLTRB(-1, -1, 1, 1)),
    );
    canvas.restore();
  }

  void _steelRod(Canvas canvas, Rect rect) {
    canvas.drawRRect(
      RRect.fromRectAndRadius(rect, const Radius.circular(4)),
      Paint()..shader = _steel.createShader(rect),
    );
  }

  @override
  bool shouldRepaint(HeadphonePainter old) =>
      old.body != body || old.pad != pad;
}
