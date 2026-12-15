// 2.0's signature layers: frames as values (three new, and an app's own),
// trim as pieces, the rule after a head, the switch's materials, the inlaid
// metal and polish past 1. Untouched, each draws as 0.3 did (the pixel guard
// holds that); given, each draws what it names and only that.
import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_parts.dart';

import 'law_support.dart';

LacquerThemeData _with(LacquerOrnament o) =>
    LacquerThemeData.dark().copyWith(ornament: o);

Future<Shot> _show(
  WidgetTester tester,
  Widget part,
  LacquerThemeData theme,
) async {
  window(tester, 480, 360);
  await tester.pumpWidget(host(theme, Center(child: part)));
  await tester.pumpAndSettle();
  return shoot(tester);
}

const _card = LacquerCard(
  ornament: LacquerCardOrnament.full,
  child: SizedBox(width: 300, height: 140),
);

class _Squares extends LacquerFramePainter {
  const _Squares();

  @override
  Path run(double from, double to, double top, double bottom) {
    final p = Path();
    for (var x = from; x + 3 <= to; x += 6) {
      p.addRect(Rect.fromLTRB(x, top, x + 3, bottom));
    }
    return p;
  }

  @override
  Path? keystone(double x, double top, double bottom) =>
      Path()..addOval(Rect.fromLTRB(x - 4, top, x + 4, bottom));
}

