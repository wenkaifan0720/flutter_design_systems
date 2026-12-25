// The app's name at the head of an extended rail stands in a band as tall as an
// app bar's, and in larger text the band grows with it: the name is whole.
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hologram_ui/hologram_ui.dart';

void main() {
  testWidgets('the name at the head of a rail is whole in larger text', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(900, 700);
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.runAsync(hologramLoadFonts);
    final tops = <double, double>{};
    for (final scale in [1.0, 1.3, 2.0]) {
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      await tester.pumpWidget(
        HologramApp(
          debugShowCheckedModeBanner: false,
          home: Align(
            alignment: Alignment.centerLeft,
            child: HologramNavigationRail(
              extended: true,
              header: const Text('Shipping'),
              destinations: const [
                HologramDestination(icon: SizedBox(), label: 'Home'),
                HologramDestination(icon: SizedBox(), label: 'Search'),
              ],
              selectedIndex: 0,
              onDestinationSelected: (_) {},
            ),
          ),
        ),
      );
      await tester.pump(const Duration(seconds: 1));
      final name = tester.renderObject<RenderParagraph>(
        find.descendant(
          of: find.text('Shipping'),
          matching: find.byType(RichText),
        ),
      );
      expect(
        name.size.height,
        greaterThanOrEqualTo(name.textSize.height),
        reason: 'text at $scale',
      );
      tops[scale] = tester.getTopLeft(find.text('Home')).dy;
    }
    expect(tops[2.0], greaterThan(tops[1.0]!));
  });
}
