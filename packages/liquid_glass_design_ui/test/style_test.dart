import 'dart:math' as math;

import 'package:flutter/rendering.dart' show RenderParagraph;
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';
import 'package:liquid_glass_design_ui/src/change.dart' show GlassLook, lookOf;
import 'package:liquid_glass_design_ui/src/lens.dart';
import 'package:liquid_glass_design_ui/src/style.dart' show FeelSprings;

import 'scene.dart';

// A page's style: the colour and kind of its glass, and the feel of its liquid.
void main() {
  SceneBinding.instance;
  const frame = Duration(milliseconds: 16);

  test('the standard feel moves as measured, untouched', () {
    const spring = (rate: 18.6, damping: .998);
    expect(GlassFeel.standard.rated(spring), spring);
    final description = SpringDescription.withDampingRatio(
      mass: 1,
      stiffness: 400,
      ratio: .5,
    );
    expect(
      identical(GlassFeel.standard.spring(description), description),
      isTrue,
    );
    const feel = LensFeel.flat(go: (rate: 20, damping: 1));
    expect(
      identical(feel.felt(GlassStyle.soapBubble), feel),
      isTrue,
      reason: 'a flat feel stays flat',
    );
  });

  test('rigidity speeds every spring, bounciness sets its swing', () {
    const spring = (rate: 10.0, damping: .6);
    expect(const GlassFeel(rigidity: 2).rated(spring), (
      rate: 20.0,
      damping: .6,
    ));
    expect(
      const GlassFeel(bounciness: 0).rated(spring).damping,
      1.02,
      reason: 'no swing at 0',
    );
    for (final b in [0.0, .25, .5, .75, 2.0, 2.2, 3.0]) {
      for (final ratio in [.274, .554, .83, .99, .999, 1.0, 1.02, 1.22, 2.2]) {
        expect(
          (GlassFeel(bounciness: b).damping(ratio) - 1).abs(),
          greaterThanOrEqualTo(1e-3),
          reason: 'never critical: $b $ratio',
        );
      }
    }
    expect(
      const GlassFeel(bounciness: 0).rated((rate: 10.0, damping: 1.2)).damping,
      1.2,
      reason: 'an overdamped spring stays so',
    );
    expect(const GlassFeel(bounciness: 2).rated(spring).damping, .3);
    final felt = const GlassFeel(rigidity: 2, bounciness: 2).spring(
      SpringDescription.withDampingRatio(mass: 1, stiffness: 100, ratio: .6),
    );
    expect(felt.stiffness, closeTo(400, 1e-9));
    expect(felt.damping / (2 * 20), closeTo(.3, 1e-9));
  });

  testWidgets(
    "a style has no colour: glass keeps the tint of its own, and glass with one is Apple's",
    (t) async {
      late BuildContext at;
      await t.pumpWidget(
        stage(
          Builder(
            builder: (context) {
              at = context;
              return const SizedBox();
            },
          ),
          style: GlassStyle.ice,
        ),
      );
      expect(lookOf(at, GlassKind.regular, null).tint, isNull);
      expect(lookOf(at, GlassKind.sheet, null).tint, isNull);
      final own = lookOf(at, GlassKind.regular, null, const Color(0xFF0000FF));
      expect(own.tint, const Color(0xFF0000FF));
      expect(
        own.optics,
        isNull,
        reason: 'tinted glass is drawn as Apple draws it',
      );
    },
  );

  testWidgets('dyed glass shows its dye, and Reduce Transparency still holds', (
    t,
  ) async {
    await ready(t);
    Future<List<int>> middle(
      GlassStyle style, {
      bool? dense,
      Color? tint,
    }) async {
      await t.pumpWidget(
        stage(
          Glass(
            key: UniqueKey(),
            tint: tint,
            child: const SizedBox(width: 120, height: 60),
          ),
          style: style,
          dense: dense,
          color: const Color(0xFFFFFFFF),
        ),
      );
      return (await see(t)).colour(const Offset(220, 240));
    }

    final plain = await middle(GlassStyle.standard),
        red = await middle(GlassStyle.ice, tint: const Color(0xFFFF3B30));
    expect(
      plain[0] - plain[2],
      lessThan(8),
      reason: 'undyed glass is grey: $plain',
    );
    expect(
      red[0] - red[2],
      greaterThan(100),
      reason: 'dyed glass is red: $red',
    );
    final denseRed = await middle(
          GlassStyle.ice,
          tint: const Color(0xFFFF3B30),
          dense: true,
        ),
        densePlain = await middle(GlassStyle.standard, dense: true);
    expect(
      denseRed[0] - denseRed[2],
      greaterThan(100),
      reason: 'dyed with Reduce Transparency: $denseRed',
    );
    expect(
      densePlain,
      isNot(plain),
      reason: 'Reduce Transparency still frosts it',
    );
  });

  group('a switch flipped', () {
    Widget page(
      GlassStyle style,
      RawMotionMode mode,
      bool on,
      ValueChanged<bool> flip,
    ) => RawMotionScope(
      mode: mode,
      child: Directionality(
        textDirection: TextDirection.ltr,
        child: GlassScope(
          style: style,
          child: Overlay.wrap(
            child: Center(
              child: GlassSwitch(value: on, onChanged: flip),
            ),
          ),
        ),
      ),
    );

    Future<List<double>> flip(
      WidgetTester t,
      GlassStyle style,
      RawMotionMode mode,
    ) async {
      var on = false;
      await t.pumpWidget(
        StatefulBuilder(
          builder: (context, set) =>
              page(style, mode, on, (v) => set(() => on = v)),
        ),
      );
      await t.pumpAndSettle();
      await t.tap(find.byType(GlassSwitch));
      final motion = t.widget<LensPane>(find.byType(LensPane)).motion;
      final way = [
        for (var i = 0; i < 60; i++)
          await t.pump(frame).then((_) => motion.middle),
      ];
      await t.pumpAndSettle();
      return way;
    }

    testWidgets(
      'with Reduce Motion goes as the standard style does, whatever the style',
      (t) async {
        final standard = await flip(
          t,
          GlassStyle.standard,
          RawMotionMode.reduced,
        );
        for (final style in [GlassStyle.ice, GlassStyle.soapBubble]) {
          expect(
            await flip(t, style, RawMotionMode.reduced),
            standard,
            reason: '$style',
          );
        }
      },
    );

    testWidgets(
      "with all motion goes by the style's feel, and never further past its place than the standard one",
      (t) async {
        final standard = await flip(t, GlassStyle.standard, RawMotionMode.full),
            ice = await flip(t, GlassStyle.ice, RawMotionMode.full),
            soap = await flip(t, GlassStyle.soapBubble, RawMotionMode.full);
        expect(ice, isNot(standard));
        final end = standard.last;
        double past(List<double> way) =>
            way.map((x) => x - end).reduce((a, b) => a > b ? a : b);
        expect(
          past(ice),
          lessThanOrEqualTo(.01),
          reason: 'ice never swings past its place',
        );
        expect(
          past(soap),
          lessThanOrEqualTo(past(standard) + .01),
          reason: 'to the ends of its row a soap bubble goes as the standard glass does',
        );
      },
    );
  });

  testWidgets(
    'words on every style read at least as well as on the standard glass, or at 4.5:1',
    (t) async {
      await ready(t);
      double lum(List<int> c) {
        double ch(int v) => v / 255 <= .04045
            ? v / 255 / 12.92
            : math.pow((v / 255 + .055) / 1.055, 2.4).toDouble();
        return .2126 * ch(c[0]) + .7152 * ch(c[1]) + .0722 * ch(c[2]);
      }

      double ratio(double a, double b) =>
          (math.max(a, b) + .05) / (math.min(a, b) + .05);
      const grounds = [
        Color(0xFFFFFFFF),
        Color(0xFF000000),
        Color(0xFF808080),
        Color(0xFF34C759),
      ];
      Future<double> worst(
        GlassStyle style,
        Brightness brightness, {
        required bool dense,
        required bool contrast,
      }) async {
        var least = double.infinity;
        for (final ground in grounds) {
          Future<Seen> shot(Color ink) async {
            await t.pumpWidget(
              stage(
                GlassButton(
                  key: UniqueKey(),
                  size: GlassButtonSize.large,
                  onPressed: () {},
                  child: Text(
                    'HHHH',
                    style: TextStyle(
                      color: ink == const Color(0x00000000) ? ink : null,
                    ),
                  ),
                ),
                style: style,
                brightness: brightness,
                dense: dense,
                contrast: contrast,
                color: ground,
              ),
            );
            return see(t);
          }

          final bare = await shot(const Color(0x00000000)),
              inked = await shot(const Color(0xFF000001));
          final box = t.getRect(find.text('HHHH'));
          final ink = lum(inked.colour(box.center));
          for (var y = box.top + 1; y < box.bottom - 1; y++) {
            for (var x = box.left + 1; x < box.right - 1; x += 2) {
              least = math.min(
                least,
                ratio(ink, lum(bare.colour(Offset(x, y)))),
              );
            }
          }
        }
        return least;
      }

      final low = <String>[];
      for (final (dense, contrast) in [
        (false, false),
        (true, false),
        (false, true),
      ]) {
        for (final brightness in Brightness.values) {
          final standard = await worst(
            GlassStyle.standard,
            brightness,
            dense: dense,
            contrast: contrast,
          );
          for (final (name, style) in [
            ('ice', GlassStyle.ice),
            ('soap bubble', GlassStyle.soapBubble),
          ]) {
            final own = await worst(
              style,
              brightness,
              dense: dense,
              contrast: contrast,
            );
            if (own < .95 * math.min(standard, 4.5)) {
              low.add(
                '$name, ${brightness.name}, dense $dense, contrast $contrast: $own against $standard',
              );
            }
          }
        }
      }
      expect(low, isEmpty);
    },
  );

  testWidgets(
    "a chosen tab, a chosen segment and a menu's checked row read on every style at least as well as on the standard glass",
    (t) async {
      await ready(t);
      Future<double> words(Finder found) => _reads(t, found);

      Future<double> read(
        String part,
        GlassStyle style,
        Brightness brightness,
        Color ground,
      ) async {
        final child = switch (part) {
          'tab' => SizedBox(
            width: 400,
            child: GlassTabBar(
              index: 2,
              onChanged: (_) {},
              tabs: const [
                GlassTab(label: 'Today'),
                GlassTab(label: 'Tasks'),
                GlassTab(label: 'Time'),
                GlassTab(label: 'Settings'),
              ],
            ),
          ),
          'segment' => SizedBox(
            width: 300,
            child: GlassSegmentedControl<int>(
              value: 1,
              onChanged: (_) {},
              children: const {
                0: Text('Day'),
                1: Text('Week'),
                2: Text('Month'),
              },
            ),
          ),
          _ => Overlay.wrap(
            child: Align(
              alignment: Alignment.topCenter,
              child: GlassMenuPicker<String>(
                value: 'Time',
                options: const ['Today', 'Time', 'Settings'],
                onChanged: (_) {},
                glass: true,
              ),
            ),
          ),
        };
        await t.pumpWidget(
          stage(
            KeyedSubtree(key: UniqueKey(), child: child),
            style: style,
            brightness: brightness,
            color: ground,
          ),
        );
        await t.pump(const Duration(seconds: 1));
        if (part != 'menu') {
          return words(find.text(part == 'tab' ? 'Time' : 'Week'));
        }
        await t.tap(find.byType(GlassMenuPicker<String>));
        await t.pumpAndSettle();
        return words(
          find.descendant(
            of: find.byType(GlassRow),
            matching: find.text('Time'),
          ),
        );
      }

      final low = <String>[];
      for (final brightness in Brightness.values) {
        final grounds = brightness == Brightness.light
            ? const [Color(0xFFFFFFFF), Color(0xFFF2F2F7), Color(0xFF808080)]
            : const [Color(0xFF000000), Color(0xFF1C1C1E), Color(0xFF808080)];
        for (final part in ['tab', 'segment', 'menu']) {
          for (final ground in grounds) {
            final standard = await read(
              part,
              GlassStyle.standard,
              brightness,
              ground,
            );
            for (final (name, style) in [
              ('ice', GlassStyle.ice),
              ('soap bubble', GlassStyle.soapBubble),
            ]) {
              final own = await read(part, style, brightness, ground);
              if (own < .95 * math.min(standard, 4.5)) {
                low.add(
                  '$part, $name, ${brightness.name} on $ground: $own against $standard',
                );
              }
            }
          }
        }
      }
      expect(low, isEmpty);
    },
  );

  testWidgets(
    "a style's optics hold where everything may be seen, and give way to Reduce Transparency and Increase Contrast",
    (t) async {
      Future<GlassLook> of(
        GlassStyle style, {
        bool? dense,
        bool contrast = false,
      }) async {
        late BuildContext at;
        await t.pumpWidget(
          stage(
            Builder(
              builder: (context) {
                at = context;
                return const SizedBox();
              },
            ),
            style: style,
            dense: dense,
            contrast: contrast,
          ),
        );
        return lookOf(at, GlassKind.regular, null);
      }

      expect(
        const GlassStyle(feel: GlassFeel(bounciness: 0)).optics,
        same(GlassOptics.standard),
      );
      expect((await of(GlassStyle.standard)).optics, isNull);
      expect(
        (await of(const GlassStyle(feel: GlassFeel(bounciness: 0)))).optics,
        isNull,
        reason: 'a style with only a feel has the measured optics',
      );
      for (final style in [GlassStyle.ice, GlassStyle.soapBubble]) {
        expect((await of(style)).optics, style.optics, reason: '$style');
        expect((await of(style, dense: true)).optics, isNull);
        expect((await of(style, contrast: true)).optics, isNull);
      }
    },
  );

  testWidgets(
    "every style's chosen tab, in the accent as Default's is, reads as well as Default's on a page of middling tone, as over a photograph",
    (t) async {
      await ready(t);
      final low = <String>[], seen = <String>[];
      for (final (brightness, ground) in const [
        (Brightness.light, Color(0xFF8E8E93)),
        (Brightness.dark, Color(0xFF48484A)),
      ]) {
        Future<(double, Color)> chosen(GlassStyle style) async {
          await t.pumpWidget(
            stage(
              SizedBox(
                width: 400,
                child: GlassTabBar(
                  key: UniqueKey(),
                  index: 2,
                  onChanged: (_) {},
                  tabs: const [
                    GlassTab(label: 'Today'),
                    GlassTab(label: 'Tasks'),
                    GlassTab(label: 'Time'),
                    GlassTab(label: 'Settings'),
                  ],
                ),
              ),
              style: style,
              brightness: brightness,
              color: ground,
            ),
          );
          await t.pump(const Duration(seconds: 1));
          final words = t
              .widgetList<RichText>(
                find.descendant(
                  of: find.text('Time'),
                  matching: find.byType(RichText),
                  matchRoot: true,
                ),
              )
              .first;
          return (await _reads(t, find.text('Time')), words.text.style!.color!);
        }

        final (standard, accent) = await chosen(GlassStyle.standard);
        for (final (name, style) in [
          ('ice', GlassStyle.ice),
          ('soap bubble', GlassStyle.soapBubble),
        ]) {
          final (own, colour) = await chosen(style);
          seen.add(
            '$name, ${brightness.name}: ${own.toStringAsFixed(2)} '
            '(Default ${standard.toStringAsFixed(2)})',
          );
          expect(colour, accent, reason: '$name, ${brightness.name}');
          if (own < standard - .02) low.add(seen.last);
        }
      }
      expect(low, isEmpty, reason: seen.join('; '));
    },
  );

  testWidgets("every style's glass is plainly not Default's", (t) async {
    await ready(t);
    // Over stripes, which show how much glass blurs, bends and parts the page, as well as its colour and light.
    Future<Seen> shot(GlassStyle style, Brightness brightness) async {
      await t.pumpWidget(
        stage(
          Stack(
            alignment: Alignment.center,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  for (var i = 0; i < 40; i++)
                    SizedBox(
                      width: 6,
                      height: 200,
                      child: ColoredBox(
                        color: i.isEven
                            ? const Color(0xFF1C1C1E)
                            : const Color(0xFFF2F2F7),
                      ),
                    ),
                ],
              ),
              Glass(
                key: UniqueKey(),
                brightness: brightness,
                child: const SizedBox(width: 160, height: 80),
              ),
            ],
          ),
          style: style,
          brightness: brightness,
        ),
      );
      await t.pump(const Duration(seconds: 1));
      return see(t);
    }

    final apart = <String, double>{};
    for (final brightness in Brightness.values) {
      final standard = await shot(GlassStyle.standard, brightness);
      final glass = t.getRect(find.byType(Glass));
      for (final (name, style) in [
        ('ice', GlassStyle.ice),
        ('soap bubble', GlassStyle.soapBubble),
      ]) {
        final own = await shot(style, brightness);
        var sum = 0.0, n = 0;
        for (var y = glass.top + 2; y < glass.bottom - 2; y += 4) {
          for (var x = glass.left + 2; x < glass.right - 2; x += 3) {
            final a = own.colour(Offset(x, y)),
                b = standard.colour(Offset(x, y));
            for (var i = 0; i < 3; i++) {
              sum += (a[i] - b[i]).abs();
              n++;
            }
          }
        }
        apart['$name, ${brightness.name}'] = sum / n;
      }
    }
    // Styles have no colour: Ice is set apart by its frost alone, some 9 levels by day and 11 by night.
    expect(
      apart.values.reduce(math.min),
      greaterThanOrEqualTo(8),
      reason: 'levels apart from Default, on average: $apart',
    );
  });

  group('two drops pulled apart', () {
    Future<List<int>> between(
      WidgetTester t,
      GlassStyle style,
      RawMotionMode mode,
    ) async {
      Widget drops(double gap) => RawMotionScope(
        mode: mode,
        child: stage(
          GlassGroup(
            spacing: 24,
            child: SizedBox(
              width: 220,
              height: 80,
              child: Stack(
                children: [
                  const Positioned(
                    left: 0,
                    top: 0,
                    child: Glass(
                      shape: GlassShape.capsule(),
                      child: SizedBox.square(dimension: 80),
                    ),
                  ),
                  Positioned(
                    left: 80 + gap,
                    top: 0,
                    child: const Glass(
                      shape: GlassShape.capsule(),
                      child: SizedBox.square(dimension: 80),
                    ),
                  ),
                ],
              ),
            ),
          ),
          style: style,
          color: const Color(0xFF000000),
        ),
      );
      await t.pumpWidget(drops(4));
      await t.pump(frame);
      // Past where Default's touch (half the spacing), short of where a thread of 1.5 thins away (half of one and a half spacings).
      await t.pumpWidget(drops(15));
      await t.pump(frame);
      final box = t.getRect(find.byType(Glass).first);
      return (await see(t)).colour(box.centerRight + const Offset(10, 0));
    }

    testWidgets(
      'by a sticky style keep a thread between them; by Default or with Reduce Motion they part',
      (t) async {
        await ready(t);
        const sticky = GlassStyle(feel: GlassFeel(stickiness: 1.5));
        final page = [0, 0, 0];
        int far(List<int> c) =>
            [for (var i = 0; i < 3; i++) (c[i] - page[i]).abs()]
                .reduce(math.max);
        expect(
          far(await between(t, GlassStyle.standard, RawMotionMode.full)),
          lessThan(4),
          reason: 'apart, with no glass between them',
        );
        expect(
          far(await between(t, sticky, RawMotionMode.full)),
          greaterThan(40),
          reason: 'a sticky style stays joined',
        );
        expect(
          far(await between(t, sticky, RawMotionMode.reduced)),
          lessThan(4),
          reason: 'with Reduce Motion as Default',
        );
      },
    );
  });

  testWidgets("a submenu beside an iPad's menu is of the menu's glass", (
    t,
  ) async {
    await ready(t);
    for (final style in [GlassStyle.ice, GlassStyle.soapBubble]) {
      await t.pumpWidget(const SizedBox());
      await t.pumpWidget(
        stage(
          Overlay.wrap(
            child: Align(
              alignment: Alignment.topLeft,
              child: Padding(
                padding: const EdgeInsets.all(60),
                child: GlassMenu(
                  items: [
                    GlassMenuItem.submenu(
                      label: 'Sort',
                      items: [
                        for (final name in ['Date', 'Name', 'Size', 'Kind'])
                          GlassMenuItem(label: name, onSelected: () {}),
                      ],
                    ),
                    for (final name in ['Cut', 'Copy', 'Paste'])
                      GlassMenuItem(label: name, onSelected: () {}),
                  ],
                  child: const SizedBox.square(key: Key('menu'), dimension: 48),
                ),
              ),
            ),
          ),
          color: const Color(0xFF3C78B4),
          style: style,
          size: const Size(820, 1180),
        ),
      );
      await t.tap(find.byKey(const Key('menu')));
      await t.pumpAndSettle();
      await t.tap(find.text('Sort'));
      await t.pumpAndSettle();
      final seen = await see(t);
      List<int> middle(String name) => seen.colour(
        t
            .getRect(
              find
                  .ancestor(
                    of: find.text(name),
                    matching: find.byType(GlassRow),
                  )
                  .first,
            )
            .center,
      );
      final menu = middle('Paste'), sub = middle('Size');
      for (var i = 0; i < 3; i++) {
        expect(sub[i], closeTo(menu[i], 4), reason: '$style: $sub, $menu');
      }
    }
  });

  // Where words lie on a style's glass it is as light or dark as they need: that place goes with the words, on glass that flows together too.
  testWidgets('glass in a group follows words that change on it', (t) async {
    await ready(t);
    const words = Color(0xFFFFFFFF);
    Widget group(Alignment at) => stage(
      GlassGroup(
        child: Glass(
          kind: GlassKind.clear,
          child: SizedBox(
            width: 300,
            height: 44,
            child: Align(
              alignment: at,
              child: const Text('Go', style: TextStyle(color: words)),
            ),
          ),
        ),
      ),
      color: const Color(0xFFFFFFFF),
      style: GlassStyle.ice,
    );
    await t.pumpWidget(group(Alignment.centerRight));
    await t.pump(const Duration(seconds: 1));
    final right = await see(t);
    await t.pumpWidget(const SizedBox());
    await t.pumpWidget(group(Alignment.centerLeft));
    await t.pump(const Duration(seconds: 1));
    final left = await see(t);
    expect(left.changed(right, by: 8).width, greaterThan(200));
    await t.pumpWidget(group(Alignment.centerRight));
    await t.pump(const Duration(seconds: 1));
    expect((await see(t)).changed(right, by: 0), Rect.zero);
  });

  testWidgets(
    'a popover is standard glass again once a style is gone, and changes from there',
    (t) async {
      await ready(t);
      Future<void> show(GlassStyle style, {bool? dense}) => t.pumpWidget(
        stage(
          Overlay.wrap(
            child: Center(
              child: GlassPopover(
                open: true,
                content: (context) => const SizedBox(width: 200, height: 120),
                child: const SizedBox(width: 48, height: 48),
              ),
            ),
          ),
          style: style,
          dense: dense,
        ),
      );
      await show(GlassStyle.standard);
      await t.pumpAndSettle();
      final first = await see(t);
      await show(GlassStyle.ice);
      await t.pumpAndSettle();
      expect((await see(t)).changed(first), isNot(Rect.zero));
      await show(GlassStyle.standard);
      await t.pumpAndSettle();
      expect((await see(t)).changed(first, by: 0), Rect.zero);
      // The first frame of a change is still the glass it changes from.
      await show(GlassStyle.standard, dense: true);
      expect((await see(t)).changed(first, by: 3), Rect.zero);
    },
  );
}

