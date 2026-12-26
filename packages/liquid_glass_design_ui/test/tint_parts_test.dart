import 'dart:math' as math;

import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/dim.dart' show TintDimScope;

import 'scene.dart';

void _none([Object? _]) {}

// What keeps the tint under an alert and what greys, against SwiftUI's and UIKit's on the iOS 27.2 simulator (an iPhone 17 Pro; the popover
// on an iPad Pro 11-inch), light and dark. On the page the controls in the accent grey, while words, links, pictures, ticks and charts in it
// keep it, and so does a button of another colour. On a sheet or a popover all keep it, also under an alert or a second sheet.
void main() {
  SceneBinding.instance;
  const red = Color(0xFFFF383C);
  // The parts that grey on the page.
  Map<String, Widget> controls(BuildContext context) {
    final accent = GlassScope.accentOf(context);
    return {
      'button': GlassButton(
        tint: accent,
        onPressed: _none,
        child: const Text('Save'),
      ),
      'group': GlassButtonGroup(
        tint: accent,
        items: const [GlassBarItem(label: Text('Done'), onPressed: _none)],
      ),
      'chosen in a bar': const GlassButtonGroup(
        items: [
          GlassBarItem(
            icon: Icon(CupertinoIcons.bold),
            semanticLabel: 'Bold',
            selected: true,
            onPressed: _none,
          ),
        ],
      ),
      'chip': const GlassChip(
        label: Text('Mine'),
        selected: true,
        onSelected: _none,
      ),
      'fab': const GlassFab(
        icon: Icon(CupertinoIcons.add),
        semanticLabel: 'Add',
        actions: [
          GlassFabAction(
            icon: Icon(CupertinoIcons.pencil),
            label: 'Note',
            onPressed: _none,
          ),
        ],
      ),
      'switch': GlassSwitch(value: true, onChanged: _none, color: accent),
      'slider': const GlassSlider(value: .6, onChanged: _none),
      'range': const GlassRangeSlider(
        values: RawRangeValues(.2, .7),
        onChanged: _none,
      ),
      'menu picker': const GlassMenuPicker(
        value: 'One',
        options: ['One', 'Two'],
        onChanged: _none,
      ),
      'progress': const GlassProgressBar(value: .6),
      'circle': const GlassCheckCircle(value: true, onChanged: _none),
      'tabs': const GlassTabBar(
        tabs: [
          GlassTab(icon: Icon(CupertinoIcons.house), label: 'One'),
          GlassTab(icon: Icon(CupertinoIcons.star), label: 'Two'),
        ],
        index: 0,
        onChanged: _none,
        semanticLabel: 'Tabs',
      ),
    };
  }

  // The parts that keep it.
  Map<String, Widget> plain(BuildContext context) => {
    'link': const GlassLink(onPressed: _none, child: Text('A link')),
    'action': const GlassListSection(
      children: [
        GlassListRow(
          title: Text('Ask'),
          role: GlassRowRole.action,
          onTap: _none,
        ),
      ],
    ),
    'tick': const GlassListSection(
      children: [
        GlassListRow(
          title: Text('One'),
          accessory: GlassRowAccessory.checkmark,
          onTap: _none,
        ),
      ],
    ),
    'icon': Icon(CupertinoIcons.heart, color: GlassScope.accentOf(context)),
    'chart': const SizedBox(
      height: 90,
      child: GlassBarChart(
        semanticLabel: 'Hours',
        categories: ['A', 'B'],
        series: [
          GlassChartSeries(label: 'Hours', values: [3, 5]),
        ],
      ),
    ),
    'rating': const GlassRating(value: 3, onChanged: _none),
    // An iPad's.
    'tabs at the top': const GlassTabBar.strip(
      tabs: [
        GlassTab(label: 'One'),
        GlassTab(label: 'Two'),
      ],
      index: 0,
      onChanged: _none,
      semanticLabel: 'Tabs at the top',
    ),
    'path': const GlassBreadcrumb(items: ['Home', 'Here'], onSelected: _none),
  };

  // The colours an app gave.
  Map<String, Widget> others(BuildContext context) => const {
    'red button': GlassButton(
      tint: red,
      onPressed: _none,
      child: Text('Delete'),
    ),
    'green switch': GlassSwitch(value: true, onChanged: _none),
  };

  Widget parts(Map<String, Widget> Function(BuildContext) of) => Builder(
    builder: (context) => Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        for (final MapEntry(:key, :value) in of(context).entries)
          KeyedSubtree(key: Key(key), child: value),
      ],
    ),
  );

  late BuildContext page;

  // How many points of each part have a colour.
  Future<Map<String, int>> coloured(
    WidgetTester t,
    Iterable<String> names,
  ) async {
    final seen = await see(t);
    return {
      for (final name in names)
        name: () {
          final r = t.getRect(find.byKey(Key(name)));
          var n = 0;
          for (var y = r.top.ceil(); y < r.bottom.floor(); y++) {
            for (var x = r.left.ceil(); x < r.right.floor(); x++) {
              final [a, b, c] = seen.colour(Offset(x + .5, y + .5));
              final most = a > b ? (a > c ? a : c) : (b > c ? b : c),
                  least = a < b ? (a < c ? a : c) : (b < c ? b : c);
              if (most - least > 45) n++;
            }
          }
          return n;
        }(),
    };
  }

  Future<void> show(WidgetTester t, Brightness brightness, Widget home) async {
    await ready(t, size: const Size(440, 2000));
    await t.pumpWidget(
      GlassApp(
        brightness: brightness,
        home: Builder(
          builder: (context) {
            page = context;
            return ColoredBox(
              color: brightness == Brightness.dark
                  ? const Color(0xFF000000)
                  : const Color(0xFFFFFFFF),
              child: home,
            );
          },
        ),
      ),
    );
    await t.pumpAndSettle();
  }

  Future<void> ask(WidgetTester t, BuildContext from) async {
    showGlassAlert(
      from,
      title: 'Discard it?',
      actions: const [
        GlassAlertAction(label: 'Keep', cancel: true, onPressed: _none),
      ],
    ).ignore();
    await t.pumpAndSettle();
    expect(find.text('Discard it?'), findsOneWidget);
  }

  for (final brightness in Brightness.values) {
    final mode = brightness.name;
    group(mode, () {
      for (final (kind, of, greys) in [
        ('a control in the accent greys', controls, true),
        ('words, pictures and charts in the accent keep it', plain, false),
        ('a part of another colour keeps it', others, false),
      ]) {
        testWidgets('under an alert on the page $kind', (t) async {
          await show(
            t,
            brightness,
            Align(
              alignment: Alignment.topCenter,
              child: Padding(
                padding: const EdgeInsets.only(top: 20),
                child: parts(of),
              ),
            ),
          );
          final names = of(page).keys, rest = await coloured(t, names);
          for (final MapEntry(:key, :value) in rest.entries) {
            expect(value, greaterThan(12), reason: '$key has its colour');
          }
          await ask(t, page);
          final under = await coloured(t, names);
          for (final MapEntry(:key, :value) in under.entries) {
            expect(
              value,
              greys ? 0 : greaterThan(rest[key]! * .6),
              reason: '$key, ${rest[key]} points of colour at rest',
            );
          }
          await t.tap(find.text('Keep'));
          await t.pumpAndSettle();
          expect(await coloured(t, names), rest);
        });
      }

      // On a sheet, and on a popover: a second presentation over it takes no colour from it.
      for (final sheet in [true, false]) {
        testWidgets(
          'under an alert all on a ${sheet ? 'sheet' : 'popover'} keeps its colour',
          (t) async {
            late BuildContext inside;
            Widget content(BuildContext context) {
              inside = context;
              return Padding(
                padding: const EdgeInsets.all(16),
                child: parts((c) => {...controls(c), ...plain(c)}),
              );
            }

            await show(
              t,
              brightness,
              sheet
                  ? GlassSheet(
                      open: true,
                      onOpenChanged: _none,
                      heights: const [.95],
                      content: content,
                      child: const SizedBox.expand(),
                    )
                  : Align(
                      alignment: Alignment.topCenter,
                      child: GlassPopover(
                        open: true,
                        onOpenChanged: _none,
                        content: (context) =>
                            SizedBox(width: 340, child: content(context)),
                        child: const SizedBox.square(dimension: 20),
                      ),
                    ),
            );
            final names = [...controls(page).keys, ...plain(page).keys],
                rest = await coloured(t, names);
            await ask(t, inside);
            final under = await coloured(t, names);
            for (final name in names) {
              // What the alert lies over isn't counted.
              if (t
                  .getRect(find.byKey(Key(name)))
                  .overlaps(t.getRect(find.byType(GlassAlert)).inflate(60))) {
                continue;
              }
              expect(rest[name], greaterThan(12), reason: '$name at rest');
              expect(
                under[name],
                greaterThan(rest[name]! * .6),
                reason: '$name, ${rest[name]} points of colour at rest',
              );
            }
          },
        );
      }

      // Seen one after another they would look like as many answers.
      testWidgets('the controls grey together, and come back together', (
        t,
      ) async {
        await show(
          t,
          brightness,
          Align(
            alignment: Alignment.topCenter,
            child: Padding(
              padding: const EdgeInsets.only(top: 20),
              child: parts(controls),
            ),
          ),
        );
        final names = controls(page).keys.toList();
        // How strong the colour of each is, over all of it.
        Future<List<double>> colour() async {
          final seen = await see(t);
          return [
            for (final name in names)
              () {
                final r = t.getRect(find.byKey(Key(name)));
                var sum = 0.0;
                for (var y = r.top.ceil(); y < r.bottom.floor(); y++) {
                  for (var x = r.left.ceil(); x < r.right.floor(); x++) {
                    final c = seen.colour(Offset(x + .5, y + .5));
                    sum += c.reduce(math.max) - c.reduce(math.min);
                  }
                }
                return sum;
              }(),
          ];
        }

        final rest = await colour();
        // What is left of each one's colour, the shade over it taking some of it too, against the first one's.
        Future<void> together(String when, double least, double most) async {
          final now = await colour();
          final left = [for (final (i, sum) in now.indexed) sum / rest[i]];
          for (final (i, name) in names.indexed) {
            expect(
              left[i],
              inInclusiveRange(least, most),
              reason: '$name $when',
            );
            expect(left[i], closeTo(left[0], .03), reason: '$name $when');
          }
        }

        showGlassAlert(
          page,
          title: 'Discard it?',
          actions: const [
            GlassAlertAction(label: 'Keep', cancel: true, onPressed: _none),
          ],
        ).ignore();
        await t.pump();
        await t.pump();
        await t.pump(const Duration(milliseconds: 60));
        await together('60 ms in', .2, .7);
        await t.pump(const Duration(milliseconds: 170));
        await together('230 ms in', 0, .05);
        await t.pumpAndSettle();
        await t.tap(find.text('Keep'));
        await t.pump();
        await t.pump();
        await t.pump(const Duration(milliseconds: 70));
        await together('70 ms back', .2, .75);
        await t.pump(const Duration(milliseconds: 190));
        await together('260 ms back', .8, 1.01);
        await t.pumpAndSettle();
      });

      // Without the shade of an alert, which has a time of its own. A filled button and a chip went to a dark grey, and stood at a light one
      // in the next frame.
      for (final contrast in [false, true]) {
        testWidgets(
          'each control goes straight to its grey and straight back${contrast ? ', with more contrast' : ''}',
          (t) async {
            if (contrast) {
              t.platformDispatcher.accessibilityFeaturesTestValue =
                  const FakeAccessibilityFeatures(highContrast: true);
              addTearDown(
                t.platformDispatcher.clearAccessibilityFeaturesTestValue,
              );
            }
            await show(
              t,
              brightness,
              Align(
                alignment: Alignment.topCenter,
                child: Padding(
                  padding: const EdgeInsets.only(top: 20),
                  child: parts(controls),
                ),
              ),
            );
            final names = controls(page).keys.toList();
            // The points of each that are in the tint, and their mean colour.
            final rest = await see(t);
            final points = [
              for (final name in names)
                () {
                  final r = t.getRect(find.byKey(Key(name)));
                  return [
                    for (var y = r.top.ceil(); y < r.bottom.floor(); y += 2)
                      for (var x = r.left.ceil(); x < r.right.floor(); x += 2)
                        if (rest.colour(Offset(x + .5, y + .5)) case final c
                            when c.reduce(math.max) - c.reduce(math.min) > 60)
                          Offset(x + .5, y + .5),
                  ];
                }(),
            ];
            Future<List<List<double>>> mean() async {
              final seen = await see(t);
              return [
                for (final at in points)
                  [
                    for (var k = 0; k < 3; k++)
                      at.fold(0.0, (sum, p) => sum + seen.colour(p)[k]) /
                          at.length,
                  ],
              ];
            }

            final tinted = await mean(), dim = TintDimScope.maybeOf(page)!;
            final hold = dim.raise();
            await t.pumpAndSettle();
            final grey = await mean();
            hold.drop();
            await t.pumpAndSettle();

            Future<void> straight(String when) async {
              final now = await mean(), share = dim.share();
              for (final (i, name) in names.indexed) {
                expect(points[i], isNotEmpty, reason: name);
                for (var k = 0; k < 3; k++) {
                  final line =
                      tinted[i][k] + (grey[i][k] - tinted[i][k]) * share;
                  expect(
                    now[i][k],
                    // The blue of a dye is more than a screen has, and leaves that first. By night the glass's light comes to it.
                    inInclusiveRange(
                      line - 10,
                      line +
                          (k == 2 && brightness == Brightness.dark ? 20 : 10),
                    ),
                    reason:
                        '$name $when, ${(share * 100).round()} % grey, ${'red green blue'.split(' ')[k]}',
                  );
                }
              }
            }

            final again = dim.raise();
            await t.pump();
            for (var ms = 0; ms < 240; ms += 30) {
              await t.pump(const Duration(milliseconds: 30));
              await straight('on its way');
            }
            expect(dim.share(), 1);
            again.drop();
            await t.pump();
            for (var ms = 0; ms < 270; ms += 30) {
              await t.pump(const Duration(milliseconds: 30));
              await straight('on its way back');
            }
            expect(dim.share(), 0);
          },
        );
      }

      testWidgets(
        'under an alert a calendar greys, its month\'s chevron darker than its arrows',
        (t) async {
          await show(
            t,
            brightness,
            Align(
              alignment: Alignment.topCenter,
              child: Padding(
                // Clear of the debug banner.
                padding: const EdgeInsets.only(top: 80),
                child: GlassCalendar(
                  key: const Key('calendar'),
                  value: DateTime(2026, 12, 9),
                  currentDate: DateTime(2026, 12, 23),
                  firstDate: DateTime(2026),
                  lastDate: DateTime(2028),
                  onChanged: _none,
                ),
              ),
            ),
          );
          const names = ['calendar'];
          expect((await coloured(t, names)).values.single, greaterThan(12));
          await ask(t, page);
          expect((await coloured(t, names)).values.single, 0);
          // How far the ink of each stands out from the page: the chevron's, then the two arrows'.
          final seen = await see(t), ground = seen.at(const Offset(2, 2));
          final marks = [
            for (final e
                in find
                    .descendant(
                      of: find.byType(GlassCalendar),
                      matching: find.byWidgetPredicate(
                        (w) =>
                            w is CustomPaint &&
                            '${w.painter.runtimeType}' == '_ChevronPainter',
                      ),
                    )
                    .evaluate())
              t.getRect(find.byElementPredicate((x) => x == e)),
          ];
          double most(Rect r) {
            var far = 0.0;
            for (var y = r.top; y < r.bottom; y++) {
              for (var x = r.left; x < r.right; x++) {
                far = math.max(far, (seen.at(Offset(x, y)) - ground).abs());
              }
            }
            return far;
          }

          expect(marks, hasLength(3));
          final dark = brightness == Brightness.dark;
          // Apple's: 126 and 167 on the page's 204, 58 and 29 on black.
          expect(most(marks[0]), closeTo(dark ? 58 : 78, 8));
          for (final arrow in marks.skip(1)) {
            expect(most(arrow), closeTo(dark ? 32 : 42, 8));
          }
        },
      );

      testWidgets('a second sheet darkens the one under it less', (t) async {
        final second = ValueNotifier(false), first = ValueNotifier(false);
        await show(
          t,
          brightness,
          ListenableBuilder(
            listenable: Listenable.merge([first, second]),
            builder: (context, _) => GlassSheet(
              open: first.value,
              onOpenChanged: (v) => first.value = v,
              // At its full height it stays, where a lower one goes down behind the other.
              heights: const [1],
              content: (context) => ListenableBuilder(
                listenable: second,
                builder: (context, _) => GlassSheet(
                  open: second.value,
                  onOpenChanged: (v) => second.value = v,
                  heights: const [.3],
                  content: (_) => const SizedBox(height: 100),
                  child: const SizedBox(
                    key: Key('ground'),
                    height: 300,
                    width: 300,
                    child: Align(
                      child: SizedBox.square(
                        dimension: 40,
                        child: ColoredBox(color: Color(0xFFFFFFFF)),
                      ),
                    ),
                  ),
                ),
              ),
              child: const Align(
                alignment: Alignment.topCenter,
                child: SizedBox(
                  height: 60,
                  width: 60,
                  child: ColoredBox(color: Color(0xFFFFFFFF)),
                ),
              ),
            ),
          ),
        );
        const page = Offset(220, 3); // above the sheet, clear of its shadow
        expect((await see(t)).at(page), closeTo(255, .5));
        first.value = true;
        await t.pumpAndSettle();
        final dark = brightness == Brightness.dark;
        expect((await see(t)).at(page), closeTo(dark ? 133 : 204, 1.5));
        final on = t.getCenter(find.byKey(const Key('ground')));
        expect((await see(t)).at(on), closeTo(255, .5));
        second.value = true;
        await t.pumpAndSettle();
        expect((await see(t)).at(on), closeTo(dark ? 182 : 224, 1.5));
      });
    });
  }
}
