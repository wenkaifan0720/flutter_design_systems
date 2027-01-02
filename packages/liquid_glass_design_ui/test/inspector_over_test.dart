import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// Facts beside a page, on an iPad (iPad Pro 11-inch, iPadOS 27.2, upright, 834 points wide): without the sidebar the page makes room for
// them, 554 points wide; beside a sidebar of 320 it stays as it is, 514 wide, a fifth darker, and they lie over its end, from 554 on. The
// bar's button for them stays where it was, over them, and puts them away.
void main() {
  final presses = <String>[];
  setUp(presses.clear);

  Future<void> show(
    WidgetTester t, {
    Size size = const Size(834, 1210),
    GlassDevice device = GlassDevice.mobile,
    bool open = false,
    bool side = true,
  }) async {
    await ready(t, size: size);
    var facts = open;
    await t.pumpWidget(
      GlassApp(
        device: device,
        home: GlassSplitView(
          columns: side
              ? GlassSplitColumns.automatic
              : GlassSplitColumns.detailOnly,
          sidebar: GlassSidebar<int>(
            title: const Text('Places'),
            value: 0,
            onChanged: (_) {},
            sections: const [
              GlassSidebarSection(
                items: [
                  GlassSidebarItem(
                    value: 0,
                    icon: SizedBox.square(dimension: 16),
                    label: Text('Coast'),
                  ),
                ],
              ),
            ],
          ),
          detail: StatefulBuilder(
            builder: (context, set) => GlassInspector(
              open: facts,
              onOpenChanged: (on) {
                presses.add('facts $on');
                set(() => facts = on);
              },
              inspector: const SizedBox.expand(key: Key('facts')),
              child: Stack(
                children: [
                  SafeArea(
                    child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () => presses.add('page'),
                      child: const SizedBox.expand(key: Key('page')),
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: GlassNavigationBar(
                      title: const Text('Place'),
                      trailing: [
                        GlassButtonGroup(
                          items: [
                            GlassBarItem(
                              icon: const SizedBox.square(dimension: 20),
                              semanticLabel: 'Facts',
                              onPressed: () => set(() => facts = !facts),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  (double, double) across(WidgetTester t, String key) {
    final r = t.getRect(find.byKey(Key(key)));
    return (r.left, r.right);
  }

  // How dark the page is, 0 to 1, by what lies on it.
  double shade(WidgetTester t) {
    final shades = [
      for (final e
          in find
              .descendant(
                of: find.byType(GlassInspector),
                matching: find.byType(ColoredBox),
              )
              .evaluate())
        if ((e.widget as ColoredBox).color case final c
            when c.withValues(alpha: 1) == const Color(0xFF000000))
          c.a,
    ];
    return shades.isEmpty ? 0 : shades.first;
  }

  Future<void> facts(WidgetTester t) async {
    await t.tap(find.bySemanticsLabel('Facts'));
    await t.pumpAndSettle();
  }

  // How much of the bar's small title shows, 0 to 1.
  double title(WidgetTester t) {
    final box = t.renderObject(
      find.byWidgetPredicate((w) => '${w.runtimeType}' == '_GoesUnder'),
    );
    return switch (box.debugLayer) {
      OpacityLayer(:final alpha?) => alpha / 255,
      _ => 1,
    };
  }

  testWidgets(
    'beside a sidebar the facts lie over the page, which stays as it is and gets darker; a title under them goes',
    (t) async {
      await show(t);
      expect(across(t, 'page'), (320, 834));
      expect(title(t), 1);
      final button = t.getRect(find.bySemanticsLabel('Facts'));
      await facts(t);
      expect(across(t, 'page'), (320, 834));
      expect(across(t, 'facts'), (554, 834));
      expect(shade(t), moreOrLessEquals(.2, epsilon: .002));
      expect(title(t), 0);
      expect(t.getRect(find.bySemanticsLabel('Facts')), button);
      // The bar's button puts them away.
      await facts(t);
      expect(find.byKey(const Key('facts')), findsNothing);
      expect(shade(t), 0);
      expect(title(t), 1);
    },
  );

  testWidgets('a tap beside them puts them away and does nothing else', (
    t,
  ) async {
    await show(t);
    await facts(t);
    await t.tapAt(const Offset(434, 700));
    await t.pumpAndSettle();
    expect(presses, ['facts false']);
    expect(find.byKey(const Key('facts')), findsNothing);
    await t.tapAt(const Offset(434, 700));
    expect(presses, ['facts false', 'page']);
  });

  testWidgets(
    'without the sidebar the page makes room; Show Sidebar lays them over it, with no step on the way',
    (t) async {
      await show(t, side: false, open: true);
      expect(across(t, 'page'), (0, 554));
      expect(shade(t), 0);
      await t.tap(find.bySemanticsLabel('Show Sidebar'));
      await t.pump();
      var (left, right) = across(t, 'page');
      var dark = 0.0;
      for (var i = 0; i < 40; i++) {
        await t.pump(const Duration(milliseconds: 16));
        final (l, r) = across(t, 'page');
        expect(l, inInclusiveRange(left - .01, left + 60));
        expect(r, inInclusiveRange(right - .01, right + 60));
        expect(shade(t), greaterThanOrEqualTo(dark - .001));
        (left, right, dark) = (l, r, shade(t));
      }
      await t.pumpAndSettle();
      expect(across(t, 'page'), (320, 834));
      expect(shade(t), moreOrLessEquals(.2, epsilon: .002));
    },
  );

  testWidgets(
    'where the page keeps 320 points, and with a Mac\'s sizes, it makes room for them',
    (t) async {
      for (final (wide, device, end) in [
        (1210.0, GlassDevice.mobile, 930.0),
        (920.0, GlassDevice.mobile, 640.0),
        (919.0, GlassDevice.mobile, 919.0),
        (700.0, GlassDevice.desktop, 420.0),
      ]) {
        await show(t, size: Size(wide, 834), device: device, open: true);
        expect(across(t, 'page').$2, end, reason: '$wide');
      }
    },
  );
}
