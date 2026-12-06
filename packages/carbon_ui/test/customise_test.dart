import 'package:flutter_test/flutter_test.dart';
import 'package:carbon_ui/carbon_ui.dart';
import 'package:ui_core/ui_core.dart';

void main() {
  test("an app's face sets every role, at Carbon's sizes", () {
    final own = CarbonThemeData.from(
      brightness: Brightness.light,
      typeface: const RawTypeface(family: 'Inter'),
    ).textTheme;
    final carbon = CarbonThemeData.light().textTheme;
    expect(own.body01.fontFamily, 'Inter');
    expect(own.label01.fontFamily, 'Inter');
    expect(own.heading04.fontFamily, 'Inter');
    expect(own.label01.fontSize, carbon.label01.fontSize);
    expect(own.body01.fontSize, carbon.body01.fontSize);
  });

  test("the app's fallback follows the face", () {
    final own = CarbonThemeData.from(
      brightness: Brightness.light,
      typeface: const RawTypeface(family: 'Georgia'),
      fontFamilyFallback: const ['Noto Sans JP'],
    ).textTheme;
    expect(own.label01.fontFamilyFallback, contains('Noto Sans JP'));
    expect(own.body01.fontFamilyFallback, contains('Noto Sans JP'));
  });

  test("a face's capitals are its typeface's, Carbon's by default", () {
    final carbon = CarbonThemeData.light().textTheme;
    expect(carbon.typeface, CarbonTextTheme.plexSans);
    final own = CarbonTextTheme.from(
      CarbonColors.light,
      typeface: const RawTypeface(family: 'Inter', capHeight: 0.728),
    );
    expect(own.textCapHeightFactor, 0.728);
  });

  test("a style's corners draw each as given", () {
    final theme = CarbonThemeData.light();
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
      CarbonApp(
        home: Builder(
          builder: (context) {
            page = context;
            return const SizedBox.expand();
          },
        ),
      ),
    );
    showCarbonToast(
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
      CarbonApp(
        home: CarbonScreen(
          body: StatefulBuilder(
            builder: (context, set) => CarbonSegmentedButton<String>(
              segments: const [
                CarbonSegment(value: 'day', label: 'Day'),
                CarbonSegment(value: 'night', label: 'Night'),
              ],
              selected: chosen,
              onSelectionChanged: (v) => set(() => chosen = v),
            ),
          ),
        ),
      ),
    );
    final box = tester.getRect(find.byType(CarbonSegmentedButton<String>));
    expect(box.height, greaterThanOrEqualTo(40));
    await tester.tapAt(Offset(box.right - 12, box.top + 0.5));
    await tester.pump();
    expect(chosen, {'night'});
    await tester.tapAt(Offset(box.left + 12, box.bottom - 0.5));
    await tester.pump();
    expect(chosen, {'day'});
  });
}
