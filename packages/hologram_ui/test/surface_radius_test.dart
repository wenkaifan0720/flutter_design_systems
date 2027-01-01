// A surface has the corner radius that it is given, also with a light of its own. The frame of a tour's step had small
// corners of its own round a rounder button.
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';

double _radiusOf(WidgetTester tester, Finder surface) => tester
    .renderObject<RenderHologramSurface>(
      find
          .descendant(
            of: surface,
            matching: find.byWidgetPredicate(
              (widget) => '${widget.runtimeType}' == '_SurfacePaint',
            ),
            matchRoot: true,
          )
          .first,
    )
    .light
    .radius;

void main() {
  testWidgets('with a light of its own', (tester) async {
    final light = HologramLight.of(
      HologramSurfaceKind.box,
      const {},
      colors: HologramThemeData.light().colors,
    );
    for (final (radius, expected) in [(12.0, 12.0), (null, light.radius)]) {
      await tester.pumpWidget(
        HologramApp(
          home: HologramSurface(
            light: light,
            radius: radius,
            child: const SizedBox.expand(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(_radiusOf(tester, find.byType(HologramSurface)), expected);
    }
  });

  for (final corner in [10.0, 4.0, 0.0]) {
    testWidgets('round a button with $corner in a tour', (tester) async {
      final key = GlobalKey();
      await tester.pumpWidget(
        HologramApp(
          theme: HologramThemeData.light().copyWith(controlRadius: corner),
          home: HologramTour(
            step: 0,
            onStepChanged: (_) {},
            steps: [
              HologramTourStep(
                target: key,
                title: const Text('Sort the shelf'),
              ),
            ],
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(40),
                child: HologramButton(
                  key: key,
                  onPressed: () {},
                  child: const Text('Sort'),
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final button = tester.getRect(find.byKey(key));
      final frame = find.byWidgetPredicate(
        (widget) => widget is HologramSurface && widget.light != null,
      );
      final around = tester.getRect(frame);
      expect(around.contains(button.topLeft), isTrue);
      // 6 away from it; less where the corners are less round.
      expect(_radiusOf(tester, frame), moreOrLessEquals(corner * 1.6));
    });
  }
}
