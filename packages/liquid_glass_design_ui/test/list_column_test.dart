import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

import 'scene.dart';

// The numbers are Apple's: SwiftUI lists in the middle column of a split view and on a card, iPadOS 27.2 (proj11, proj11b, kit).
const _blue = Color(0xFF0088FF), _white = Color(0xFFFFFFFF);

/// [list] 440 wide, in the column in use.
Widget _on(
  Widget list, {
  Brightness brightness = Brightness.light,
  TextDirection way = TextDirection.ltr,
  bool contrast = false,
}) => stage(
  SizedBox(width: 440, height: 480, child: SingleChildScrollView(child: list)),
  color: brightness == Brightness.dark ? const Color(0xFF000000) : _white,
  brightness: brightness,
  way: way,
  contrast: contrast,
);

GlassListRow _project(String name, {bool chosen = false}) => GlassListRow(
  title: Text(name),
  subtitle: Text('About $name'),
  selected: chosen,
  onTap: () {},
);

// A project's row as an app would wrap it, listening to the choice itself.
class _Project extends StatelessWidget {
  const _Project(this.name, {required this.chosen});

  final String name;
  final ValueNotifier<String?> chosen;

  @override
  Widget build(BuildContext context) => ValueListenableBuilder(
    valueListenable: chosen,
    builder: (context, now, _) => _project(name, chosen: now == name),
  );
}

Finder _rowOf(String title) => find
    .ancestor(of: find.text(title), matching: find.byType(GlassListRow))
    .first;

// What is painted as rectangles and paths on the row of [title]: its separator and the ground of a choice, from the row's own top left.
List<(Rect, Color)> _painted(WidgetTester t, String title) {
  final seen = <(Rect, Color)>[];
  final row = t.renderObject(
    find
        .descendant(of: _rowOf(title), matching: find.byType(CustomPaint))
        .first,
  );
  expect(
    row,
    paints..everything((method, args) {
      if (method == #drawRect) {
        seen.add((args[0] as Rect, (args[1] as Paint).color));
      } else if (method == #drawPath) {
        seen.add(((args[0] as Path).getBounds(), (args[1] as Paint).color));
      }
      return true;
    }),
  );
  return seen;
}

List<Rect> _rules(WidgetTester t, String title) => [
  for (final (r, _) in _painted(t, title))
    if ((r.height - 1).abs() < .01) r,
];

Color _ground(WidgetTester t, String title) =>
    _painted(t, title).firstWhere((p) => p.$1.height > 40).$2;

Color _ink(WidgetTester t, String words) =>
    t.renderObject<RenderParagraph>(find.text(words)).text.style!.color!;

