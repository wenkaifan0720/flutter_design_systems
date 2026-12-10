// The round-2 state audit (F19): a 200 px finger swipe across a 350 px
// slide turned every other look's carousel and left Neumorphism's on its
// first slide. Its slide stands 18 px in from each side of its page, room for
// the relief, and the page turned at half the page (193 px), not half the
// slide (175 px). The reach is now the slide's padding in the page (ui_core's
// RawCarousel.slidePadding), and a slow swipe turns past half the slide.
import 'package:flutter/gestures.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

Widget _app(ValueChanged<int> onChanged, TextDirection direction) =>
    NeumorphicApp(
      home: Directionality(
        textDirection: direction,
        child: Center(
          // A 386 px strip: a 350 px slide and its 18 px reach each side.
          child: SizedBox(
            width: 386,
            child: NeumorphicCarouselView(
              semanticLabel: 'Slides',
              onChanged: onChanged,
              children: [for (var i = 0; i < 3; i++) Text('Slide $i')],
            ),
          ),
        ),
      ),
    );

/// A finger drawn [distance] px toward the next slide, slowly (no fling).
Future<void> _swipe(
  WidgetTester tester,
  double distance,
  TextDirection direction,
) async {
  final sign = direction == TextDirection.ltr ? -1.0 : 1.0;
  final start = tester.getCenter(find.byType(NeumorphicCarouselView));
  final finger = await tester.startGesture(
    start,
    kind: PointerDeviceKind.touch,
  );
  const steps = 40;
  for (var i = 0; i < steps; i++) {
    await finger.moveBy(Offset(sign * distance / steps, 0));
    await tester.pump(const Duration(milliseconds: 40));
  }
  // Held still before the lift, as a slow swipe ends: no fling.
  await tester.pump(const Duration(milliseconds: 300));
  await finger.up();
  await tester.pumpAndSettle();
}

void main() {
  for (final direction in TextDirection.values) {
    testWidgets('a 200 px swipe turns the page (${direction.name})', (
      tester,
    ) async {
      final pages = <int>[];
      await tester.pumpWidget(_app(pages.add, direction));
      await tester.pumpAndSettle();
      await _swipe(tester, 200, direction);
      expect(pages, [1]);
      expect(find.text('Slide 1').hitTestable(), findsOneWidget);
    });

    testWidgets(
      'a swipe short of half the slide springs back (${direction.name})',
      (tester) async {
        final pages = <int>[];
        await tester.pumpWidget(_app(pages.add, direction));
        await tester.pumpAndSettle();
        await _swipe(tester, 170, direction);
        expect(pages, isEmpty);
        expect(find.text('Slide 0').hitTestable(), findsOneWidget);
      },
    );
  }
}
