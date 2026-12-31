import 'package:flutter_test/flutter_test.dart';
import 'package:hyper_design_ui/hyper_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawBackdropScope;

// The glass over a page as a browser draws it: one blur each where the page
// moves behind it, and none where it stands still.
void main() {
  setUp(() => RawBackdropScope.debugShares = true);
  tearDown(() => RawBackdropScope.debugShares = null);

  testWidgets('a round piece may grow, and its corners with it', (t) async {
    for (final height in [40.0, 60.0, 140.0, 40.0]) {
      await t.pumpWidget(
        HyperApp(
          home: Center(
            child: SizedBox(
              width: 200,
              height: height,
              child: const HyperSurface(
                face: HyperFace(
                  fill: Color(0x80FFFFFF),
                  material: HyperMaterial.glass,
                  lift: HyperLift.high,
                  radius: 20,
                  smooth: HyperFace.soft,
                ),
              ),
            ),
          ),
        ),
      );
      expect(t.takeException(), isNull, reason: '$height high');
    }
    final cost = RawBackdropScope.debugFrame;
    expect(cost.blurs + cost.kept, greaterThan(0));
  });

  for (final onPicture in [false, true]) {
    testWidgets(
      'a page scrolls under its bars${onPicture ? ', on a picture' : ''}',
      (t) async {
        t.view
          ..devicePixelRatio = 1
          ..physicalSize = const Size(402, 780);
        addTearDown(t.view.reset);
        await t.pumpWidget(
          HyperApp(
            home: HyperScaffold(
              destinations: const [
                HyperDestination(
                  icon: HyperIcon(HyperIcons.home),
                  label: 'Today',
                ),
                HyperDestination(
                  icon: HyperIcon(HyperIcons.check),
                  label: 'Tasks',
                ),
              ],
              selectedIndex: 0,
              onDestinationSelected: (_) {},
              backdrop: onPicture
                  ? const HyperBackdrop(
                      shade: Color(0xFF2A4C80),
                      picture: ColoredBox(color: Color(0xFF4070B0)),
                    )
                  : null,
              body: CustomScrollView(
                slivers: [
                  const HyperSliverAppBar(title: Text('Today')),
                  HyperSliverPage(
                    sliver: SliverList.builder(
                      itemCount: 60,
                      itemBuilder: (context, i) =>
                          SizedBox(height: 40, child: Text('$i')),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        final page = t.state<ScrollableState>(find.byType(Scrollable).first);
        page.position.jumpTo(300);
        await t.pumpAndSettle();
        // The bar of places and, on a picture, the two of the page's head.
        for (var i = 0; i < 3; i++) {
          page.position.jumpTo(320.0 + 20 * i);
          await t.pump();
          final cost = RawBackdropScope.debugFrame;
          expect((cost.blurs, cost.alone), (onPicture ? 3 : 1, 0));
        }
        // Once the page has rested for long.
        await t.pump(const Duration(seconds: 5));
        for (var i = 0; i < 6; i++) {
          t.binding.scheduleFrame();
          await t.pump(const Duration(milliseconds: 16));
        }
        final still = RawBackdropScope.debugFrame;
        expect((still.blurs, still.alone), (0, 0));
      },
    );
  }
}
