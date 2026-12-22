import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// The bar's buttons never stand at the very top of a phone's window: under the status bar where there is one, else 24 points down, as iOS
// keeps them on an iPhone on its side.
void main() {
  for (final (size, top, at) in const [
    (Size(390, 844), 0.0, 24.0),
    (Size(390, 844), 47.0, 47.0),
    (Size(844, 390), 0.0, 24.0),
    (Size(1024, 768), 0.0, 10.0),
  ]) {
    testWidgets(
      'a ${size.width.toInt()} by ${size.height.toInt()} window with ${top.toInt()} above it: buttons from $at',
      (t) async {
        t.view
          ..devicePixelRatio = 1
          ..physicalSize = size;
        addTearDown(t.view.reset);
        await t.pumpWidget(
          MediaQuery(
            data: MediaQueryData(
              size: size,
              padding: EdgeInsets.only(top: top),
            ),
            child: Directionality(
              textDirection: TextDirection.ltr,
              child: GlassHost(
                child: Align(
                  alignment: Alignment.topCenter,
                  child: GlassNavigationBar(
                    title: const Text('Tasks'),
                    trailing: [
                      GlassButtonGroup(
                        items: [
                          GlassBarItem(
                            icon: const SizedBox.square(dimension: 20),
                            semanticLabel: 'Add',
                            onPressed: () {},
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        expect(t.getRect(find.byType(GlassButtonGroup)).top, closeTo(at, .5));
      },
    );
  }

  testWidgets(
    "on an iPad a large title starts where a list's rows do: 20 in on a page, 16 in a column",
    (t) async {
      const size = Size(1024, 768);
      t.view
        ..devicePixelRatio = 1
        ..physicalSize = size;
      addTearDown(t.view.reset);
      for (final (width, way, inset) in const [
        (1024.0, TextDirection.ltr, 20.0),
        (744.0, TextDirection.ltr, 20.0),
        (340.0, TextDirection.ltr, 16.0),
        (340.0, TextDirection.rtl, 16.0),
      ]) {
        await t.pumpWidget(
          MediaQuery(
            data: const MediaQueryData(size: size),
            child: Directionality(
              textDirection: way,
              child: GlassHost(
                child: Align(
                  alignment: AlignmentDirectional.topStart,
                  child: SizedBox(
                    width: width,
                    child: const GlassNavigationBar(
                      large: true,
                      title: Text('Projects'),
                    ),
                  ),
                ),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        final large = [
          for (final e in find.text('Projects').evaluate())
            t.getRect(find.byElementPredicate((other) => other == e)),
        ].reduce((a, b) => a.height > b.height ? a : b);
        expect(
          way == TextDirection.ltr ? large.left : size.width - large.right,
          inset,
          reason: '$width $way',
        );
      }
    },
  );
}
