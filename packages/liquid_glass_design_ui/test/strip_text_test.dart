import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// The strip along the top at each text size, against a SwiftUI TabView on the iPadOS 27.2 simulator, an iPad Pro 13-inch in
// landscape: the names, and Show Sidebar.
void main() {
  const names = ['Today', 'Tasks', 'Time', 'Settings'];

  Future<void> strip(WidgetTester t, double scale, {bool mac = false}) async {
    t.view
      ..physicalSize = const Size(1376, 1032)
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: const Size(1376, 1032),
          textScaler: TextScaler.linear(scale),
        ),
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: GlassScope(
            child: (mac ? GlassSizes.desktop : GlassSizes.touch)(
              child: Align(
                alignment: Alignment.topCenter,
                child: GlassTabBar.strip(
                  tabs: [for (final name in names) GlassTab(label: name)],
                  index: 0,
                  onChanged: (_) {},
                  onShowSidebar: () {},
                ),
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  double size(WidgetTester t, String name) =>
      t.widget<Text>(find.text(name).first).style!.fontSize!;

  testWidgets(
    'it grows with the text from 17 points to 21: 44, 46.5 and 49 high, Show Sidebar 56 to 61.5 wide, no further past it',
    (t) async {
      for (final (scale, name, high, key) in [
        (.8, 17.0, 44.0, 56.0),
        (1.0, 17.0, 44.0, 56.0),
        (19 / 17, 19.0, 46.5, 58.75),
        (21 / 17, 21.0, 49.0, 61.5),
        (2.0, 21.0, 49.0, 61.5),
      ]) {
        await strip(t, scale);
        expect(size(t, 'Today'), closeTo(name, .001), reason: '$scale');
        expect(
          t.getSize(find.byType(GlassTabBar)).height,
          closeTo(high, .001),
          reason: '$scale',
        );
        expect(
          t.getSize(find.bySemanticsLabel('Show Sidebar')).width,
          closeTo(key, .001),
          reason: '$scale',
        );
      }
    },
  );

  testWidgets(
    "with a Mac's sizes it is as high as a bar's keys and grows as far in proportion",
    (t) async {
      for (final (scale, name, high, key) in [
        (.8, 13.0, 36.0, 46.0),
        (1.0, 13.0, 36.0, 46.0),
        (15 / 13, 15.0, 38.5, 48.75),
        (2.0, 13 * 21 / 17, 36 + 52 / 17 * 1.25, 46 + 52 / 17 * 1.375),
      ]) {
        await strip(t, scale, mac: true);
        expect(size(t, 'Today'), closeTo(name, .001), reason: '$scale');
        expect(
          t.getSize(find.byType(GlassTabBar)).height,
          closeTo(high, .001),
          reason: '$scale',
        );
        expect(
          t.getSize(find.bySemanticsLabel('Show Sidebar')).width,
          closeTo(key, .001),
          reason: '$scale',
        );
      }
    },
  );

  testWidgets("Show Sidebar's symbol grows as the names do", (t) async {
    // The window it draws: 23 by 18 with corners of 3.6 in a bar, and .78 of that on a strip.
    for (final (mac, scale, grown) in [
      (false, 1.0, 1.0),
      (false, 19 / 17, 19 / 17),
      (false, 2.0, 21 / 17),
      (true, 1.0, 36 / 44),
      (true, 2.0, 36 / 44 * 21 / 17),
    ]) {
      await strip(t, scale, mac: mac);
      final symbol = find.byWidgetPredicate(
        (w) => w.runtimeType.toString() == 'SidebarGlyph',
      );
      expect(
        t.renderObject(symbol),
        paints..something((method, arguments) {
          if (method != #drawRRect) return false;
          final window = arguments.first as RRect;
          expect(
            window.width,
            closeTo(.78 * 23 * grown, .001),
            reason: '$mac $scale',
          );
          expect(
            window.height,
            closeTo(.78 * 18 * grown, .001),
            reason: '$mac $scale',
          );
          expect(
            window.tlRadiusX,
            closeTo(.78 * 3.6 * grown, .001),
            reason: '$mac $scale',
          );
          return true;
        }),
      );
    }
  });

  for (final mac in [false, true]) {
    testWidgets(
      'at 200% nothing in it is cut, ${mac ? "a Mac's sizes" : "an iPad's"}',
      (t) async {
        await strip(t, 2, mac: mac);
        // Each name as it is drawn, on the strip and in the lens over the chosen one.
        for (final name in names) {
          for (final words
              in find
                  .text(name)
                  .evaluate()
                  .map((e) => e.renderObject! as RenderParagraph)) {
            expect(words.didExceedMaxLines, isFalse, reason: name);
            expect(
              words.size.width,
              greaterThanOrEqualTo(
                words.getMaxIntrinsicWidth(double.infinity) - .01,
              ),
              reason: name,
            );
          }
        }
        expect(t.takeException(), isNull);
      },
    );
  }
}
