import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

const _pad = Size(834, 1210), _phone = Size(402, 874);

void main() {
  SceneBinding.instance;

  // Which of three, for the parts that take a choice.
  const three = {0: Text('One'), 1: Text('Two'), 2: Text('Three')};

  GlassBarItem icon(String name, {int? badge}) {
    const sign = SizedBox.square(dimension: 24);
    return GlassBarItem(
      icon: badge == null ? sign : GlassBadge(count: badge, child: sign),
      semanticLabel: name,
      onPressed: () {},
    );
  }

  Future<void> show(
    WidgetTester t,
    List<Widget> children, {
    Size size = _pad,
    double foot = 20,
    double text = 1,
    bool dark = false,
    bool mac = false,
    TextDirection way = TextDirection.ltr,
    List<Widget> top = const [],
  }) async {
    t.view
      ..physicalSize = size
      ..devicePixelRatio = 1;
    addTearDown(t.view.reset);
    Widget page = ColoredBox(
      color: dark ? const Color(0xFF000000) : const Color(0xFFFFFFFF),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Align(
            alignment: Alignment.topCenter,
            child: GlassNavigationBar(trailing: top),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: GlassToolbar(children: children),
          ),
        ],
      ),
    );
    if (mac) page = GlassSizes.desktop(child: page);
    await t.pumpWidget(
      MediaQuery(
        data: MediaQueryData(
          size: size,
          padding: EdgeInsets.only(top: 32, bottom: foot),
          viewPadding: EdgeInsets.only(top: 32, bottom: foot),
          textScaler: TextScaler.linear(text),
          platformBrightness: dark ? Brightness.dark : Brightness.light,
        ),
        child: Directionality(
          textDirection: way,
          child: GlassScope(
            // A new overlay for each scene: an overlay keeps its first entries.
            child: Overlay(
              key: UniqueKey(),
              initialEntries: [OverlayEntry(builder: (context) => page)],
            ),
          ),
        ),
      ),
    );
    await t.pump(const Duration(seconds: 1));
  }

  final groups = find.byType(GlassButtonGroup),
      words = find.byType(GlassBarStatus);
  // The glass of the words between two groups, as wide as they are.
  Finder glassOf(Finder it) =>
      find.descendant(of: it, matching: find.byType(Glass));

  // iPadOS 27.2 on an iPad Pro 11-inch: glass from 1146 to 1190 of 1210, 10 from both sides, the safe area 20 high.
  for (final dark in [false, true]) {
    for (final way in TextDirection.values) {
      testWidgets(
        "on an iPad its glass is 44 high, 10 from the sides and on the safe area's edge, ${dark ? 'dark' : 'light'}, ${way.name}",
        (t) async {
          final two = [icon('Bold'), icon('Italic')];
          await show(
            t,
            [
              GlassButtonGroup(items: two),
              const GlassBarSpacer(),
              const GlassBarStatus(child: Text('Updated now')),
              const GlassBarSpacer(),
              GlassButtonGroup(
                tint: const Color(0xFF0088FF),
                items: [
                  GlassBarItem(label: const Text('Done'), onPressed: () {}),
                ],
              ),
            ],
            dark: dark,
            way: way,
            top: [GlassButtonGroup(items: two)],
          );
          final ltr = way == TextDirection.ltr,
              foot = t.getRect(groups.at(1)),
              done = t.getRect(groups.last);
          for (final glass in [foot, t.getRect(glassOf(words)), done]) {
            expect((glass.top, glass.bottom), (1146, 1190));
          }
          expect(ltr ? foot.left : 834 - foot.right, 10);
          expect(ltr ? 834 - done.right : done.left, 10);
          // The same buttons as in the bar at the top.
          expect(foot.size, t.getRect(groups.first).size);
          final seen = await see(t),
              glass = seen.colour(foot.center),
              page = seen.colour(Offset(foot.center.dx, foot.top - 30));
          expect(glass, isNot(page));
        },
      );
    }
  }

  testWidgets('on an iPad all that a toolbar takes lies on one line', (
    t,
  ) async {
    await show(t, [
      GlassButtonGroup(items: [icon('Inbox', badge: 3)]),
      const GlassBarSpacer(),
      GlassSegmentedControl<int>(value: 0, onChanged: (_) {}, children: three),
      const GlassBarSpacer(),
      GlassToggleGroup<int>(
        values: const {1},
        onChanged: (_) {},
        children: three,
      ),
      const GlassBarSpacer(),
      GlassButtonGroup(
        items: [
          GlassBarItem.menu(
            icon: const SizedBox.square(dimension: 24),
            semanticLabel: 'Sort',
            menu: [GlassMenuItem(label: 'Name', onSelected: () {})],
          ),
        ],
      ),
    ]);
    for (final it in [
      ...groups.evaluate(),
      ...find.byType(GlassToggleGroup<int>).evaluate(),
    ]) {
      final at = t.getRect(find.byWidget(it.widget));
      expect((at.top, at.bottom), (1146, 1190), reason: '${it.widget}');
    }
    // Segments are 48 high, in the bar at the top too, over the line by 2 on either side.
    final segments = t.getRect(
      glassOf(find.byType(GlassSegmentedControl<int>)).first,
    );
    expect((segments.top, segments.bottom), (1144, 1192));
  });

  testWidgets(
    'what is higher than its glass leaves the others in their place',
    (t) async {
      for (final (size, line) in [
        (_pad, (1146.0, 1190.0)),
        (_phone, (798.0, 846.0)),
      ]) {
        for (final high in [20.0, 60.0]) {
          await show(t, size: size, foot: size == _pad ? 20 : 34, [
            GlassButtonGroup(items: [icon('Inbox')]),
            SizedBox(key: const Key('high'), width: 40, height: high),
          ]);
          final at = t.getRect(
                find.ancestor(
                  of: find.bySemanticsLabel('Inbox'),
                  matching: groups,
                ),
              ),
              other = t.getRect(find.byKey(const Key('high')));
          expect((at.top, at.bottom), line);
          expect((other.height, other.center.dy), (high, at.center.dy));
        }
      }
    },
  );

  testWidgets('on an iPad its buttons go into a circle of 44, 12 beside', (
    t,
  ) async {
    await show(t, [
      GlassButtonGroup(items: [for (var i = 0; i < 24; i++) icon('Button $i')]),
    ]);
    // Its place on the glass is 36 wide, 4 from the edge, and the last button before it ends 4 before its own glass does.
    final more = t.getRect(find.bySemanticsLabel('More'));
    expect(more, Rect.fromLTWH(more.left, 1150, 36, 36));
    final last = [
      for (final it in find.bySemanticsLabel(RegExp('Button')).evaluate())
        t.getRect(find.byWidget(it.widget)).right,
    ].reduce((a, b) => a > b ? a : b);
    expect(more.left - last, 4 + 12 + 4);
  });

  testWidgets('on an iPad its search is 44 high and as far from the edges', (
    t,
  ) async {
    await show(t, const [GlassToolbarSearch()]);
    final field = t.getRect(glassOf(find.byType(GlassToolbar)).first);
    expect((field.left, field.right), (10, 824));
    expect((field.top, field.bottom), (1146, 1190));
  });

  testWidgets('larger text leaves it as high, and as far from the edges', (
    t,
  ) async {
    await show(t, [
      GlassButtonGroup(items: [icon('Bold')]),
      const GlassBarSpacer(),
      const GlassBarStatus(child: Text('Updated now')),
    ], text: 2);
    expect(t.getRect(groups.last), const Rect.fromLTWH(10, 1146, 44, 44));
    final status = t.getRect(glassOf(words));
    expect((status.top, status.bottom, status.right), (1146, 1190, 824));
  });

  testWidgets('with no safe area it is as far from the foot as from a side', (
    t,
  ) async {
    await show(t, [
      GlassButtonGroup(items: [icon('Bold')]),
      const GlassBarSpacer(),
    ], foot: 0);
    expect(t.getRect(groups.last), const Rect.fromLTWH(10, 1156, 44, 44));
  });

  testWidgets('a phone keeps its own: 48 high, 28 from the sides', (t) async {
    await show(
      t,
      [
        GlassButtonGroup(items: [icon('Bold')]),
        const GlassBarSpacer(),
        const GlassBarStatus(child: Text('Now')),
      ],
      size: _phone,
      foot: 34,
    );
    expect(t.getRect(groups.last), const Rect.fromLTWH(28, 798, 48, 48));
    final status = t.getRect(glassOf(words));
    expect((status.top, status.bottom, status.right), (798, 846, 374));
  });

  testWidgets("on a Mac its words are as high as its keys", (t) async {
    await show(
      t,
      [
        GlassButtonGroup(items: [icon('Bold')]),
        const GlassBarSpacer(),
        const GlassBarStatus(child: Text('Now')),
      ],
      foot: 0,
      mac: true,
    );
    expect(t.getSize(groups.last).height, 36);
    expect(t.getSize(glassOf(words)).height, 36);
  });

  // iOS and iPadOS 27.2: words before 112 points of buttons and after 75 have their middle at 201 of 402 and at 417 of 834.
  for (final (size, foot, side) in [(_phone, 34.0, 28.0), (_pad, 20.0, 10.0)]) {
    for (final way in TextDirection.values) {
      testWidgets(
        "words between a toolbar's two spacers stand in its middle, ${size.width.toInt()} wide, ${way.name}",
        (t) async {
          Future<Rect> among(List<Widget> before, List<Widget> after) async {
            await show(
              t,
              [
                ...before,
                const GlassBarSpacer(),
                const GlassBarStatus(child: Text('Now')),
                const GlassBarSpacer(),
                ...after,
              ],
              size: size,
              foot: foot,
              way: way,
            );
            return t.getRect(glassOf(words));
          }

          final wide = GlassButtonGroup(
                items: [for (var i = 0; i < 2; i++) icon('$i')],
              ),
              small = GlassButtonGroup(items: [icon('One')]);
          final alone = (await among([wide], [small])).center.dx;
          expect(alone, size.width / 2);
          expect((await among([], [small])).center.dx, alone);
          // Where what stands before them reaches further, 12 after it.
          final many = GlassButtonGroup(
            items: [
              for (var i = 0; i < (size == _pad ? 10 : 4); i++) icon('$i'),
            ],
          );
          final at = await among([many], [small]),
              glass = t.getRect(groups.first),
              ltr = way == TextDirection.ltr;
          expect(ltr ? glass.left : size.width - glass.right, side);
          expect(ltr ? at.left - glass.right : glass.left - at.right, 12);
        },
      );
    }
  }

  // iOS and iPadOS 27.2: "Edit" and "Select" on one glass, "Done" alone on its own.
  for (final (size, foot, top, low, words) in [
    (_phone, 34.0, 4 + 8, 5 + 9, 5 + 11.5),
    (_pad, 20.0, 4 + 8, 4 + 8, 4 + 12.5),
  ]) {
    testWidgets(
      'words that share their glass have as much beside them as icons, ${size.width.toInt()} wide',
      (t) async {
        GlassBarItem item(String name) =>
            GlassBarItem(label: Text(name), onPressed: () {});
        await show(
          t,
          [
            GlassButtonGroup(items: [item('Edit'), item('Select')]),
            const GlassBarSpacer(),
            GlassButtonGroup(items: [item('Done')]),
          ],
          size: size,
          foot: foot,
          top: [
            GlassButtonGroup(items: [item('Edit'), item('Select')]),
          ],
        );
        for (final (at, inside, apart) in [
          (0, top, 16 + 2 * 8),
          (1, low, size == _pad ? 16 + 2 * 8 : 14 + 2 * 9),
        ]) {
          final glass = t.getRect(groups.at(at)),
              edit = t.getRect(find.text('Edit').at(at)),
              select = t.getRect(find.text('Select').at(at));
          expect(edit.left - glass.left, inside);
          expect(glass.right - select.right, inside);
          expect(select.left - edit.right, apart);
        }
        expect(
          t.getRect(find.text('Done')).left -
              t
                  .getRect(
                    find.ancestor(of: find.text('Done'), matching: groups),
                  )
                  .left,
          words,
        );
      },
    );
  }

  for (final (device, size, high, wide) in [
    ('a phone', _phone, 48.0, 5 + 42 + 14 + 42 + 5),
    ('an iPad', _pad, 44.0, 4 + 40 + 16 + 40 + 4),
  ]) {
    testWidgets("$device's icons are 26, as Apple's, in places as wide as "
        'for one of 24', (t) async {
      GlassButtonGroup group(Key key) => GlassButtonGroup(
        key: key,
        items: [
          GlassBarItem(
            icon: const Icon(IconData(0xe001)),
            semanticLabel: 'Move',
            onPressed: () {},
          ),
          icon('Share'),
        ],
      );
      const top = ValueKey('top'), foot = ValueKey('foot');
      await show(t, [group(foot)], size: size, top: [group(top)]);
      for (final (key, room) in [
        (top, const Size(4 + 40 + 16 + 40 + 4, 44)),
        (foot, Size(wide.toDouble(), high)),
      ]) {
        final it = find.byKey(key);
        expect(t.getSize(it), room);
        expect(
          t.getSize(find.descendant(of: it, matching: find.byType(Icon))),
          const Size(26, 26),
        );
      }
    });

    testWidgets('$device: where none of its buttons has room, ··· stands '
        'alone and has them all', (t) async {
      GlassButtonGroup words(List<String> names) => GlassButtonGroup(
        items: [
          for (final name in names)
            GlassBarItem(label: Text(name), onPressed: () {}),
        ],
      );
      final first = 'M' * (size == _pad ? 34 : 9);
      await show(t, [
        words([first]),
        words(['Edit', 'Select']),
        const GlassBarSpacer(),
        words(['New']),
      ], size: size);
      await t.pump();
      expect(find.text('Edit').hitTestable(), findsNothing);
      expect(find.text('Select').hitTestable(), findsNothing);
      final more = find.bySemanticsLabel('More').hitTestable();
      // A circle, 12 from the glass before it.
      expect(
        t.getCenter(more).dx - t.getRect(find.text(first)).right,
        (size == _pad ? 4 + 12.5 : 5 + 11.5) + 12 + high / 2,
      );
      await t.tap(more);
      await t.pumpAndSettle();
      expect(find.text('Edit').hitTestable(), findsOneWidget);
      expect(find.text('Select').hitTestable(), findsOneWidget);
    });
  }
}
