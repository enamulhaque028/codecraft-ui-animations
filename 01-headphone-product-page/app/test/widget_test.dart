import 'package:flutter_test/flutter_test.dart';
import 'package:loma_one/main.dart';
import 'package:loma_one/widgets/color_dot.dart';
import 'package:loma_one/widgets/headphone_painter.dart';
import 'package:material_ui/material_ui.dart';

// The headphones float forever, so the tests pump fixed times and never
// call pumpAndSettle.
void main() {
  HeadphonePainter headphones(WidgetTester tester) => tester
      .widgetList<CustomPaint>(find.byType(CustomPaint))
      .map((paint) => paint.painter)
      .whereType<HeadphonePainter>()
      .single;

  testWidgets('picking a colour changes the page and the headphones', (
    tester,
  ) async {
    await tester.pumpWidget(const LomaApp());
    expect(find.text('Tangerine'), findsOneWidget);

    await tester.tap(find.byType(ColorDot).at(1));
    await tester.pump();
    expect(headphones(tester).body, const Color(0xFFFF7A45));

    await tester.pump(const Duration(milliseconds: 1100));
    expect(find.text('Cobalt'), findsOneWidget);
    expect(headphones(tester).body, const Color(0xFF4D6BFF));
  });

  testWidgets('adding to the bag counts up and the button goes back', (
    tester,
  ) async {
    await tester.pumpWidget(const LomaApp());

    await tester.tap(find.text('Add to bag'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Added to bag'), findsOneWidget);
    expect(find.text('1'), findsOneWidget);

    await tester.pump(const Duration(milliseconds: 1600));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.text('Add to bag'), findsOneWidget);
  });

  testWidgets('headphones turn with the finger and spring back', (
    tester,
  ) async {
    await tester.pumpWidget(const LomaApp());
    final paint = find.byWidgetPredicate(
      (w) => w is CustomPaint && w.painter is HeadphonePainter,
    );
    double width() => tester.getRect(paint).width;
    final resting = width();

    final finger = await tester.startGesture(tester.getCenter(paint));
    await finger.moveBy(const Offset(30, 0));
    await finger.moveBy(const Offset(50, 0));
    await tester.pump();
    expect(width(), lessThan(resting * .9));

    await finger.up();
    await tester.pump();
    await tester.pump(const Duration(seconds: 3));
    expect(width(), closeTo(resting, 1));
  });

  testWidgets('fits a small phone', (tester) async {
    tester.view.devicePixelRatio = 2;
    tester.view.physicalSize = const Size(750, 1334);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const LomaApp());
    expect(tester.takeException(), isNull);
  });
}
