import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

final _iPhone = TargetPlatformVariant.only(TargetPlatform.iOS);

// Whether a search under the title is there at first, as iOS 27.2's SwiftUI .searchable in a navigation bar's drawer (.automatic): under
// an inline title it is out at rest, with a long list and a short one alike; under a large title over a page that scrolls (and with UIKit's
// search controller under either title) it lies hidden until the page is pulled.
void main() {
  setUpAll(loadGlass);

  late ScrollController scroll;
  setUp(() => scroll = ScrollController());
  tearDown(() => scroll.dispose());

  Future<void> show(
    WidgetTester t, {
    required bool large,
    int rows = 40,
  }) async {
    t.view
      ..physicalSize = const Size(402, 874) * 3
      ..devicePixelRatio = 3;
    addTearDown(t.view.reset);
    await t.pumpWidget(
      GlassApp(
        home: Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(
              padding: const EdgeInsets.only(top: 62, bottom: 34),
              viewPadding: const EdgeInsets.only(top: 62, bottom: 34),
            ),
            child: GlassBarRoom(
              bar: GlassNavigationBar(
                title: const Text('Walks'),
                large: large,
                controller: scroll,
                search: const GlassToolbarSearch(),
              ),
              builder: (context, top) => ListView(
                controller: scroll,
                padding: EdgeInsets.only(top: top),
                children: [
                  for (var i = 0; i < rows; i++)
                    SizedBox(height: 44, child: Text('Walk $i')),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Rect field(WidgetTester t) => t.getRect(
    find
        .ancestor(
          of: find.byType(EditableText),
          matching: find.byType(DecoratedBox),
        )
        .last,
  );
  double rowsTop(WidgetTester t) => t.getTopLeft(find.text('Walk 0')).dy;

  testWidgets(
    'under a small title it is out at first, flat, and goes in as the page is scrolled',
    (t) async {
      await show(t, large: false);
      // Measured on Apple's: the field 116 to 160, the first row under it.
      expect(field(t).top, moreOrLessEquals(116, epsilon: 1));
      expect(field(t).height, 44);
      expect(rowsTop(t), greaterThanOrEqualTo(160));
      final box = t.widget<DecoratedBox>(
        find
            .ancestor(
              of: find.byType(EditableText),
              matching: find.byType(DecoratedBox),
            )
            .last,
      );
      expect(
        (box.decoration as ShapeDecoration).color!.a,
        closeTo(0x1F / 255, .002),
      );
      await t.drag(find.byType(ListView), const Offset(0, -150));
      await t.pumpAndSettle();
      expect(field(t).height, 0);
      expect(scroll.offset, greaterThan(40));
      // Back at the top it stays in, till a pull brings it out.
      await t.drag(find.byType(ListView), const Offset(0, 400));
      await t.pumpAndSettle();
      expect(field(t).height, 44);
    },
    variant: _iPhone,
  );

  testWidgets('under a small title over a short list it is out at first too', (
    t,
  ) async {
    await show(t, large: false, rows: 3);
    expect(field(t).height, 44);
  }, variant: _iPhone);

  testWidgets('under a large title it lies hidden till the page is pulled', (
    t,
  ) async {
    await show(t, large: true);
    expect(field(t).height, 0);
    await t.drag(find.byType(ListView), const Offset(0, 90));
    await t.pumpAndSettle();
    expect(field(t).height, 44);
  }, variant: _iPhone);
}
