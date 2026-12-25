import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

// A bar that hides on scroll with a search under its title, as iOS 27.2's SwiftUI bar with toolbarMinimizationBehavior .onScrollDown and
// .searchable in its navigation bar's drawer: the search goes in first and the bar after it; one that is always there goes up with the bar
// to just under the status bar and stays.
void main() {
  setUpAll(loadGlass);

  late ScrollController scroll;
  setUp(() => scroll = ScrollController());
  tearDown(() => scroll.dispose());

  Future<void> show(WidgetTester t, {required bool stays}) async {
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
                controller: scroll,
                hidesOnScroll: true,
                searchStays: stays,
                search: const GlassToolbarSearch(),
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
              builder: (context, top) => ListView(
                controller: scroll,
                padding: EdgeInsets.only(top: top),
                children: [
                  for (var i = 0; i < 80; i++)
                    SizedBox(height: 68, child: Text('Walk $i')),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  bool there(WidgetTester t) =>
      find.text('Walks').hitTestable().evaluate().isNotEmpty;
  // The field's capsule.
  Rect field(WidgetTester t) => t.getRect(
    find
        .ancestor(
          of: find.byType(EditableText),
          matching: find.byType(DecoratedBox),
        )
        .last,
  );

  // The capsule's own fill: Apple's flat grey at rest, none once it is glass.
  int fill(WidgetTester t) {
    final box = t.widget<DecoratedBox>(
      find
          .ancestor(
            of: find.byType(EditableText),
            matching: find.byType(DecoratedBox),
          )
          .last,
    );
    return ((box.decoration as ShapeDecoration).color!.a * 255).round();
  }

  // A finger that moves the page [by] points, slowly, then lets go without throwing it.
  Future<void> pull(WidgetTester t, double by) async {
    final g = await t.startGesture(const Offset(200, 600));
    final steps = (by.abs() / 4).ceil();
    for (var i = 0; i < steps; i++) {
      await g.moveBy(Offset(0, -by / steps));
      await t.pump(const Duration(milliseconds: 16));
    }
    await t.pump(const Duration(milliseconds: 200));
    await g.up();
    await t.pumpAndSettle();
  }

  testWidgets(
    'a search that is always there goes up with the bar to under the status bar, and comes back down with it',
    (t) async {
      await show(t, stays: true);
      // Measured on Apple's: the field 116 to 160 under the bar, at 62 once the bar has gone.
      expect(field(t).top, moreOrLessEquals(116, epsilon: 1));
      await pull(t, 300);
      expect(there(t), isFalse);
      expect(field(t).top, moreOrLessEquals(62, epsilon: 1));
      await pull(t, -40);
      expect(there(t), isTrue);
      expect(field(t).top, moreOrLessEquals(116, epsilon: 1));
    },
  );

  testWidgets('a search that goes in leaves the bar to go after it', (t) async {
    await show(t, stays: false);
    await pull(t, 300);
    expect(there(t), isFalse);
    await pull(t, -40);
    expect(there(t), isTrue);
  });

  testWidgets(
    "a search that stays is flat till it has taken the bar's place, glass from there, and flat again at the top",
    (t) async {
      await show(t, stays: true);
      // Measured on Apple's: the third fill, flat, with no rim.
      expect(fill(t), 0x1F);
      // Rows go under it while the bar is still there: it stays flat.
      final g = await t.startGesture(const Offset(200, 600));
      for (var i = 0; i < 6; i++) {
        await g.moveBy(const Offset(0, -4));
        await t.pump(const Duration(milliseconds: 16));
      }
      expect(scroll.offset, greaterThan(20));
      expect(fill(t), 0x1F);
      await g.up();
      await t.pumpAndSettle();
      await pull(t, 300);
      expect(field(t).top, moreOrLessEquals(62, epsilon: 1));
      expect(fill(t), 0);
      // The bar back over rows, it stays glass, and turns flat again at the top.
      await pull(t, -40);
      expect(field(t).top, moreOrLessEquals(116, epsilon: 1));
      expect(fill(t), 0);
      await t.drag(find.byType(ListView), const Offset(0, 600));
      await t.pumpAndSettle();
      expect(scroll.offset, 0);
      expect(field(t).top, moreOrLessEquals(116, epsilon: 1));
      expect(fill(t), 0x1F);
    },
  );
}
