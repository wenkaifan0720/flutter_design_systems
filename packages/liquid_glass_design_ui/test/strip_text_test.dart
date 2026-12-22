import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// The strip along the top at each text size, against a SwiftUI TabView on the iPadOS 27.2 simulator, an iPad Pro 13-inch in
// landscape: the names, and Show Sidebar.
void main() {
  const names = ['Today', 'Tasks', 'Time', 'Settings'];

  Future<void> strip(WidgetTester t, double scale) async {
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

  testWidgets('at 200% nothing in it is cut', (t) async {
    await strip(t, 2);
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
  });
}