double _lum(List<int> c) {
  double ch(int v) => v / 255 <= .04045
      ? v / 255 / 12.92
      : math.pow((v / 255 + .055) / 1.055, 2.4).toDouble();
  return .2126 * ch(c[0]) + .7152 * ch(c[1]) + .0722 * ch(c[2]);
}

double _ratio(double a, double b) =>
    (math.max(a, b) + .05) / (math.min(a, b) + .05);

// The strongest ink among the words against the ground just beside them, at its worse side.
Future<double> _reads(WidgetTester t, Finder found) async {
  final seen = await see(t), box = _letters(t, found);
  var least = double.infinity;
  for (final side in [
    box.centerLeft - const Offset(4, 0),
    box.centerRight + const Offset(4, 0),
  ]) {
    final ground = _lum(seen.colour(side));
    var best = 1.0;
    for (var y = box.top; y < box.bottom; y++) {
      for (var x = box.left; x < box.right; x++) {
        best = math.max(
          best,
          _ratio(_lum(seen.colour(Offset(x + .5, y + .5))), ground),
        );
      }
    }
    least = math.min(least, best);
  }
  return least;
}

// Where a label's letters lie, beside which its glass is read: a label its row stretches, as a menu's, is wider than its words.
Rect _letters(WidgetTester t, Finder found) {
  final words = t.renderObject<RenderParagraph>(
        find
            .descendant(
              of: found.first,
              matching: find.byType(RichText),
              matchRoot: true,
            )
            .first,
      ),
      boxes = words.getBoxesForSelection(
        TextSelection(
          baseOffset: 0,
          extentOffset: words.text.toPlainText().length,
        ),
      );
  if (boxes.isEmpty) return t.getRect(found.first);
  final box = boxes
      .map((b) => b.toRect())
      .reduce((a, b) => a.expandToInclude(b));
  return Rect.fromPoints(
    words.localToGlobal(box.topLeft),
    words.localToGlobal(box.bottomRight),
  );
}
