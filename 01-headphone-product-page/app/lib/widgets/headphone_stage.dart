import 'dart:math';
import 'dart:ui';

import 'package:flutter/physics.dart';
import 'package:material_ui/material_ui.dart';

import 'headphone_painter.dart';

/// The headphones in front of the big word. They float, spin when
/// the colour changes, and can be turned with a finger.
class HeadphoneStage extends StatefulWidget {
  const HeadphoneStage({
    super.key,
    required this.change,
    required this.body,
    required this.pad,
    required this.word,
  });

  /// Runs from 0 to 1 on every colour change.
  final Animation<double> change;
  final Color body;
  final Color pad;
  final Color word;

  @override
  State<HeadphoneStage> createState() => _HeadphoneStageState();
}

class _HeadphoneStageState extends State<HeadphoneStage>
    with TickerProviderStateMixin {
  late final _float = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2500),
  );
  late final _floatOffset = _ease(0, -10).animate(_float);

  late final _turn = TweenSequence([
    TweenSequenceItem(tween: _ease(0, 200), weight: 45),
    TweenSequenceItem(tween: _ease(200, 372), weight: 35),
    TweenSequenceItem(tween: _ease(372, 360), weight: 20),
  ]).animate(widget.change);

  late final _size = TweenSequence([
    TweenSequenceItem(tween: _ease(1, .82), weight: 45),
    TweenSequenceItem(tween: _ease(.82, 1.05), weight: 35),
    TweenSequenceItem(tween: _ease(1.05, 1), weight: 20),
  ]).animate(widget.change);

  late final _slide = TweenSequence([
    TweenSequenceItem(tween: _ease(0, -46), weight: 45),
    TweenSequenceItem(tween: _ease(-46, 0), weight: 55),
  ]).animate(widget.change);

  /// The angle from the finger, in degrees.
  late final _drag = AnimationController.unbounded(vsync: this);

  static final _spring = SpringDescription.withDurationAndBounce(
    duration: const Duration(milliseconds: 700),
    bounce: .45,
  );

  /// A tween that starts and ends softly.
  static Animatable<double> _ease(double begin, double end) {
    const curve = Cubic(.4, 0, .2, 1);
    return Tween(begin: begin, end: end).chain(CurveTween(curve: curve));
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Stand still for people who asked their phone for less motion.
    if (MediaQuery.disableAnimationsOf(context)) {
      _float.value = 0;
    } else if (!_float.isAnimating) {
      _float.repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _float.dispose();
    _drag.dispose();
    super.dispose();
  }

  void _turnWithFinger(DragUpdateDetails details) {
    _drag.value += details.delta.dx * .9;
  }

  void _springBack(DragEndDetails details) {
    final speed = details.velocity.pixelsPerSecond.dx;
    _drag.animateWith(SpringSimulation(_spring, _drag.value, 0, speed));
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onHorizontalDragStart: (_) => _drag.stop(),
      onHorizontalDragUpdate: _turnWithFinger,
      onHorizontalDragEnd: _springBack,
      child: _buildStage(),
    );
  }

  Widget _buildStage() {
    return FittedBox(
      child: SizedBox(
        width: 390,
        height: 432,
        child: Stack(
          alignment: Alignment.topCenter,
          children: [
            Positioned(
              top: 104,
              child: AnimatedBuilder(
                animation: _slide,
                builder: (context, child) => Transform.translate(
                  offset: Offset(_slide.value, 0),
                  child: child,
                ),
                child: _Word(color: widget.word),
              ),
            ),
            const Positioned(top: 398, child: _Shadow()),
            Positioned(top: 23, child: _buildHeadphones()),
          ],
        ),
      ),
    );
  }

  Widget _buildHeadphones() {
    return AnimatedBuilder(
      animation: Listenable.merge([_float, widget.change, _drag]),
      builder: (context, child) => Transform.translate(
        offset: Offset(0, _floatOffset.value),
        child: Transform(
          alignment: Alignment.center,
          transform: Matrix4.identity()
            ..setEntry(3, 2, -1 / 900)
            ..rotateY((_turn.value + _drag.value) * pi / 180)
            ..scaleByDouble(_size.value, _size.value, 1, 1),
          child: child,
        ),
      ),
      child: Transform.rotate(
        angle: -7 * pi / 180,
        child: RepaintBoundary(
          child: CustomPaint(
            size: HeadphonePainter.board * 1.1,
            painter: HeadphonePainter(body: widget.body, pad: widget.pad),
          ),
        ),
      ),
    );
  }
}

class _Word extends StatelessWidget {
  const _Word({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Text(
        'LOMA',
        textScaler: TextScaler.noScaling,
        style: TextStyle(
          fontFamily: 'Unbounded',
          fontWeight: FontWeight.w800,
          fontSize: 94,
          height: 120 / 94,
          letterSpacing: -4.7,
          color: color,
        ),
      ),
    );
  }
}

class _Shadow extends StatelessWidget {
  const _Shadow();

  @override
  Widget build(BuildContext context) {
    return ImageFiltered(
      imageFilter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
      child: Container(
        width: 206,
        height: 22,
        decoration: const ShapeDecoration(
          color: Color(0x47000000),
          shape: OvalBorder(),
        ),
      ),
    );
  }
}
