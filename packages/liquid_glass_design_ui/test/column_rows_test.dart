import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

// The list's column of a split view: 340 points wide after the sidebar.
void main() {
  SceneBinding.instance;
  const size = Size(1100, 700), column = 340.0;

  Future<Rect> open(
    WidgetTester t, {
    required TargetPlatform platform,
    bool? mac,
    TextDirection way = TextDirection.ltr,
    bool large = false,
    GlassSplitColumns columns = GlassSplitColumns.all,
  }) async {
    await ready(t, size: size);
    await t.pumpWidget(
      stage(
        RawPlatformScope(
          platform: platform,
          child: _sized(
            mac,
            GlassSplitView(
              columns: columns,
              sidebar: GlassSidebar<int>(
                value: 0,
                onChanged: (_) {},
                sections: const [
                  GlassSidebarSection(
                    items: [
                      GlassSidebarItem(
                        value: 0,
                        icon: SizedBox(),
                        label: Text('Stays'),
                      ),
                    ],
                  ),
                ],
              ),
              content: Stack(
                key: const Key('list'),
                children: [
                  GlassColumnList<int>(
                    padding: const EdgeInsets.only(top: 116),
                    value: 0,
                    onChanged: (_) {},
                    items: const [
                      GlassColumnItem(
                        value: 0,
                        title: Text('Kyoto'),
                        subtitle: Text('Japan'),
                      ),
                      GlassColumnItem(value: 1, title: Text('Lisbon')),
                      GlassColumnItem(value: 2, title: Text('Hobart')),
                    ],
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 340,
                    child: GlassListSection.column(
                      header: const Text('Clients'),
                      children: [
                        GlassDisclosure(
                          title: const Text('Press'),
                          initiallyExpanded: true,
                          children: [
                            GlassListRow(
                              title: const Text('Guide'),
                              selected: true,
                              onTap: () {},
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Positioned(
                    left: 0,
                    right: 0,
                    top: 0,
                    child: GlassNavigationBar(
                      large: large,
                      title: const Text('Trips'),
                    ),
                  ),
                ],
              ),
              detail: const ColoredBox(color: Color(0xFFFFFFFF)),
            ),
          ),
        ),
        color: const Color(0xFFFFFFFF),
        size: size,
        way: way,
      ),
    );
    await t.pumpAndSettle();
    final list = t.getRect(find.byKey(const Key('list')));
    expect(list.width, column);
    return list;
  }

  // The chosen row's fill: its box and its corners.
  (Rect, BorderRadius) chosen(WidgetTester t) {
    final fill = find
        .ancestor(
          of: find.text('Kyoto'),
          matching: find.byWidgetPredicate(
            (w) => w is DecoratedBox && w.decoration is ShapeDecoration,
          ),
        )
        .first;
    final shape =
        (t.widget<DecoratedBox>(fill).decoration as ShapeDecoration).shape
            as RoundedSuperellipseBorder;
    return (t.getRect(fill), shape.borderRadius as BorderRadius);
  }

  for (final (platform, rows) in const [
    (TargetPlatform.macOS, null),
    (TargetPlatform.windows, null),
    (TargetPlatform.linux, null),
    (TargetPlatform.iOS, true),
  ]) {
    testWidgets(
      "a list's rows stand as a Mac's sidebar's do on ${platform.name}${rows == null ? '' : " with a Mac's sizes round the split view"}",
      (t) async {
        final list = await open(t, platform: platform, mac: rows);
        final (fill, corners) = chosen(t);
        expect(fill.left, list.left + 10);
        expect(fill.right, list.right - 10);
        expect(corners, BorderRadius.circular(8.5));
        // The words, the title over them and the headings all start 12 into the fill.
        for (final words in ['Kyoto', 'Lisbon', 'Trips', 'Clients', 'Press']) {
          expect(
            t.getTopLeft(find.text(words)).dx,
            closeTo(list.left + 22, .1),
            reason: words,
          );
        }
        expect(
          t.getTopLeft(find.text('Guide')).dx,
          closeTo(list.left + 34, .1),
          reason: "12 further in, as AppKit's source lists",
        );
        final row = t.getRect(find.byType(GlassListRow));
        expect(row.left, list.left + 10);
        expect(row.right, list.right - 10);
        // Grey near the corner of the tree's chosen row, where the wide corner of an iPad's leaves the page white, and white in the corner.
        final seen = await see(t);
        bool grey(Offset p) => seen.at(p) < 245;
        expect(grey(row.topLeft + const Offset(4, 4)), isTrue);
        expect(grey(row.topLeft + const Offset(.5, .5)), isFalse);
        // The line under Lisbon, from where its words start to as far from the other side.
        final y = t.getRect(find.text('Hobart')).top - 10;
        bool line(double x) {
          for (var dy = -3.0; dy <= 3; dy++) {
            if (seen.at(Offset(x, y + dy)) < 245) return true;
          }
          return false;
        }

        expect(line(list.left + 23), isTrue);
        expect(line(list.left + 20), isFalse);
        expect(line(list.right - 24), isTrue);
        expect(line(list.right - 20), isFalse);
      },
    );
  }

  testWidgets("an iPad's rows and title stay as they are", (t) async {
    for (final rows in [null, false]) {
      final list = await open(
        t,
        platform: rows == null ? TargetPlatform.iOS : TargetPlatform.macOS,
        mac: rows,
      );
      final (fill, corners) = chosen(t);
      expect(fill.left, list.left + 16);
      expect(fill.right, list.right - 16);
      expect(corners, BorderRadius.circular(26));
      expect(t.getTopLeft(find.text('Kyoto')).dx, closeTo(list.left + 24, .1));
      expect(t.getTopLeft(find.text('Press')).dx, closeTo(list.left + 24, .1));
      expect(
        t.getCenter(find.text('Trips')).dx,
        closeTo(list.center.dx, .1),
        reason: 'in the middle of its bar',
      );
    }
  });

  testWidgets('right to left all of it is at the right', (t) async {
    final list = await open(
      t,
      platform: TargetPlatform.macOS,
      way: TextDirection.rtl,
    );
    final (fill, _) = chosen(t);
    expect(fill.left, list.left + 10);
    expect(fill.right, list.right - 10);
    for (final words in ['Kyoto', 'Trips', 'Clients', 'Press']) {
      expect(
        t.getTopRight(find.text(words)).dx,
        closeTo(list.right - 22, .1),
        reason: words,
      );
    }
  });

  testWidgets(
    'a large title starts there too, and beside Show Sidebar a small one follows the button',
    (t) async {
      final list = await open(t, platform: TargetPlatform.macOS, large: true);
      for (final e in find.text('Trips').evaluate()) {
        expect(
          t.getTopLeft(find.byElementPredicate((x) => x == e)).dx,
          closeTo(list.left + 22, .1),
        );
      }
      await t.pumpWidget(const SizedBox());
      final alone = await open(
        t,
        platform: TargetPlatform.macOS,
        columns: GlassSplitColumns.doubleColumn,
      );
      final key = t.getRect(find.bySemanticsLabel('Show Sidebar').first);
      expect(key.left, greaterThanOrEqualTo(alone.left));
      expect(
        t.getTopLeft(find.text('Trips')).dx - key.right,
        inInclusiveRange(4, 12),
      );
    },
  );
}

// [child] with a Mac's sizes or an iPad's; null: as the platform has them.
Widget _sized(bool? mac, Widget child) => switch (mac) {
  null => child,
  true => GlassSizes.desktop(child: child),
  false => GlassSizes.touch(child: child),
};
