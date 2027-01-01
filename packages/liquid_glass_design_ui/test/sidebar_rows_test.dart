import 'package:flutter/foundation.dart'
    show debugDefaultTargetPlatformOverride;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

// The sidebar on a Mac against Mail's on macOS 27; and that an iPad's stays its own.
void main() {
  const size = Size(1440, 900);

  Future<void> open(
    WidgetTester t, {
    required bool tabs,
    TargetPlatform platform = TargetPlatform.macOS,
    bool? mac,
    TextDirection way = TextDirection.ltr,
    double text = 1,
    ValueChanged<int>? onChanged,
    bool host = false,
  }) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    final sections = [
      GlassSidebarSection(
        items: [
          for (final (i, name) in ['Today', 'Tasks'].indexed)
            GlassSidebarItem(
              value: i,
              icon: _Glyph(key: ValueKey(name)),
              label: Text(name),
            ),
        ],
      ),
      const GlassSidebarSection(
        title: Text('Lists'),
        items: [
          GlassSidebarItem(
            value: 2,
            icon: _Glyph(key: ValueKey('Red')),
            label: Text('Red'),
          ),
        ],
      ),
    ];
    final choose = onChanged ?? (_) {};
    final sidebar = _sized(
      mac,
      tabs
          ? GlassSidebar<int>.tabs(
              sections: sections,
              value: 0,
              onChanged: choose,
            )
          : GlassSidebar<int>(sections: sections, value: 0, onChanged: choose),
    );
    await t.pumpWidget(
      Directionality(
        textDirection: way,
        child: RawPlatformScope(
          platform: platform,
          child: MediaQuery(
            data: MediaQueryData(
              size: size,
              textScaler: TextScaler.linear(text),
            ),
            child: Builder(
              builder: (context) {
                final page = Align(
                  alignment: AlignmentDirectional.topStart,
                  child: SizedBox(width: 280, height: 900, child: sidebar),
                );
                return host ? GlassHost(child: page) : GlassScope(child: page);
              },
            ),
          ),
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  // What the place called [name] is drawn on.
  (Rect, double) plate(WidgetTester t, String name) {
    final box = find
        .ancestor(
          of: find.text(name),
          matching: find.byWidgetPredicate(
            (w) => w is DecoratedBox && w.decoration is ShapeDecoration,
          ),
        )
        .first;
    final shape =
        (t.widget<DecoratedBox>(box).decoration as ShapeDecoration).shape
            as RoundedRectangleBorder;
    return (t.getRect(box), (shape.borderRadius as BorderRadius).topLeft.x);
  }

  testWidgets('the chosen place on a Mac is flat, in the blue of a Mac', (
    t,
  ) async {
    Future<Color?> fill({
      Brightness brightness = Brightness.light,
      GlassAccent? accent,
      bool mac = true,
    }) async {
      await t.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: MediaQuery(
            data: MediaQueryData(size: size, platformBrightness: brightness),
            child: GlassScope(
              accent: accent,
              child: _sized(
                mac,
                const GlassSidebar<int>(
                  value: 0,
                  sections: [
                    GlassSidebarSection(
                      items: [
                        GlassSidebarItem(
                          value: 0,
                          icon: _Glyph(),
                          label: Text('Today'),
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
      final box = find
          .ancestor(
            of: find.text('Today'),
            matching: find.byWidgetPredicate(
              (w) =>
                  w is DecoratedBox &&
                  w.decoration is ShapeDecoration &&
                  (w.decoration as ShapeDecoration).shape
                      is RoundedRectangleBorder,
            ),
          )
          .first;
      return (t.widget<DecoratedBox>(box).decoration as ShapeDecoration).color;
    }

    expect(await fill(), const Color(0xFF0070F5));
    expect(await fill(brightness: Brightness.dark), const Color(0xFF007AFF));
    // An app's own accent as it is, in the dark too.
    const pink = GlassAccent(
      light: Color(0xFFE0383E),
      dark: Color(0xFFFF5257),
      highContrastLight: Color(0xFFC00010),
      highContrastDark: Color(0xFFFF8088),
    );
    expect(await fill(accent: pink), pink.light);
    expect(await fill(brightness: Brightness.dark, accent: pink), pink.dark);
    // On an iPad a colour of the column behind it.
    expect(await fill(mac: false), isNull);
  });

  // The size and weight [text] is set in.
  (double, FontWeight) words(WidgetTester t, String text) {
    final style = t
        .widget<RichText>(
          find.descendant(of: find.text(text), matching: find.byType(RichText)),
        )
        .text
        .style!;
    return (style.fontSize!, style.fontWeight ?? FontWeight.w400);
  }

  for (final tabs in [false, true]) {
    final kind = tabs ? 'a tab view' : 'a split view';

    testWidgets(
      'on a Mac the places of $kind\'s sidebar are as Mail\'s: 32 high, the chosen one 10 in with a corner of 8.5, words of 13',
      (t) async {
        await open(t, tabs: tabs);
        final (today, corner) = plate(t, 'Today');
        final (tasks, _) = plate(t, 'Tasks');
        expect(today.height, moreOrLessEquals(32, epsilon: .01));
        expect((today.left, today.right), (10, 270));
        expect(corner, 8.5);
        expect(tasks.top, moreOrLessEquals(today.bottom, epsilon: .01));
        expect(
          t.getCenter(find.byKey(const ValueKey('Today'))).dx - today.left,
          19,
        );
        expect(t.getTopLeft(find.text('Today')).dx - today.left, 37.5);
        // Roboto's strokes are a step heavier than Apple's.
        expect(words(t, 'Today'), (13.0, FontWeight.w500));
        expect(words(t, 'Tasks'), (13.0, FontWeight.w400));
        // 6 under the buttons of the head.
        expect(today.top, 60);
        // The icon whole and in the middle, though it is taller than the words' line.
        final icon = t.getRect(find.byKey(const ValueKey('Today')));
        expect(icon.height, 20);
        expect(icon.center.dy, moreOrLessEquals(today.center.dy, epsilon: .01));
        // The heading: 32 high, the middle of its words 22 down, from 8 into the places.
        final heading = t.getRect(find.text('Lists'));
        final (red, _) = plate(t, 'Red');
        expect(red.top - tasks.bottom, moreOrLessEquals(32, epsilon: .01));
        expect(words(t, 'Lists'), (11.0, FontWeight.w500));
        expect(
          heading.center.dy - tasks.bottom,
          moreOrLessEquals(22, epsilon: .5),
        );
        expect(heading.left - today.left, 8);
      },
    );

    testWidgets('right to left $kind\'s sidebar has them mirrored', (t) async {
      await open(t, tabs: tabs, way: TextDirection.rtl);
      final (today, _) = plate(t, 'Today');
      expect((today.left, today.right), (1440 - 270, 1440 - 10));
      expect(
        today.right - t.getCenter(find.byKey(const ValueKey('Today'))).dx,
        19,
      );
      expect(today.right - t.getTopRight(find.text('Today')).dx, 37.5);
      expect(today.right - t.getTopRight(find.text('Lists')).dx, 8);
    });

    testWidgets(
      'with larger text $kind\'s places and headings grow round their words and keep the corner',
      (t) async {
        for (final text in [1.35, 1.94, 3.12]) {
          await open(t, tabs: tabs, text: text);
          final (today, corner) = plate(t, 'Today');
          final (tasks, _) = plate(t, 'Tasks');
          // The test's font sets the largest words on two lines.
          final words = t.getRect(find.text('Today'));
          final line = 16 * text;
          expect(corner, 8.5, reason: '$text');
          expect(
            today.height,
            moreOrLessEquals(
              (words.height / line).round() * line + 16,
              epsilon: 1,
            ),
            reason: '$text',
          );
          expect(words.top - today.top, greaterThan(7), reason: '$text');
          expect(today.bottom - words.bottom, greaterThan(7), reason: '$text');
          final heading = t.getRect(find.text('Lists'));
          final (red, _) = plate(t, 'Red');
          expect(heading.top - tasks.bottom, greaterThan(14), reason: '$text');
          expect(
            red.top,
            greaterThanOrEqualTo(heading.bottom),
            reason: '$text',
          );
        }
      },
    );

    testWidgets(
      'an iPad\'s places in $kind\'s sidebar stay as they are, and a GlassSizes chooses over the platform',
      (t) async {
        // A tab view's headings 36 in, as an iPad's (16 into its capsules); a split view's 32.
        final (tall, inset, icon, words, heading) = tabs
            ? (44.0, 20.0, 30.0, 55.0, 36.0)
            : (52.0, 16.0, 28.0, 50.5, 32.0);
        for (final (platform, rows) in [
          (TargetPlatform.iOS, null),
          (TargetPlatform.android, null),
          (TargetPlatform.macOS, false),
        ]) {
          await open(t, tabs: tabs, platform: platform, mac: rows);
          final (today, corner) = plate(t, 'Today');
          final (tasks, _) = plate(t, 'Tasks');
          expect((today.left, today.right), (inset, 264));
          expect(tasks.top - today.top, tall);
          expect(corner, tall / 2);
          expect(
            t.getCenter(find.byKey(const ValueKey('Today'))).dx - today.left,
            icon,
          );
          expect(t.getTopLeft(find.text('Today')).dx - today.left, words);
          expect(t.getTopLeft(find.text('Lists')).dx, heading);
          expect(plate(t, 'Red').$1.top - tasks.bottom, 54);
        }
        await open(t, tabs: tabs, platform: TargetPlatform.iOS, mac: true);
        expect(plate(t, 'Today').$1.left, 10);
      },
    );

    testWidgets(
      'a click on the 10 beside a place of $kind\'s sidebar chooses it',
      (t) async {
        final chosen = <int>[];
        await open(t, tabs: tabs, onChanged: chosen.add);
        final (tasks, _) = plate(t, 'Tasks');
        await t.tapAt(Offset(3, tasks.center.dy));
        await t.tapAt(Offset(277, tasks.center.dy));
        await t.tapAt(Offset(140, tasks.top + 1));
        await t.tapAt(Offset(140, tasks.bottom - 1));
        expect(chosen, [1, 1, 1, 1]);
      },
    );
  }

  testWidgets('in Apple\'s font the words take its own weights', (t) async {
    debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
    await open(t, tabs: true, host: true);
    expect(words(t, 'Today'), (13.0, FontWeight.w600));
    expect(words(t, 'Tasks'), (13.0, FontWeight.w500));
    expect(words(t, 'Lists'), (11.0, FontWeight.w600));
    debugDefaultTargetPlatformOverride = null;
  });

  testWidgets(
    'on a Mac the head\'s buttons stand on the line of the page\'s bar and the chosen place\'s grey is Mail\'s; an iPad keeps its own',
    (t) async {
      t.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      for (final (platform, middle, first, grey) in [
        (TargetPlatform.macOS, 32.0, 60.0, 0x21FFFFFF),
        (TargetPlatform.iOS, 32.0, 73.0, 0x17FFFFFF),
      ]) {
        await t.pumpWidget(
          Directionality(
            textDirection: TextDirection.ltr,
            child: RawPlatformScope(
              platform: platform,
              child: MediaQuery(
                data: const MediaQueryData(
                  size: size,
                  platformBrightness: Brightness.dark,
                ),
                child: GlassScope(
                  key: UniqueKey(),
                  child: GlassSplitView.tabs(
                    sidebar: GlassSidebar<int>.tabs(
                      sections: const [
                        GlassSidebarSection(
                          items: [
                            GlassSidebarItem(
                              value: 0,
                              icon: _Glyph(),
                              label: Text('Today'),
                            ),
                          ],
                        ),
                      ],
                      value: 0,
                      onChanged: (_) {},
                    ),
                    detail: const ColoredBox(color: Color(0xFF000000)),
                  ),
                ),
              ),
            ),
          ),
        );
        await t.pumpAndSettle();
        // On a Mac Hide Sidebar is the split view's own, where the page's bar has Show Sidebar; on an iPad the head's.
        final hide = find.bySemanticsLabel('Hide Sidebar');
        expect(t.getCenter(hide).dy, middle, reason: '$platform');
        expect(plate(t, 'Today').$1.top, first, reason: '$platform');
        final fill = find.ancestor(
          of: find.text('Today'),
          matching: find.byWidgetPredicate(
            (w) => w is DecoratedBox && w.decoration is ShapeDecoration,
          ),
        );
        expect(
          (t.widget<DecoratedBox>(fill.first).decoration as ShapeDecoration)
              .color,
          Color(grey),
          reason: '$platform',
        );
      }
    },
  );

  // A sidebar that a widget of the app's own builds.
  testWidgets(
    'beside a page it is 220 wide on a Mac and 280 or 320 on an iPad, also one that a widget of the app\'s own builds',
    (t) async {
      t.view
        ..physicalSize = size
        ..devicePixelRatio = 1;
      addTearDown(t.view.reset);
      for (final (platform, rows, tabs, wide) in [
        (TargetPlatform.macOS, null, true, 220.0),
        (TargetPlatform.macOS, null, false, 220.0),
        (TargetPlatform.macOS, false, true, 280.0),
        (TargetPlatform.iOS, null, true, 280.0),
        (TargetPlatform.iOS, null, false, 320.0),
        (TargetPlatform.iOS, true, true, 220.0),
      ]) {
        for (final own in [false, true]) {
          final sidebar = tabs
              ? const GlassSidebar<int>.tabs(sections: [], value: 0)
              : const GlassSidebar<int>(sections: [], value: 0);
          final side = _sized(
            rows,
            own ? Builder(builder: (_) => sidebar) : sidebar,
          );
          var room = 0.0;
          final page = Builder(
            builder: (context) {
              room = MediaQuery.paddingOf(context).left;
              return const ColoredBox(color: Color(0xFFF2F2F7));
            },
          );
          await t.pumpWidget(
            Directionality(
              textDirection: TextDirection.ltr,
              child: RawPlatformScope(
                platform: platform,
                child: MediaQuery(
                  data: const MediaQueryData(size: size),
                  child: GlassScope(
                    key: UniqueKey(),
                    child: tabs
                        ? GlassSplitView.tabs(sidebar: side, detail: page)
                        : GlassSplitView(sidebar: side, detail: page),
                  ),
                ),
              ),
            ),
          );
          await t.pumpAndSettle();
          final what = '$platform, $rows, tabs $tabs, own $own';
          expect(
            t.getSize(find.byType(GlassSidebar<int>)).width,
            wide,
            reason: what,
          );
          expect(room, wide, reason: what);
        }
      }
    },
  );
}

// [child] with a Mac's sizes or an iPad's; null: as the platform has them.
Widget _sized(bool? mac, Widget child) => switch (mac) {
  null => child,
  true => GlassSizes.desktop(child: child),
  false => GlassSizes.touch(child: child),
};

// Takes the size of the icons around it, as an Icon does.
class _Glyph extends StatelessWidget {
  const _Glyph({super.key});

  @override
  Widget build(BuildContext context) =>
      SizedBox.square(dimension: IconTheme.of(context).size);
}
