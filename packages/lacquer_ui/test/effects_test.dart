// LacquerOrnament: each knob takes off its own layer and only it; full is
// the default and draws as before; the identity core and the laws hold in
// every preset (focus inside the material at 3:1, a press that shows with
// its words 4.5:1, words 4.5:1 across Folio, the 40 px touch floor).
// ignore_for_file: avoid_relative_lib_imports
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_ui.dart';

import '../example/lib/kit_gallery/folio/folio.dart';
import 'law_support.dart';
import 'palettes.dart';

const _keys = [
  'head',
  'primary',
  'button',
  'chip',
  'check',
  'switch-off',
  'switch-on',
  'card',
  'band',
];

Widget _sampler() => Padding(
  padding: const EdgeInsets.all(16),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const LacquerSectionHeader(Text('Details'), key: ValueKey('head')),
      Row(
        children: [
          LacquerButton.primary(
            key: const ValueKey('primary'),
            onPressed: () {},
            child: const Text('Save'),
          ),
          const SizedBox(width: 16),
          LacquerButton(
            key: const ValueKey('button'),
            onPressed: () {},
            child: const Text('Edit'),
          ),
          const SizedBox(width: 16),
          LacquerChip(
            key: const ValueKey('chip'),
            label: const Text('Essays'),
            selected: true,
            onSelected: (_) {},
          ),
        ],
      ),
      const SizedBox(height: 16),
      Row(
        children: [
          LacquerCheckbox(
            key: const ValueKey('check'),
            value: true,
            onChanged: (_) {},
          ),
          const SizedBox(width: 24),
          LacquerSwitch(
            key: const ValueKey('switch-off'),
            value: false,
            onChanged: (_) {},
          ),
          const SizedBox(width: 24),
          LacquerSwitch(
            key: const ValueKey('switch-on'),
            value: true,
            onChanged: (_) {},
          ),
        ],
      ),
      const SizedBox(height: 16),
      const SizedBox(
        width: 320,
        child: LacquerCard(
          key: ValueKey('card'),
          child: Text('A card standing on its own'),
        ),
      ),
      const SizedBox(height: 16),
      const SizedBox(
        width: 360,
        child: LacquerFrameBand(key: ValueKey('band')),
      ),
    ],
  ),
);

Future<(Shot, Map<String, Rect>)> _draw(
  WidgetTester tester,
  LacquerThemeData theme,
) async {
  window(tester, 520, 420);
  await tester.pumpWidget(host(theme, _sampler()));
  await settle(tester, 8);
  final shot = await shoot(tester);
  final rects = {
    for (final k in _keys) k: rectOf(tester, find.byKey(ValueKey(k))),
  };
  return (shot, rects);
}

// Which sampled part [p] falls in ('' for none).
String _partAt(Map<String, Rect> rects, (int, int) p) {
  final o = Offset(p.$1 + 0.5, p.$2 + 0.5);
  for (final MapEntry(:key, :value) in rects.entries) {
    if (value.contains(o)) return key;
  }
  return '';
}

// How far [p] stands in from [r]'s nearest edge.
double _depth(Rect r, (int, int) p) {
  final x = p.$1 + 0.5, y = p.$2 + 0.5;
  return [x - r.left, r.right - x, y - r.top, r.bottom - y].reduce(math.min);
}

