import 'package:flutter/services.dart' show LogicalKeyboardKey;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:ui_core/ui_core.dart' show RawPlatformScope;

import 'scene.dart';

// With a column at the page's end, such as an inspector, the page's bar goes on over it, and the buttons there lie in the overlay, over the
// column's glass.
void main() {
  SceneBinding.instance;
  const size = Size(1440, 874), red = Color(0xFFE02020);
  const sign = SizedBox.square(dimension: 16, child: ColoredBox(color: red));

  // [buttons] are asked for each time [bar] is built.
  const bar = ValueKey('bar');
  // [moved] takes the whole page away from its place, as a page's way in does.
  Future<void> page(
    WidgetTester t, {
    Widget? button,
    List<Widget> Function()? buttons,
    required TargetPlatform platform,
    bool open = true,
    Widget Function(Widget page)? round,
    double wide = 1440,
    double? high,
    Offset moved = Offset.zero,
    TextDirection way = TextDirection.ltr,
  }) async {
    await ready(t, size: Size(wide, high ?? size.height));
    await t.pumpWidget(
      RawPlatformScope(
        platform: platform,
        child: GlassApp(
          debugShowCheckedModeBanner: false,
          home: Directionality(
            textDirection: way,
            child: Transform.translate(
              offset: moved,
              child: (round ?? (page) => page)(
                GlassInspector(
                  open: open,
                  inspector: const SizedBox.expand(),
                  child: Stack(
                    children: [
                      const Positioned.fill(
                        child: ColoredBox(color: Color(0xFFFFFFFF)),
                      ),
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 0,
                        child: Builder(
                          key: bar,
                          builder: (context) => GlassNavigationBar(
                            title: const Text('Coast'),
                            trailing: buttons?.call() ?? [?button],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  final more = GlassButtonGroup(
    items: [
      GlassBarItem.menu(
        icon: sign,
        semanticLabel: 'More',
        menu: [
          GlassMenuItem(label: 'Rename', onPressed: () {}),
          GlassMenuItem.submenu(
            label: 'Sort By',
            items: [
              for (final by in ['Date', 'Name'])
                GlassMenuItem(label: by, onPressed: () {}),
            ],
          ),
        ],
      ),
    ],
  );

  for (final platform in [TargetPlatform.iOS, TargetPlatform.macOS]) {
    final on = platform == TargetPlatform.iOS ? 'an iPad' : 'a Mac';

    testWidgets('on $on a menu opens there as it does without the column', (
      t,
    ) async {
      final at = <List<Rect>>[];
      for (final open in [false, true]) {
        await t.pumpWidget(const SizedBox());
        await page(t, button: more, platform: platform, open: open);
        await t.pumpAndSettle();
        final seen = [t.getRect(find.bySemanticsLabel('More'))];
        await t.tap(find.bySemanticsLabel('More'));
        await t.pumpAndSettle();
        seen.add(t.getRect(find.text('Rename')));
        await t.tap(find.text('Sort By'));
        await t.pumpAndSettle();
        seen.add(t.getRect(find.text('Name')));
        at.add(seen);
      }
      expect(at.last, at.first);
    });
  }

  testWidgets('a popover opens there as it does without the column', (t) async {
    final at = <Rect>[];
    for (final open in [false, true]) {
      await t.pumpWidget(const SizedBox());
      await page(
        t,
        platform: TargetPlatform.iOS,
        open: open,
        button: GlassPopover(
          open: true,
          content: (_) => const SizedBox(
            width: 200,
            height: 120,
            child: Center(child: Text('Filters')),
          ),
          child: const SizedBox.square(dimension: 44, child: sign),
        ),
      );
      await t.pumpAndSettle();
      at.add(t.getRect(find.text('Filters')));
    }
    expect(at.last, at.first);
  });

  // Where the sign's red is on the screen.
  Rect reds(Seen seen) {
    var box = Rect.zero;
    for (var y = 0; y < 90; y++) {
      for (var x = 0; x < seen.width; x++) {
        final i = (y * seen.width + x) * 4, px = seen.rgba;
        if (px[i] < 150 || px[i + 1] > 90 || px[i + 2] > 90) continue;
        final it = Rect.fromLTWH(x.toDouble(), y.toDouble(), 1, 1);
        box = box.isEmpty ? it : box.expandToInclude(it);
      }
    }
    return box;
  }

  testWidgets('in each frame the buttons lie where the bar is', (t) async {
    Future<Rect> at({
      Offset moved = Offset.zero,
      double wide = 1440,
      TextDirection way = TextDirection.ltr,
    }) async {
      await page(
        t,
        button: more,
        platform: TargetPlatform.iOS,
        moved: moved,
        wide: wide,
        way: way,
      );
      return reds(await see(t));
    }

    await at();
    await t.pumpAndSettle();
    final rest = await at();
    expect(rest.size, const Size.square(16));
    // As the page comes in.
    for (final x in [-90.0, -61.0, -20.0, 0.0]) {
      expect(await at(moved: Offset(x, 0)), rest.shift(Offset(x, 0)));
    }
    // As the window gets smaller and larger.
    for (final by in [-3.0, -40.0, -200.0, 0.0]) {
      expect(await at(wide: 1440 + by), rest.shift(Offset(by, 0)));
    }
    // The other way round.
    await at(way: TextDirection.rtl);
    await t.pumpAndSettle();
    expect(
      (await at(way: TextDirection.rtl)).center.dx,
      closeTo(1440 - rest.center.dx, .5),
    );
  });

  testWidgets(
    'a button that comes or goes there has the others at their places in the same picture',
    (t) async {
      GlassButtonGroup group(int count) => GlassButtonGroup(
        items: [
          for (var i = 0; i < count; i++)
            GlassBarItem(
              icon: sign,
              semanticLabel: 'Button $i',
              onPressed: () {},
            ),
        ],
      );
      for (final apart in [true, false]) {
        final films = <List<Rect>>[];
        for (final open in [false, true]) {
          var count = 1;
          await t.pumpWidget(const SizedBox());
          await page(
            t,
            platform: TargetPlatform.macOS,
            open: open,
            buttons: () => [
              if (apart && count == 2)
                KeyedSubtree(key: const ValueKey('beside'), child: group(1)),
              group(apart ? 1 : count),
            ],
          );
          await t.pumpAndSettle();
          final seenReds = [reds(await see(t))];
          for (count in [2, 1]) {
            t.element(find.byKey(bar)).markNeedsBuild();
            for (final seen in await film(t, 4)) {
              seenReds.add(reds(seen));
            }
            await t.pumpAndSettle();
            seenReds.add(reds(await see(t)));
          }
          films.add(seenReds);
        }
        expect(films.last, films.first, reason: apart ? 'apart' : 'in one');
      }
    },
  );

  for (final (how, hide) in <(String, Widget Function(Widget page, bool on))>[
    ('offstage', (page, on) => Offstage(offstage: !on, child: page)),
    (
      'on a tab behind',
      (page, on) => IndexedStack(
        index: on ? 0 : 1,
        children: [
          page,
          const SizedBox.expand(child: ColoredBox(color: Color(0xFFFFFFFF))),
        ],
      ),
    ),
    ('of no opacity', (page, on) => Opacity(opacity: on ? 1 : 0, child: page)),
    (
      'kept but not visible',
      (page, on) => Visibility.maintain(visible: on, child: page),
    ),
  ]) {
    testWidgets('a page that is $how has no buttons on the screen', (t) async {
      Future<Seen> shows(bool on) async {
        await page(
          t,
          button: more,
          platform: TargetPlatform.iOS,
          round: (page) => hide(page, on),
        );
        return see(t);
      }

      await shows(true);
      await t.pumpAndSettle();
      final rest = reds(await shows(true));
      expect(rest.size, const Size.square(16));
      // In the frame in which it goes, and in the one in which it comes back.
      expect(reds(await shows(false)), Rect.zero);
      await t.tapAt(rest.center);
      await t.pumpAndSettle();
      expect(find.text('Rename'), findsNothing);
      expect(reds(await see(t)), Rect.zero);
      expect(reds(await shows(true)), rest);
    });
  }

  for (final (what, button) in <(String, Widget)>[
    ('a button with a menu', more),
    (
      'a button that asks for a menu',
      Builder(
        builder: (context) => GlassButtonGroup(
          items: [
            GlassBarItem(
              icon: sign,
              semanticLabel: 'More',
              onPressed: () => showGlassMenu(
                context,
                items: [
                  for (final it in ['Rename', 'Copy'])
                    GlassMenuItem(label: it, onPressed: () {}),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  ]) {
    testWidgets('a menu folds back into $what there, wherever the page goes', (
      t,
    ) async {
      Future<void> at(double down) => page(
        t,
        button: button,
        platform: TargetPlatform.iOS,
        high: 400,
        moved: Offset(0, down),
      );

      final films = <List<Seen>>[];
      for (final step in [0, 4]) {
        await t.pumpWidget(const SizedBox());
        await at(0);
        await t.pumpAndSettle();
        await t.tap(find.bySemanticsLabel('More'));
        await t.pumpAndSettle();
        expect(find.text('Rename'), findsOneWidget);
        await t.sendKeyEvent(LogicalKeyboardKey.escape);
        // Every third frame, as drawing one takes long.
        final film = <Seen>[];
        for (var i = 1; i <= 24; i++) {
          await at((i * step).toDouble());
          i % 3 == 0 ? film.add(await see(t)) : await pass(t);
        }
        films.add(film);
      }
      // Each picture is that of a page at rest, as far down as the page has gone: round the button, where the menu was.
      final apart = <int>[];
      for (var i = 0; i < films.first.length; i++) {
        final a = films.last[i], b = films.first[i], down = (i + 1) * 3 * 4;
        var n = 0;
        for (var y = 0; y < 200; y++) {
          for (var x = 1180; x < 1440; x++) {
            final p = (y * 1440 + x) * 4, q = ((y + down) * 1440 + x) * 4;
            for (var c = 0; c < 3; c++) {
              if ((b.rgba[p + c] - a.rgba[q + c]).abs() > 24) n++;
            }
          }
        }
        apart.add(n);
      }
      expect(apart, everyElement(lessThan(40)));
      expect(reds(films.first.last).isEmpty, isFalse);
    });

    testWidgets('the window grows while the menu of $what is open', (t) async {
      Future<Seen> at(double wide) async {
        await page(
          t,
          button: button,
          platform: TargetPlatform.iOS,
          high: 400,
          wide: wide,
        );
        return see(t);
      }

      await at(1440);
      await t.pumpAndSettle();
      final home = reds(await at(1440));
      await t.pumpWidget(const SizedBox());
      await at(1300);
      await t.pumpAndSettle();
      final was = reds(await at(1300));
      expect(was, home.shift(const Offset(-140, 0)));
      await t.tap(find.bySemanticsLabel('More'));
      await t.pumpAndSettle();
      // It closes, and the button comes home where it is now, never where it was.
      final film = [
        await at(1440),
        for (var i = 0; i < 16; i++) await seeLast(t, 3),
      ];
      for (final (i, seen) in film.indexed) {
        final red = reds(seen);
        if (red.isEmpty) continue;
        expect(red.left, greaterThan(home.left - 30), reason: 'picture $i');
      }
      await t.pumpAndSettle();
      expect(reds(await see(t)), home);
      expect(find.text('Rename'), findsNothing);
    });
  }
}
