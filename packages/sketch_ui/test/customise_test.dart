import 'package:flutter_test/flutter_test.dart';
import 'package:sketch_ui/sketch_ui.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  test('the body face alone keeps the hand on the labels', () {
    final own = SketchThemeData.from(
      brightness: Brightness.light,
      typeface: const RawTypeface(family: 'Inter'),
    ).textTheme;
    final sketch = SketchThemeData.light().textTheme;
    expect(own.body.fontFamily, 'Inter');
    expect(own.label.fontFamily, sketch.label.fontFamily);
    expect(own.headline.fontFamily, sketch.headline.fontFamily);
    expect(own.label.fontSize, sketch.label.fontSize);
    expect(own.handCapHeightFactor, sketch.handCapHeightFactor);
  });

  test('the hand face sets the labels, and the fallback follows both', () {
    final own = SketchThemeData.from(
      brightness: Brightness.light,
      handTypeface: const RawTypeface(family: 'Marker'),
      fontFamilyFallback: const ['Noto Sans JP'],
    ).textTheme;
    expect(own.label.fontFamily, 'Marker');
    expect(own.label.fontFamilyFallback, contains('Noto Sans JP'));
    expect(own.body.fontFamilyFallback, contains('Noto Sans JP'));
    // Sketch's own reading face keeps its Arabic before the app's fallback.
    expect(own.body.fontFamilyFallback!.last, 'Noto Sans JP');
  });

  test("a face's capitals are its typeface's, Sketch's by default", () {
    final sketch = SketchThemeData.light().textTheme;
    expect(sketch.handTypeface, SketchTextTheme.caveat);
    expect(sketch.typeface, SketchTextTheme.shantellSans);
    final own = SketchTextTheme.from(
      SketchColors.light,
      typeface: const RawTypeface(family: 'Inter', capHeight: 0.728),
    );
    expect(own.textCapHeightFactor, 0.728);
    expect(own.handCapHeightFactor, sketch.handCapHeightFactor);
    // Caveat falls back to the app's reading face for what it lacks.
    expect(own.label.fontFamilyFallback!.first, 'Inter');
  });

  test("a style's corners draw each as given", () {
    final theme = SketchThemeData.light();
    const size = Size(120, 40);
    final one = theme
        .radiiFor(
          const RawCorners.all(RawCorner.none),
          size,
          override: const RawCorners(topEnd: RawCorner.full),
        )
        .resolve(TextDirection.ltr);
    expect(one.topRight.x, 20);
    expect(one.topLeft, Radius.zero);
    expect(one.bottomLeft, Radius.zero);
    expect(one.bottomRight, Radius.zero);
    final two = theme
        .radiiFor(
          const RawCorners.all(RawCorner.none),
          size,
          override: const RawCorners(
            bottomStart: RawCorner.none,
            bottomEnd: RawCorner.full,
          ),
        )
        .resolve(TextDirection.rtl);
    // Right to left, the end is the left.
    expect(two.bottomLeft.x, 20);
    expect(two.bottomRight, Radius.zero);
  });

  testWidgets('a toast with an action stays at least 10 s', (tester) async {
    late BuildContext page;
    await tester.pumpWidget(
      SketchApp(
        home: Builder(
          builder: (context) {
            page = context;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    showSketchToast(
      page,
      'Moved to Read',
      actionLabel: 'Undo',
      onAction: () {},
    );
    await tester.pump();
    await tester.pump(const Duration(seconds: 6));
    expect(find.text('Moved to Read'), findsOneWidget);
    await tester.pump(const Duration(seconds: 5));
    await tester.pumpAndSettle();
    expect(find.text('Moved to Read'), findsNothing);
  });

  testWidgets('a segment takes a tap anywhere in its box, to the frame', (
    tester,
  ) async {
    var chosen = {'day'};
    await tester.pumpWidget(
      SketchApp(
        home: SketchScreen(
          body: StatefulBuilder(
            builder: (context, set) => SketchSegmentedButton<String>(
              segments: const [
                SketchSegment(value: 'day', label: 'Day'),
                SketchSegment(value: 'night', label: 'Night'),
              ],
              selected: chosen,
              onSelectionChanged: (v) => set(() => chosen = v),
            ),
          ),
        ),
      ),
    );
    final box = tester.getRect(find.byType(SketchSegmentedButton<String>));
    expect(box.height, greaterThanOrEqualTo(40));
    await tester.tapAt(Offset(box.right - 12, box.top + 0.5));
    await tester.pump();
    expect(chosen, {'night'});
    await tester.tapAt(Offset(box.left + 12, box.bottom - 0.5));
    await tester.pump();
    expect(chosen, {'day'});
  });
}