void main() {
  SceneBinding.instance;

  group('the chosen row', () {
    for (final (what, section) in [
      ('on a card', (List<Widget> rows) => GlassListSection(children: rows)),
      (
        'in a column',
        (List<Widget> rows) => GlassListSection.column(children: rows),
      ),
    ]) {
      testWidgets('$what has no separator over it or under it', (t) async {
        await ready(t);
        Widget rows(int? chosen) => _on(
          section([
            for (final (i, name) in ['Ana', 'Ben', 'Chloe', 'Dev'].indexed)
              _project(name, chosen: chosen == i),
          ]),
        );
        await t.pumpWidget(rows(null));
        for (final name in ['Ana', 'Ben', 'Chloe']) {
          expect(_rules(t, name), hasLength(1), reason: name);
        }
        await t.pumpWidget(rows(2));
        expect(_rules(t, 'Ana'), hasLength(1));
        expect(_rules(t, 'Ben'), isEmpty);
        expect(_rules(t, 'Chloe'), isEmpty);
      });
    }

    testWidgets('is in the accent, its title white and the rest white at .8', (
      t,
    ) async {
      await ready(t);
      for (final contrast in [false, true]) {
        await t.pumpWidget(
          _on(
            GlassListSection(
              children: [
                const GlassListRow(
                  title: Text('Ana'),
                  subtitle: Text('Design'),
                  additionalInfo: Text('12 h'),
                  accessory: GlassRowAccessory.chevron,
                  selected: true,
                ),
                _project('Ben'),
              ],
            ),
            contrast: contrast,
          ),
        );
        await t.pumpAndSettle();
        if (!contrast) expect(_ground(t, 'Ana').toARGB32(), _blue.toARGB32());
        expect(_ink(t, 'Ana'), _white);
        for (final words in ['Design', '12 h']) {
          expect(_ink(t, words).a, closeTo(contrast ? 1 : .8, .005));
          expect(_ink(t, words).withValues(alpha: 1), _white);
        }
        expect(_ink(t, 'Ben'), isNot(_white));
        final chevron = _painted(
          t,
          'Ana',
        ).lastWhere((p) => p.$1.width < 12 && p.$1.height < 14).$2;
        expect(chevron.a, closeTo(contrast ? 1 : .8, .005));
        expect(chevron.withValues(alpha: 1), _white);
      }
    });

    testWidgets('a screen reader hears that it is chosen', (t) async {
      await ready(t);
      final semantics = t.ensureSemantics();
      await t.pumpWidget(
        _on(
          GlassListSection(
            children: [_project('Ana', chosen: true), _project('Ben')],
          ),
        ),
      );
      for (final (name, chosen) in [('Ana', true), ('Ben', false)]) {
        expect(
          find.semantics.byLabel(RegExp(name)),
          isSemantics(isSelected: chosen, isButton: true),
          reason: name,
        );
      }
      semantics.dispose();
    });

    testWidgets('under a disclosure, the row before it has no separator', (
      t,
    ) async {
      await ready(t);
      Widget tree(String? chosen) => _on(
        GlassListSection.column(
          children: [
            GlassDisclosure(
              initiallyExpanded: true,
              title: const Text('Northgate'),
              children: [
                for (final name in ['Ana', 'Ben', 'Chloe'])
                  _project(name, chosen: chosen == name),
              ],
            ),
          ],
        ),
      );
      // The disclosure's own row is the first with its title.
      List<Rect> head() => [
        for (final e
            in find
                .ancestor(
                  of: find.text('Northgate'),
                  matching: find.byType(CustomPaint),
                )
                .evaluate())
          ...() {
            final seen = <Rect>[];
            expect(
              e.renderObject,
              paints..everything((method, args) {
                if (method == #drawRect) seen.add(args[0] as Rect);
                return true;
              }),
            );
            return seen.where((r) => (r.height - 1).abs() < .01 && r.top < 60);
          }(),
      ];
      await t.pumpWidget(tree(null));
      await t.pumpAndSettle();
      expect(head(), isNotEmpty);
      await t.pumpWidget(tree('Ana'));
      await t.pumpAndSettle();
      expect(head(), isEmpty);
      expect(_rules(t, 'Ana'), isEmpty);
      expect(_rules(t, 'Ben'), hasLength(1));
      await t.pumpWidget(tree('Chloe'));
      await t.pumpAndSettle();
      expect(_rules(t, 'Ben'), isEmpty);
    });
  });

  group("a row in an app's own widget", () {
    // Every separator painted on the list, by its height on the page.
    List<double> lines(WidgetTester t, Finder list) {
      final seen = <double>[];
      final tops = [0.0];
      expect(
        t.renderObject(list),
        paints..everything((method, args) {
          switch (method) {
            case #save:
              tops.add(tops.last);
            case #restore:
              tops.removeLast();
            case #translate:
              tops.last += args[1] as double;
            case #drawRect:
              final r = args[0] as Rect;
              if ((r.height - 1).abs() < .01) seen.add(tops.last + r.bottom);
          }
          return true;
        }),
      );
      return seen..sort();
    }

    for (final (what, section) in [
      ('on a card', (List<Widget> rows) => GlassListSection(children: rows)),
      (
        'in a column',
        (List<Widget> rows) => GlassListSection.column(children: rows),
      ),
      (
        'in a disclosure',
        (List<Widget> rows) => GlassListSection(
          children: [
            GlassDisclosure(
              initiallyExpanded: true,
              title: const Text('Studio'),
              children: rows,
            ),
          ],
        ),
      ),
    ]) {
      testWidgets(
        '$what has the separators of a row, and none beside it once chosen',
        (t) async {
          await ready(t);
          const names = ['Ana', 'Ben', 'Chloe', 'Dev'];
          final chosen = ValueNotifier<String?>(null);
          addTearDown(chosen.dispose);
          final list = find.byType(GlassListSection);
          await t.pumpWidget(
            _on(section([for (final name in names) _project(name)])),
          );
          await t.pumpAndSettle();
          final bare = lines(t, list);
          expect(bare, hasLength(greaterThanOrEqualTo(3)));

          await t.pumpWidget(
            _on(
              section([
                for (final name in names) _Project(name, chosen: chosen),
              ]),
            ),
          );
          await t.pumpAndSettle();
          expect(lines(t, list), bare);
          // The row alone is built again, not the list.
          chosen.value = 'Chloe';
          await t.pump();
          final chloe = t.getRect(_rowOf('Chloe'));
          expect(lines(t, list), [
            for (final y in bare)
              if ((y - chloe.top).abs() > .01 && (y - chloe.bottom).abs() > .01)
                y,
          ]);
          expect(lines(t, list), hasLength(bare.length - 2));
          chosen.value = null;
          await t.pump();
          expect(lines(t, list), bare);
        },
      );
    }

    testWidgets(
      'that puts another part in the row\'s place, has that part\'s',
      (t) async {
        await ready(t);
        Widget tree(Widget second) => _on(
          GlassListSection(
            children: [
              _project('Ana'),
              Builder(builder: (context) => second),
              _project('Chloe'),
            ],
          ),
        );
        final list = find.byType(GlassListSection);
        await t.pumpWidget(tree(_project('Ben', chosen: true)));
        expect(lines(t, list), isEmpty);
        await t.pumpWidget(tree(const SizedBox(height: 52)));
        expect(lines(t, list), hasLength(2));
        await t.pumpWidget(tree(_project('Ben')));
        expect(lines(t, list), hasLength(2));
      },
    );

    testWidgets('in a list to put in order, has none beside it once chosen', (
      t,
    ) async {
      await ready(t);
      Widget tree(String? chosen) => _on(
        Localizations(
          locale: const Locale('en'),
          delegates: const [DefaultWidgetsLocalizations.delegate],
          child: SizedBox(
            height: 400,
            child: Overlay.wrap(
              child: GlassReorderableSection<String>(
                items: const ['Ana', 'Ben', 'Chloe', 'Dev'],
                labelOf: (name) => name,
                onReorder: (_, _) {},
                itemBuilder: (context, name, grabber) => Builder(
                  builder: (context) => GlassListRow(
                    title: Text(name),
                    trailing: grabber,
                    selected: chosen == name,
                  ),
                ),
              ),
            ),
          ),
        ),
      );
      await t.pumpWidget(tree(null));
      for (final name in ['Ana', 'Ben', 'Chloe']) {
        expect(_rules(t, name), hasLength(1), reason: name);
      }
      await t.pumpWidget(tree('Chloe'));
      expect(_rules(t, 'Ana'), hasLength(1));
      expect(_rules(t, 'Ben'), isEmpty);
      expect(_rules(t, 'Chloe'), isEmpty);
    });
  });

  group("a column's list", () {
    testWidgets(
      'lies on the page with no card: rows 16 in and 62.5 high, a separator under each from the words to 8 from the end',
      (t) async {
        await ready(t);
        for (final brightness in Brightness.values) {
          await t.pumpWidget(
            _on(
              GlassListSection.column(
                children: [_project('Ana'), _project('Ben')],
              ),
              brightness: brightness,
            ),
          );
          await t.pumpAndSettle();
          final ana = t.getRect(_rowOf('Ana'));
          expect((ana.left, ana.top, ana.width), (16, 0, 408));
          // The test font's lines come whole points high.
          expect(ana.height, moreOrLessEquals(62.5, epsilon: .6));
          expect(t.getTopLeft(find.text('Ana')).dx, 24);
          for (final name in ['Ana', 'Ben']) {
            final rule = _rules(t, name).single;
            expect((rule.left, rule.right), (8, 400), reason: name);
          }
          final dark = brightness == Brightness.dark;
          final page = dark ? const Color(0xFF000000) : _white;
          // 232 on white; 42 on black.
          final (_, rule) = _painted(t, 'Ana').single;
          expect(
            Color.alphaBlend(rule, page).r * 255,
            closeTo(dark ? 42 : 232, 1),
          );
          final seen = await see(t);
          expect(
            seen.colour(Offset(ana.left + 200, ana.top + 6)),
            dark ? [0, 0, 0] : [255, 255, 255],
          );
        }
      },
    );

    testWidgets('its choice lies on a card with corners of its own', (t) async {
      await ready(t);
      await t.pumpWidget(
        _on(
          GlassListSection.column(
            children: [
              _project('Ana'),
              _project('Ben', chosen: true),
              _project('Chloe'),
            ],
          ),
        ),
      );
      final ben = t.getRect(_rowOf('Ben')), seen = await see(t);
      expect(seen.colour(Offset(300, ben.top + 6)), [0, 136, 255]);
      expect(seen.colour(ben.topLeft + const Offset(1, 1)), [255, 255, 255]);
      expect(seen.colour(ben.bottomRight - const Offset(2, 2)), [
        255,
        255,
        255,
      ]);
    });
  });

  group('a picture before the words', () {
    Widget faces(double width, TextDirection way) => _on(
      GlassListSection(
        children: [
          GlassListRow(
            leading: SizedBox(
              key: const Key('faces'),
              width: width,
              height: 28,
            ),
            title: const Text('Team'),
          ),
          const GlassListRow(title: Text('Next')),
        ],
      ),
      way: way,
    );

    testWidgets(
      'keeps its width past 40 points, and the words and the separator start 8 after it',
      (t) async {
        await ready(t);
        // Up to 40 points it stands in the middle of its column, 32 in.
        for (final (width, left, words) in const [
          (30.0, 17.0, 60.0),
          (40.0, 12.0, 60.0),
          (76.0, 20.0, 104.0),
          (120.0, 20.0, 148.0),
        ]) {
          await t.pumpWidget(faces(width, TextDirection.ltr));
          final row = t.getRect(_rowOf('Team')),
              picture = t.getRect(find.byKey(const Key('faces')));
          expect(picture.width, width);
          expect(picture.left - row.left, left, reason: '$width');
          expect(t.getRect(find.text('Team')).left - row.left, words);
          expect(_rules(t, 'Team').single.left, words, reason: '$width');
          expect(row.height, 52);
        }
      },
    );

    testWidgets('right to left, from the right', (t) async {
      await ready(t);
      await t.pumpWidget(faces(76, TextDirection.rtl));
      final row = t.getRect(_rowOf('Team'));
      expect(row.right - t.getRect(find.byKey(const Key('faces'))).right, 20);
      expect(row.right - t.getRect(find.text('Team')).right, 104);
      expect(_rules(t, 'Team').single.right, row.width - 104);
    });
  });
}
