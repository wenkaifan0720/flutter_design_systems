// With stepsBesideDots, previous and next stand either side of the dots
// under the slides, clear of them, and stay put at the ends (faded there);
// by default they stand over the slides' sides.
import 'package:flutter_test/flutter_test.dart';
import 'package:frosted_ui/frosted_ui.dart';

Widget _viewer({required bool beside}) => FrostedApp(
  home: Center(
    child: SizedBox(
      width: 480,
      child: FrostedCarouselView(
        height: 300,
        stepsBesideDots: beside,
        children: [for (var i = 0; i < 4; i++) Center(child: Text('Slide $i'))],
      ),
    ),
  ),
);

void main() {
  testWidgets('beside the dots, clear of the slides', (tester) async {
    await tester.pumpWidget(_viewer(beside: true));
    await tester.pumpAndSettle();
    final slides = tester.getRect(find.text('Slide 0')).inflate(1);
    final dots = tester.getRect(find.byType(FrostedPageDots));
    final keys = find.byType(FrostedIconButton);
    expect(keys, findsNWidgets(2));
    final back = tester.getRect(keys.first);
    final on = tester.getRect(keys.last);
    expect(back.right, lessThanOrEqualTo(dots.left));
    expect(on.left, greaterThanOrEqualTo(dots.right));
    expect((back.center.dy - dots.center.dy).abs(), lessThan(1));
    expect(back.top, greaterThan(slides.bottom));
    // The first slide has none before it: the key stays, faded.
    expect(tester.widget<FrostedIconButton>(keys.first).onPressed, isNull);
    expect(tester.widget<FrostedIconButton>(keys.last).onPressed, isNotNull);
  });

  testWidgets('by default over the slides, none before the first', (
    tester,
  ) async {
    await tester.pumpWidget(_viewer(beside: false));
    await tester.pumpAndSettle();
    final keys = find.byType(FrostedIconButton);
    expect(keys, findsOneWidget);
    final dots = tester.getRect(find.byType(FrostedPageDots));
    expect(tester.getRect(keys.first).bottom, lessThan(dots.top));
  });
}
