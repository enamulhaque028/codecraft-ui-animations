import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import 'data/colorways.dart';
import 'models/colorway.dart';
import 'widgets/add_to_bag_button.dart';
import 'widgets/bag_counter.dart';
import 'widgets/color_dot.dart';
import 'widgets/headphone_stage.dart';
import 'widgets/reveal_painter.dart';

class ProductScreen extends StatefulWidget {
  const ProductScreen({super.key});

  @override
  State<ProductScreen> createState() => _ProductScreenState();
}

class _ProductScreenState extends State<ProductScreen>
    with SingleTickerProviderStateMixin {
  Colorway _current = colorways.first;
  Colorway _previous = colorways.first;
  Offset _revealCenter = Offset.zero;
  int _bagCount = 0;
  bool _isAdded = false;
  Timer? _addedTimer;

  /// One controller runs the whole colour change.
  late final _change = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1050),
    value: 1,
  );

  late final _reveal = CurvedAnimation(
    parent: _change,
    curve: const Interval(0, .76, curve: Cubic(.6, 0, .2, 1)),
  );
  late final _inkChange = CurvedAnimation(
    parent: _change,
    curve: const Interval(.14, .48, curve: Curves.ease),
  );
  late final _bodyChange = CurvedAnimation(
    parent: _change,
    curve: const Interval(.27, .46, curve: Curves.ease),
  );

  @override
  void dispose() {
    _addedTimer?.cancel();
    _reveal.dispose();
    _inkChange.dispose();
    _bodyChange.dispose();
    _change.dispose();
    super.dispose();
  }

  void _pickColor(Colorway colorway, Offset center) {
    if (colorway == _current) return;
    setState(() {
      _previous = _current;
      _current = colorway;
      _revealCenter = center;
      _isAdded = false;
    });
    _change.forward(from: 0);
  }

  void _addToBag() {
    setState(() {
      _bagCount++;
      _isAdded = true;
    });
    _addedTimer?.cancel();
    _addedTimer = Timer(const Duration(milliseconds: 1600), () {
      setState(() => _isAdded = false);
    });
  }

  Color _mix(Color Function(Colorway c) shade, Animation<double> step) {
    return Color.lerp(shade(_previous), shade(_current), step.value)!;
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _change,
      builder: (context, _) => _buildPage(),
    );
  }

  Widget _buildPage() {
    final ink = _mix((c) => c.ink, _inkChange);
    final isInkLight = ink.computeLuminance() > .5;

    return AnnotatedRegion(
      value: isInkLight
          ? SystemUiOverlayStyle.light
          : SystemUiOverlayStyle.dark,
      child: Scaffold(
        backgroundColor: _current.background,
        body: CustomPaint(
          painter: RevealPainter(
            from: _previous.background,
            to: _current.background,
            center: _revealCenter,
            progress: _reveal.value,
          ),
          child: _buildContent(ink),
        ),
      ),
    );
  }

  Widget _buildContent(Color ink) {
    return SafeArea(
      minimum: const EdgeInsets.only(bottom: 20),
      child: Column(
        children: [
          _buildTopBar(ink),
          Expanded(
            flex: 3,
            child: HeadphoneStage(
              change: _change,
              body: _mix((c) => c.body, _bodyChange),
              pad: _mix((c) => c.pad, _bodyChange),
              word: _mix((c) => c.word, _bodyChange),
            ),
          ),
          Expanded(flex: 2, child: _buildDetails(ink)),
        ],
      ),
    );
  }

  Widget _buildTopBar(Color ink) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10, 8, 20, 0),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Back',
            onPressed: () => Navigator.maybePop(context),
            icon: Icon(Icons.arrow_back_ios_new, color: ink, size: 22),
          ),
          const Spacer(),
          BagCounter(count: _bagCount, color: ink),
        ],
      ),
    );
  }

  Widget _buildDetails(Color ink) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: DefaultTextStyle.merge(
        style: TextStyle(color: ink),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildTitle(),
            _buildColorPicker(ink),
            AddToBagButton(
              isAdded: _isAdded,
              color: ink,
              textColor: _mix((c) => c.onInk, _inkChange),
              onPressed: _addToBag,
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTitle() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.baseline,
          textBaseline: TextBaseline.alphabetic,
          children: [
            Expanded(
              child: Text(
                'Loma One',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -.5,
                ),
              ),
            ),
            Text(
              'Tk 18,500',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600),
            ),
          ],
        ),
        SizedBox(height: 4),
        Text(
          'Noise cancelling, 40-hour battery',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
        ),
      ],
    );
  }

  Widget _buildColorPicker(Color ink) {
    return Row(
      spacing: 8,
      children: [
        for (final colorway in colorways)
          ColorDot(
            name: colorway.name,
            color: colorway.background,
            ink: ink,
            isSelected: colorway == _current,
            onPick: (center) => _pickColor(colorway, center),
          ),
        Expanded(
          child: Text(
            _current.name,
            textAlign: TextAlign.end,
            style: const TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}
