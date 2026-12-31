import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// A screen reader reads a page's bar, then the page, however wide the page is. Left to where things lie, a wide page came before the buttons
// at its bar's end and before its title, and a page that made room for another beside it changed places with its bar.
void main() {
  Widget page({bool desktop = false}) {
    final page = Stack(
      children: [
        ListView(
          children: [
            const SizedBox(height: 100),
            for (var i = 0; i < 6; i++)
              GlassListRow(title: Text('Row $i'), onTap: () {}),
          ],
        ),
        Align(
          alignment: Alignment.topCenter,
          child: GlassNavigationBar(
            title: const Text('Tasks'),
            leading: [
              GlassButtonGroup(items: [GlassBarItem.back(onPressed: () {})]),
            ],
            trailing: [
              GlassButtonGroup(
                items: [
                  for (final name in ['Add', 'Search'])
                    GlassBarItem(
                      icon: const SizedBox.square(dimension: 20),
                      semanticLabel: name,
                      onPressed: () {},
                    ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
    return desktop ? GlassSizes.desktop(child: page) : page;
  }

  for (final (width, desktop) in [
    (390.0, false),
    (834.0, false),
    (1194.0, false),
    (478.0, true),
    (1060.0, true),
    (1900.0, true),
  ]) {
    testWidgets(
      'the bar before the page, $width wide${desktop ? ' on a Mac' : ''}',
      (t) async {
        final reader = t.ensureSemantics();
        await ready(t, size: Size(width, 800));
        await t.pumpWidget(
          GlassApp(
            debugShowCheckedModeBanner: false,
            home: page(desktop: desktop),
          ),
        );
        await t.pump(const Duration(seconds: 1));
        final read = [
          for (final node in t.semantics.simulatedAccessibilityTraversal())
            if (node.label.isNotEmpty) node.label,
        ];
        expect(read, [
          'Back',
          'Tasks',
          'Add',
          'Search',
          for (var i = 0; i < 6; i++) 'Row $i',
        ]);
        reader.dispose();
      },
    );
  }

  // Beside a sidebar the bar goes on behind it, past the page's edge, which cuts off what comes in from the side.
  for (final (width, beside, rtl) in [
    (402.0, 0.0, false),
    (1440.0, 220.0, false),
    (1440.0, 220.0, true),
  ]) {
    testWidgets('the buttons at the end of a page that came in from the side, '
        '$width wide${rtl ? ', right to left' : ''}', (t) async {
      final reader = t.ensureSemantics(), nav = GlobalKey<NavigatorState>();
      await ready(t, size: Size(width, 800));
      final ends = EdgeInsets.only(
        left: rtl ? 0 : beside,
        right: rtl ? beside : 0,
      );
      Widget page(String name) => Builder(
        builder: (context) => Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              top: 0,
              left: -ends.left,
              right: -ends.right,
              child: MediaQuery(
                data: MediaQuery.of(context).copyWith(padding: ends),
                child: GlassNavigationBar(
                  title: Text(name),
                  trailing: [
                    GlassButtonGroup(
                      items: [
                        GlassBarItem(
                          icon: const SizedBox.square(dimension: 20),
                          semanticLabel: 'Close',
                          onPressed: () {},
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      );
      await t.pumpWidget(
        GlassApp(
          debugShowCheckedModeBanner: false,
          home: Directionality(
            textDirection: rtl ? TextDirection.rtl : TextDirection.ltr,
            child: Padding(
              padding: ends,
              child: ClipRect(
                child: Navigator(
                  key: nav,
                  onGenerateRoute: (_) =>
                      GlassPageRoute<void>(builder: (_) => page('List')),
                ),
              ),
            ),
          ),
        ),
      );
      await t.pumpAndSettle();
      nav.currentState!.push(
        GlassPageRoute<void>(builder: (_) => page('Task')),
      );
      await t.pumpAndSettle();
      final close = find.semantics.byLabel('Close').evaluate();
      expect(close, hasLength(1));
      var node = close.single;
      var place = node.rect;
      for (SemanticsNode? at = node; at != null; at = at.parent) {
        if (at.transform case final to?) {
          place = MatrixUtils.transformRect(to, place);
        }
      }
      final drawn = t.getRect(
        find.byWidgetPredicate(
          (it) => it is Semantics && it.properties.label == 'Close',
        ),
      );
      final scale = t.view.devicePixelRatio;
      expect((place.center / scale - drawn.center).distance, lessThan(1));
      reader.dispose();
    });
  }

  for (final (width, desktop) in [
    (390.0, false),
    (1194.0, false),
    (1060.0, true),
  ]) {
    testWidgets(
      'the toolbar after the page, $width wide${desktop ? ' on a Mac' : ''}',
      (t) async {
        final reader = t.ensureSemantics();
        await ready(t, size: Size(width, 800));
        final page = Stack(
          children: [
            ListView(
              children: [
                for (var i = 0; i < 6; i++)
                  GlassListRow(title: Text('Row $i'), onTap: () {}),
              ],
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: GlassToolbar(
                children: [
                  for (final name in ['Archive', 'Reply'])
                    GlassButtonGroup(
                      items: [
                        GlassBarItem(
                          icon: const SizedBox.square(dimension: 20),
                          semanticLabel: name,
                          onPressed: () {},
                        ),
                      ],
                    ),
                ],
              ),
            ),
          ],
        );
        await t.pumpWidget(
          GlassApp(
            debugShowCheckedModeBanner: false,
            home: desktop ? GlassSizes.desktop(child: page) : page,
          ),
        );
        await t.pump(const Duration(seconds: 1));
        expect(
          [
            for (final node in t.semantics.simulatedAccessibilityTraversal())
              if (node.label.isNotEmpty) node.label,
          ],
          [for (var i = 0; i < 6; i++) 'Row $i', 'Archive', 'Reply'],
        );
        reader.dispose();
      },
    );
  }

  testWidgets('read in the same order while the buttons turn into others', (
    t,
  ) async {
    final reader = t.ensureSemantics();
    await ready(t, size: const Size(390, 800));
    var choosing = false;
    late StateSetter set;
    GlassButtonGroup group(List<String> names) => GlassButtonGroup(
      items: [
        for (final name in names)
          GlassBarItem(label: Text(name), onPressed: () {}),
      ],
    );
    await t.pumpWidget(
      GlassApp(
        debugShowCheckedModeBanner: false,
        home: StatefulBuilder(
          builder: (context, setState) {
            set = setState;
            return Stack(
              children: [
                ListView(
                  children: [
                    const SizedBox(height: 100),
                    GlassListRow(title: const Text('Row'), onTap: () {}),
                  ],
                ),
                Align(
                  alignment: Alignment.topCenter,
                  child: GlassNavigationBar(
                    title: Text(choosing ? '2 chosen' : 'Tasks'),
                    leading: [
                      GlassButtonGroup(
                        items: [GlassBarItem.back(onPressed: () {})],
                      ),
                    ],
                    trailing: [
                      group(choosing ? ['Done'] : ['Select', 'Add']),
                    ],
                  ),
                ),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: GlassToolbar(
                    children: [
                      group(choosing ? ['Share', 'Remove'] : ['Filter']),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
    await t.pumpAndSettle();
    List<String> read() => [
      for (final node in t.semantics.simulatedAccessibilityTraversal())
        if (node.label.isNotEmpty) node.label,
    ];
    expect(read(), ['Back', 'Tasks', 'Select', 'Add', 'Row', 'Filter']);
    set(() => choosing = true);
    for (var i = 0; i < 8; i++) {
      await t.pump(Duration(milliseconds: i == 0 ? 0 : 60));
      expect(read(), [
        'Back',
        '2 chosen',
        'Done',
        'Row',
        'Share',
        'Remove',
      ], reason: 'step $i');
    }
    expect(t.hasRunningAnimations, isTrue);
    await t.pumpAndSettle();
    reader.dispose();
  });
}