void main() {
  setUpAll(loadLacquerFonts);
  tearDown(
    () => FocusManager.instance.highlightStrategy =
        FocusHighlightStrategy.automatic,
  );

  test('full is the default, and the presets are what they say', () {
    for (final (p, b) in everyLacquer) {
      expect(lacquerPreset(p, b).ornament, LacquerOrnament.full);
    }
    // ignore: use_named_constants, the default constructor is what is tested
    expect(LacquerOrnament.full, const LacquerOrnament());
    expect(LacquerOrnament.quiet.frame, LacquerFrame.plain);
    expect(LacquerOrnament.quiet.trim, LacquerTrim.restrained);
    expect(LacquerOrnament.quiet.rule, LacquerRule.speedLines);
    expect(LacquerOrnament.quiet.grain, LacquerGrain.none);
    expect(LacquerOrnament.plain.trim, LacquerTrim.none);
    expect(LacquerOrnament.plain.rule, LacquerRule.none);
    expect(LacquerOrnament.plain.polish, 0);
    expect(LacquerOrnament.presets.keys, ['full', 'quiet', 'plain']);
  });

  test('copyWith, lerp and diagnostics', () {
    final o = LacquerOrnament.full.copyWith(
      frame: LacquerFrame.pearl,
      polish: 0.5,
    );
    expect(o.frame, LacquerFrame.pearl);
    expect(o.trim, LacquerTrim.restrained);
    expect(o.polish, 0.5);
    final mid = LacquerOrnament.lerp(
      LacquerOrnament.full,
      LacquerOrnament.plain,
      0.25,
    );
    expect(mid.polish, closeTo(0.75, 1e-9));
    expect(mid.frame, LacquerFrame.ribbed, reason: 'switches half way');
    expect(
      LacquerOrnament.lerp(
        LacquerOrnament.full,
        LacquerOrnament.plain,
        0.75,
      ).trim,
      LacquerTrim.none,
    );
    final theme = lacquerPreset(
      'noire',
      Brightness.dark,
      ornament: LacquerOrnament.quiet,
    );
    expect(theme.frame, LacquerFrame.plain);
    expect(
      LacquerThemeData.lerp(
        theme,
        theme.copyWith(ornament: LacquerOrnament.full),
        1,
      ).ornament,
      LacquerOrnament.full,
    );
    expect(theme.copyWith().ornament, LacquerOrnament.quiet);
    expect(theme == theme.copyWith(), isTrue);
    expect(theme == theme.copyWith(ornament: LacquerOrnament.plain), isFalse);
    final props = DiagnosticPropertiesBuilder();
    LacquerOrnament.plain.debugFillProperties(props);
    final names = props.properties.map((p) => p.name).toList();
    expect(
      names,
      containsAll([
        'frame',
        'trim',
        'rule',
        'polish',
        'grain',
        'inlay',
        'step',
      ]),
    );
  });

  for (final b in Brightness.values) {
    for (final p in const ['noire', 'lapis']) {
      LacquerThemeData base() => lacquerPreset(p, b);
      LacquerThemeData tuned(LacquerOrnament o) =>
          lacquerPreset(p, b, ornament: o);

      testWidgets(
        'full draws as a theme with no ornament given, $p by ${b.name}',
        (tester) async {
          final (a, _) = await _draw(tester, base());
          final (z, _) = await _draw(tester, tuned(LacquerOrnament.full));
          expect(changed(a, z), isEmpty);
        },
      );

      testWidgets(
        'frame plain takes off the frame\'s pattern alone, $p by ${b.name}',
        (tester) async {
          final (a, rects) = await _draw(tester, base());
          final (z, _) = await _draw(
            tester,
            tuned(LacquerOrnament.full.copyWith(frame: LacquerFrame.plain)),
          );
          final moved = changed(a, z);
          expect(moved, isNotEmpty, reason: 'the crosscuts go');
          for (final m in moved) {
            final part = _partAt(rects, m);
            expect(
              part == 'band' ||
                  (part == 'card' && _depth(rects['card']!, m) <= 10),
              isTrue,
              reason:
                  'only the card\'s border and the band change ($m in "$part")',
            );
          }
          // The two strings stay: the band's top string is still brass.
          final band = rects['band']!;
          final string = z.at(
            band.center.dx.floor() + 40,
            (band.top + 1.5).floor(),
          );
          expect(
            deltaE(string, tuned(LacquerOrnament.plain).colors.metal),
            lessThan(12),
            reason: 'the band keeps its strings ($string)',
          );
        },
      );

      testWidgets('trim none takes off the trim alone, $p by ${b.name}', (
        tester,
      ) async {
        final (a, rects) = await _draw(tester, base());
        final (z, _) = await _draw(
          tester,
          tuned(LacquerOrnament.full.copyWith(trim: LacquerTrim.none)),
        );
        final moved = changed(a, z);
        expect(moved, isNotEmpty, reason: 'the hardware goes');
        for (final m in moved) {
          final part = _partAt(rects, m);
          expect(
            const [
              'primary',
              'button',
              'chip',
              'check',
              'switch-off',
              'switch-on',
            ].contains(part),
            isTrue,
            reason: 'only the small parts change ($m in "$part")',
          );
        }
      });

      testWidgets(
        'section rules off takes off the speed lines alone, $p by ${b.name}',
        (tester) async {
          final (a, rects) = await _draw(tester, base());
          final (z, _) = await _draw(
            tester,
            tuned(LacquerOrnament.full.copyWith(rule: LacquerRule.none)),
          );
          final moved = changed(a, z);
          expect(moved, isNotEmpty);
          // Where the words' letters end (their text box runs the width).
          final words = paragraphOf(tester, find.text('DETAILS'));
          final boxes = words.getBoxesForSelection(
            const TextSelection(baseOffset: 0, extentOffset: 7),
          );
          final end = words
              .localToGlobal(
                Offset(boxes.map((x) => x.right).reduce(math.max), 0),
              )
              .dx;
          for (final m in moved) {
            expect(_partAt(rects, m), 'head', reason: '$m');
            expect(m.$1 + 0.5, greaterThan(end), reason: 'after the words');
          }
        },
      );

      testWidgets('grain off flattens the switch alone, $p by ${b.name}', (
        tester,
      ) async {
        final (a, rects) = await _draw(tester, base());
        final (z, _) = await _draw(
          tester,
          tuned(LacquerOrnament.full.copyWith(grain: LacquerGrain.none)),
        );
        final moved = changed(a, z);
        expect(moved, isNotEmpty);
        for (final m in moved) {
          expect(
            const ['switch-off', 'switch-on'].contains(_partAt(rects, m)),
            isTrue,
            reason: '$m',
          );
        }
      });

      testWidgets('polish touches only a press, $p by ${b.name}', (
        tester,
      ) async {
        final (a, rects) = await _draw(tester, base());
        final (z, _) = await _draw(
          tester,
          tuned(
            LacquerOrnament.plain.copyWith(
              frame: LacquerFrame.ribbed,
              trim: LacquerTrim.restrained,
              rule: LacquerRule.speedLines,
              grain: LacquerGrain.ebonyGaluchat,
            ),
          ),
        );
        expect(
          changed(a, z),
          isEmpty,
          reason: 'at rest polish 0 draws as full',
        );
        // Under a press the lacquer button differs, and only it.
        Future<Shot> pressed(LacquerThemeData theme) async {
          await _draw(tester, theme);
          final g = await tester.startGesture(rects['button']!.center);
          await settle(tester, 20);
          final s = await shoot(tester);
          await g.up();
          await settle(tester, 4);
          return s;
        }

        final pa = await pressed(base());
        final pz = await pressed(
          tuned(LacquerOrnament.full.copyWith(polish: 0)),
        );
        final moved = changed(pa, pz);
        expect(moved, isNotEmpty);
        for (final m in moved) {
          expect(_partAt(rects, m), 'button', reason: '$m');
        }
      });
    }
  }

  for (final MapEntry(key: name, value: ornament)
      in LacquerOrnament.presets.entries) {
    for (final (p, b) in everyLacquer) {
      testWidgets(
        'in $name, a press shows and keeps its words in $p by ${b.name}',
        (tester) async {
          window(tester, 400, 200);
          final theme = lacquerPreset(p, b, ornament: ornament);
          for (final (kind, key) in [('primary', 'p'), ('plain', 'b')]) {
            await tester.pumpWidget(
              host(
                theme,
                Center(
                  child: kind == 'primary'
                      ? LacquerButton.primary(
                          key: ValueKey(key),
                          onPressed: () {},
                          child: const Text('Save'),
                        )
                      : LacquerButton(
                          key: ValueKey(key),
                          onPressed: () {},
                          child: const Text('Save'),
                        ),
                ),
              ),
            );
            await settle(tester, 8);
            final button = find.byKey(ValueKey(key));
            final face = faceOf(tester, button) ?? rectOf(tester, button);
            final patch = Rect.fromLTWH(
              face.left + 6,
              face.center.dy - 3,
              6,
              6,
            );
            final rest = meanIn(await shoot(tester), patch);
            final g = await tester.startGesture(face.center);
            await settle(tester, 20);
            final down = meanIn(await shoot(tester), patch);
            final words = paragraphOf(
              tester,
              find.text('SAVE'),
            ).text.style!.color!;
            await g.up();
            await settle(tester, 4);
            expect(
              deltaE(rest, down),
              greaterThanOrEqualTo(3),
              reason: '$kind: the press shows ($rest to $down)',
            );
            expect(
              contrast(words, down),
              greaterThanOrEqualTo(4.5),
              reason: '$kind: words on the press',
            );
          }
        },
      );
    }

    for (final b in Brightness.values) {
      testWidgets(
        'in $name, focus stays a mark at 3:1 inside each control by ${b.name}',
        (tester) async {
          window(tester, 400, 200);
          final theme = lacquerPreset('noire', b, ornament: ornament);
          final parts = <String, Widget Function(FocusNode)>{
            'button': (n) => LacquerButton(
              focusNode: n,
              onPressed: () {},
              child: const Text('Edit'),
            ),
            'checkbox': (n) =>
                LacquerCheckbox(focusNode: n, value: true, onChanged: (_) {}),
            'radio': (n) => LacquerRadio<int>(
              focusNode: n,
              value: 1,
              groupValue: 1,
              onChanged: (_) {},
            ),
            'switch': (n) =>
                LacquerSwitch(focusNode: n, value: false, onChanged: (_) {}),
          };
          for (final MapEntry(key: what, value: build) in parts.entries) {
            final node = FocusNode();
            await tester.pumpWidget(host(theme, Center(child: build(node))));
            await settle(tester, 8);
            final rest = await shoot(tester);
            FocusManager.instance.highlightStrategy =
                FocusHighlightStrategy.alwaysTraditional;
            node.requestFocus();
            await settle(tester, 12);
            final focused = await shoot(tester);
            final moved = changed(rest, focused);
            final marked = moved
                .where(
                  (m) =>
                      contrast(focused.at(m.$1, m.$2), rest.at(m.$1, m.$2)) >=
                      3,
                )
                .length;
            expect(
              marked,
              greaterThanOrEqualTo(12),
              reason: '$what: $marked pixels at 3:1',
            );
            node.unfocus();
            await tester.pumpWidget(const SizedBox());
            node.dispose();
            FocusManager.instance.highlightStrategy =
                FocusHighlightStrategy.automatic;
          }
        },
      );

      for (final place in const [FolioPlace.library, FolioPlace.settings]) {
        testWidgets('in $name, ${place.name} at 390 by ${b.name}: words 4.5:1 '
            'wherever they land, taps 40', (tester) async {
          debugDefaultTargetPlatformOverride = TargetPlatform.android;
          addTearDown(() => debugDefaultTargetPlatformOverride = null);
          window(tester, 390);
          final handle = tester.ensureSemantics();
          Widget app(double dx) => Transform.translate(
            offset: Offset(dx, 0),
            child: FolioApp(
              initialPlace: place,
              initialAppearance: b == Brightness.dark
                  ? FolioAppearance.dark
                  : FolioAppearance.light,
              initialOrnament: ornament,
            ),
          );
          await tester.pumpWidget(app(0));
          await settle(tester);
          await expectLater(
            tester,
            meetsGuideline(
              const MinimumTapTargetGuideline(
                size: Size(40, 40),
                link: 'Lacquer\'s touch floor',
              ),
            ),
          );
          // The guideline takes a word's ink to be its commonest dark
          // pixel. Where the rasterizer doesn't darken stems (FreeType, on
          // CI's Linux) a short word in a light weight keeps few pixels of
          // whole ink, and whether its ink or a pale edge tone is commonest
          // turns on where it lands across a pixel: so each place is read
          // at every quarter pixel across.
          for (final dx in const [0.0, 0.25, 0.5, 0.75]) {
            await tester.pumpWidget(app(dx));
            await tester.pump();
            await expectLater(
              tester,
              meetsGuideline(textContrastGuideline),
              reason: '${dx}px across',
            );
          }
          handle.dispose();
          debugDefaultTargetPlatformOverride = null;
        });
      }
    }
  }
}