void main() {
  setUpAll(loadLacquerFonts);

  group('LacquerFrame', () {
    test('its frames by name, an app\'s own by its painter', () {
      expect(LacquerFrame.all.map((f) => f.name).toSet(), hasLength(13));
      expect(LacquerFrame.all.first, LacquerFrame.ribbed);
      expect(
        LacquerFrame.all,
        containsAll([
          LacquerFrame.sunburst,
          LacquerFrame.diamondChain,
          LacquerFrame.cloudScroll,
        ]),
      );
      const mine = LacquerFrame.custom(_Squares());
      expect(mine, const LacquerFrame.custom(_Squares()));
      expect(mine == LacquerFrame.plain, isFalse);
      expect(mine.name, 'custom');
      expect('$mine', 'LacquerFrame.custom');
    });

    for (final frame in [
      LacquerFrame.beading,
      LacquerFrame.dentil,
      LacquerFrame.sunburst,
      const LacquerFrame.custom(_Squares()),
    ]) {
      testWidgets('${frame.name} lays its own pattern on a card', (
        tester,
      ) async {
        final plain = await _show(
          tester,
          _card,
          _with(LacquerOrnament.full.copyWith(frame: LacquerFrame.plain)),
        );
        final r = rectOf(tester, find.byType(LacquerCard));
        final laid = await _show(
          tester,
          _card,
          _with(LacquerOrnament.full.copyWith(frame: frame)),
        );
        final moved = changed(plain, laid, r);
        expect(moved, isNotEmpty);
        // Only along the edges, never in the middle of the face.
        final face = r.deflate(16);
        expect(
          moved.where((m) => face.contains(Offset(m.$1 + 0.5, m.$2 + 0.5))),
          isEmpty,
        );
      });
    }
  });

  group('LacquerTrim', () {
    test('three names, pieces each on or off', () {
      expect(LacquerTrim.presets.keys, ['restrained', 'rich', 'none']);
      expect(LacquerTrim.none.isNone, isTrue);
      expect(LacquerTrim.restrained.isNone, isFalse);
      expect(LacquerTrim.rich.secondLine, isTrue);
      expect(
        LacquerTrim.restrained.copyWith(secondLine: true),
        LacquerTrim.rich,
      );
      final mid = LacquerTrim.lerp(
        LacquerTrim.restrained,
        const LacquerTrim(inset: 5.5, pins: false),
        0.25,
      );
      expect(mid.inset, closeTo(4, 1e-9));
      expect(mid.pins, isTrue, reason: 'switches half way');
      final props = DiagnosticPropertiesBuilder();
      LacquerTrim.none.debugFillProperties(props);
      expect(props.properties.map((p) => p.name), contains('equerres'));
    });

    testWidgets('a piece turned off leaves its parts bare', (tester) async {
      Widget chip() => LacquerChip(
        label: const Text('Fiction'),
        selected: false,
        onSelected: (_) {},
      );
      final full = await _show(tester, chip(), _with(LacquerOrnament.full));
      final r = rectOf(tester, find.byType(LacquerChip));
      final noPins = await _show(
        tester,
        chip(),
        _with(
          LacquerOrnament.full.copyWith(trim: const LacquerTrim(pins: false)),
        ),
      );
      expect(changed(full, noPins, r), isNotEmpty);
      final none = await _show(
        tester,
        chip(),
        _with(LacquerOrnament.full.copyWith(trim: LacquerTrim.none)),
      );
      expect(changed(noPins, none, r), isEmpty);
    });
  });

  group('LacquerRule', () {
    Future<Shot> head(WidgetTester tester, LacquerRule rule) => _show(
      tester,
      const SizedBox(width: 360, child: LacquerSectionHeader(Text('Details'))),
      _with(LacquerOrnament.full.copyWith(rule: rule)),
    );

    testWidgets('each rule draws its own line after the words', (tester) async {
      final shots = <LacquerRule, Shot>{};
      for (final rule in LacquerRule.values) {
        shots[rule] = await head(tester, rule);
      }
      final r = rectOf(tester, find.byType(LacquerSectionHeader));
      for (final rule in LacquerRule.values) {
        if (rule == LacquerRule.none) continue;
        expect(
          changed(shots[LacquerRule.none]!, shots[rule]!, r),
          isNotEmpty,
          reason: rule.name,
        );
      }
      expect(
        changed(shots[LacquerRule.single]!, shots[LacquerRule.doubled]!, r),
        isNotEmpty,
      );
      expect(
        changed(shots[LacquerRule.speedLines]!, shots[LacquerRule.fret]!, r),
        isNotEmpty,
      );
    });
  });

  group('LacquerGrain', () {
    testWidgets('each material figures the switch its own way', (tester) async {
      Widget off() => LacquerSwitch(value: false, onChanged: (_) {});
      final shots = <LacquerGrain, Shot>{};
      for (final g in LacquerGrain.values) {
        shots[g] = await _show(
          tester,
          off(),
          _with(LacquerOrnament.full.copyWith(grain: g)),
        );
      }
      final r = rectOf(tester, find.byType(LacquerSwitch));
      for (final g in LacquerGrain.values) {
        if (g == LacquerGrain.none) continue;
        expect(
          changed(shots[LacquerGrain.none]!, shots[g]!, r),
          isNotEmpty,
          reason: g.name,
        );
      }
      expect(
        changed(
          shots[LacquerGrain.coquilleDOeuf]!,
          shots[LacquerGrain.amboyna]!,
          r,
        ),
        isNotEmpty,
      );
    });
  });

  group('LacquerInlay', () {
    test('brass keeps the given metal; the others bring their own', () {
      for (final b in Brightness.values) {
        expect(LacquerInlay.brass.toneFor(b), isNull);
        for (final i in LacquerInlay.values.skip(1)) {
          expect(i.toneFor(b), isNotNull);
        }
      }
    });

    testWidgets('the inlay is the metal every part reads', (tester) async {
      late LacquerThemeData seen;
      final theme = _with(
        LacquerOrnament.full.copyWith(inlay: LacquerInlay.silver),
      );
      await tester.pumpWidget(
        host(
          theme,
          Builder(
            builder: (context) {
              seen = LacquerTheme.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(seen.colors.metal, LacquerInlay.silver.toneFor(Brightness.dark));
      expect(seen.colors.accent, seen.colors.metal);
      final brass = LacquerThemeData.dark();
      await tester.pumpWidget(
        host(
          brass,
          Builder(
            builder: (context) {
              seen = LacquerTheme.of(context);
              return const SizedBox();
            },
          ),
        ),
      );
      expect(seen.colors.metal, brass.colors.metal);
    });

    testWidgets('a card wears it', (tester) async {
      final brass = await _show(tester, _card, _with(LacquerOrnament.full));
      final r = rectOf(tester, find.byType(LacquerCard));
      final gold = await _show(
        tester,
        _card,
        _with(LacquerOrnament.full.copyWith(inlay: LacquerInlay.nacre)),
      );
      expect(changed(brass, gold, r), isNotEmpty);
    });
  });

  testWidgets('polish past 1 draws a brighter press', (tester) async {
    Widget button() =>
        LacquerButton(onPressed: () {}, child: const Text('Save'));
    final shots = <double, Shot>{};
    for (final polish in [1.0, 2.0]) {
      window(tester, 480, 360);
      await tester.pumpWidget(
        host(
          _with(LacquerOrnament.full.copyWith(polish: polish)),
          Center(child: button()),
        ),
      );
      final gesture = await tester.startGesture(
        tester.getCenter(find.byType(LacquerButton)),
      );
      await tester.pumpAndSettle();
      shots[polish] = await shoot(tester);
      await gesture.up();
      await tester.pumpAndSettle();
    }
    expect(
      changed(
        shots[1.0]!,
        shots[2.0]!,
        rectOf(tester, find.byType(LacquerButton)),
      ),
      isNotEmpty,
    );
  });
}
