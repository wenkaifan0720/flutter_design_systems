// 2.0: a part's outline, rim and depth come from its style and its theme
// slot. Untouched, each draws as 0.3 did (the pixel guard holds that);
// given, each follows what it is given.
import 'package:flutter_test/flutter_test.dart';
import 'package:lacquer_ui/lacquer_parts.dart';

import 'law_support.dart';

const _red = Color(0xFFE01010);
const _redSide = BorderSide(color: _red, width: 4);

WidgetStateProperty<T> _all<T>(T value) => WidgetStatePropertyAll<T>(value);

Future<Shot> _show(
  WidgetTester tester,
  Widget part, {
  LacquerThemeData? theme,
  TextDirection direction = TextDirection.ltr,
}) async {
  window(tester, 480, 360);
  await tester.pumpWidget(
    host(
      theme ?? LacquerThemeData.dark(),
      Center(child: part),
      direction: direction,
    ),
  );
  await tester.pumpAndSettle();
  return shoot(tester);
}

Widget _card({LacquerStyle? style}) => LacquerCard(
  ornament: LacquerCardOrnament.quiet,
  style: style,
  child: const SizedBox(width: 220, height: 120),
);

Widget _panel({LacquerStyle? style}) =>
    LacquerPanel(style: style, child: const SizedBox(width: 220, height: 120));

Rect _corner(Rect r, [double size = 8]) =>
    Rect.fromLTWH(r.left, r.top, size, size);

List<BoxShadow>? _panelShadows(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(
    find
        .descendant(
          of: find.byType(LacquerPanel),
          matching: find.byType(DecoratedBox),
        )
        .first,
  );
  return (box.decoration as ShapeDecoration).shadows;
}

void main() {
  setUpAll(loadLacquerFonts);

  group('LacquerDecoBorder', () {
    const rect = Rect.fromLTWH(0, 0, 200, 100);

    test('cuts only the corners its radii name, at every step', () {
      for (final step in LacquerStep.values) {
        final path = LacquerDecoBorder(
          corners: const BorderRadius.only(topLeft: Radius.circular(24)),
          step: step,
        ).getOuterPath(rect);
        expect(path.contains(const Offset(2, 2)), isFalse, reason: step.name);
        expect(path.contains(const Offset(198, 2)), isTrue, reason: step.name);
        expect(path.contains(const Offset(2, 98)), isTrue, reason: step.name);
        expect(path.contains(const Offset(198, 98)), isTrue, reason: step.name);
      }
    });

    test('a clip is a chamfer, a notch a square step', () {
      Path cut(LacquerStep step) => LacquerDecoBorder(
        corners: const BorderRadius.all(Radius.circular(24)),
        step: step,
      ).getOuterPath(rect);
      // Outside the chamfer's diagonal.
      const p = Offset(5, 12);
      expect(cut(LacquerStep.clip).contains(p), isFalse);
      // Past the diagonal but inside the 24 square the notch takes away.
      const q = Offset(18, 18);
      expect(cut(LacquerStep.clip).contains(q), isTrue);
      expect(cut(LacquerStep.notch).contains(q), isFalse);
    });

    test('a directional corner follows the reading direction', () {
      const border = LacquerDecoBorder(
        corners: BorderRadiusDirectional.only(topStart: Radius.circular(24)),
        step: LacquerStep.clip,
      );
      final rtl = border.getOuterPath(rect, textDirection: TextDirection.rtl);
      expect(rtl.contains(const Offset(198, 2)), isFalse);
      expect(rtl.contains(const Offset(2, 2)), isTrue);
    });

    test('without corners it is the cut it always was', () {
      const old = LacquerDecoBorder(cut: 10);
      expect(old.corners, isNull);
      expect(old.step, LacquerStep.setback);
      expect(
        old.getOuterPath(rect).getBounds(),
        const LacquerDecoBorder(corners: BorderRadius.all(Radius.circular(10)))
            .getOuterPath(rect)
            .getBounds(),
      );
    });
  });

  testWidgets('a card takes the outline its style gives', (tester) async {
    final plain = await _show(tester, _card());
    final r = rectOf(tester, find.byType(LacquerCard));
    final square = await _show(
      tester,
      _card(
        style: const LacquerStyle(
          shape: WidgetStatePropertyAll(RoundedRectangleBorder()),
        ),
      ),
    );
    expect(changed(plain, square, _corner(r)), isNotEmpty);
    final round = await _show(
      tester,
      _card(style: LacquerStyle(borderRadius: _all(BorderRadius.circular(28)))),
    );
    expect(changed(plain, round, _corner(r, 20)), isNotEmpty);
  });

  testWidgets('a card wears the rim its style gives', (tester) async {
    final shot = await _show(
      tester,
      _card(style: LacquerStyle(side: _all(_redSide))),
    );
    final r = rectOf(tester, find.byType(LacquerCard));
    expect(countNear(shot, r, _red, 12), greaterThan(100));
  });

  testWidgets("the theme's ornament step cuts a card's corners", (
    tester,
  ) async {
    final dark = LacquerThemeData.dark();
    final plain = await _show(tester, _card(), theme: dark);
    final r = rectOf(tester, find.byType(LacquerCard));
    final clip = await _show(
      tester,
      _card(),
      theme: dark.copyWith(
        ornament: dark.ornament.copyWith(step: LacquerStep.clip),
      ),
    );
    expect(changed(plain, clip, _corner(r, 16)), isNotEmpty);
  });

  testWidgets('a panel takes its shadows from its style, none when empty', (
    tester,
  ) async {
    await _show(tester, _panel());
    expect(_panelShadows(tester), hasLength(1));
    await _show(
      tester,
      _panel(
        style: const LacquerStyle(
          shadows: WidgetStatePropertyAll(<BoxShadow>[]),
        ),
      ),
    );
    expect(_panelShadows(tester), isEmpty);
  });

  testWidgets("a panel reads the theme's panel style", (tester) async {
    final dark = LacquerThemeData.dark();
    final shot = await _show(
      tester,
      _panel(),
      theme: dark.copyWith(panelStyle: LacquerStyle(side: _all(_redSide))),
    );
    final r = rectOf(tester, find.byType(LacquerPanel));
    expect(countNear(shot, r, _red, 12), greaterThan(100));
  });

  testWidgets("a dialog hands its style's depth and rim to its panel", (
    tester,
  ) async {
    await _show(
      tester,
      LacquerDialog(
        title: const Text('Move the book?'),
        content: const Text('It moves to Finished.'),
        style: LacquerStyle(
          shadows: const WidgetStatePropertyAll(<BoxShadow>[]),
          side: _all(_redSide),
        ),
      ),
    );
    expect(_panelShadows(tester), isEmpty);
    final shot = await shoot(tester);
    final r = rectOf(tester, find.byType(LacquerPanel));
    expect(countNear(shot, r, _red, 12), greaterThan(100));
  });

  testWidgets('a sheet reads the theme\'s sheet style over the dialog\'s', (
    tester,
  ) async {
    final dark = LacquerThemeData.dark();
    await _show(
      tester,
      const LacquerSheet(child: SizedBox(height: 80)),
      theme: dark.copyWith(
        dialogStyle: LacquerStyle(side: _all(_redSide)),
        sheetStyle: const LacquerStyle(
          shadows: WidgetStatePropertyAll(<BoxShadow>[]),
        ),
      ),
    );
    expect(_panelShadows(tester), isEmpty);
    final shot = await shoot(tester);
    final r = rectOf(tester, find.byType(LacquerPanel));
    expect(countNear(shot, r, _red, 12), greaterThan(100));
  });

  testWidgets('a button, a chip and a field wear the rim their style gives', (
    tester,
  ) async {
    final style = LacquerStyle(side: _all(_redSide));
    final parts = <String, (Widget, Type)>{
      'button': (
        LacquerButton(
          onPressed: () {},
          style: style,
          child: const Text('Keep'),
        ),
        LacquerButton,
      ),
      'icon button': (
        LacquerIconButton(
          onPressed: () {},
          semanticLabel: 'Close',
          style: style,
          icon: const SizedBox.square(dimension: 16),
        ),
        LacquerIconButton,
      ),
      'chip': (
        LacquerChip(
          label: const Text('Poetry'),
          selected: false,
          onSelected: (_) {},
          style: style,
        ),
        LacquerChip,
      ),
      'text field': (
        SizedBox(width: 280, child: LacquerTextField(style: style)),
        LacquerTextField,
      ),
    };
    for (final MapEntry(key: name, value: (part, type)) in parts.entries) {
      final shot = await _show(tester, part);
      final r = rectOf(tester, find.byType(type));
      expect(countNear(shot, r, _red, 12), greaterThan(40), reason: name);
    }
  });

  testWidgets('a side of no width leaves a field without its rim', (
    tester,
  ) async {
    final plain = await _show(
      tester,
      const SizedBox(width: 280, child: LacquerTextField()),
    );
    final r = rectOf(tester, find.byType(LacquerTextField));
    final bare = await _show(
      tester,
      const SizedBox(
        width: 280,
        child: LacquerTextField(
          style: LacquerStyle(side: WidgetStatePropertyAll(BorderSide.none)),
        ),
      ),
    );
    final edge = Rect.fromLTWH(r.left, r.center.dy - 4, 2, 8);
    expect(changed(plain, bare, edge), isNotEmpty);
  });

  testWidgets('a button and a field take the corners their style gives', (
    tester,
  ) async {
    final style = LacquerStyle(borderRadius: _all(BorderRadius.circular(20)));
    for (final (part, type) in <(Widget, Type)>[
      (
        LacquerButton(onPressed: () {}, child: const Text('Keep')),
        LacquerButton,
      ),
      (const SizedBox(width: 280, child: LacquerTextField()), LacquerTextField),
    ]) {
      final plain = await _show(tester, part);
      final r = rectOf(tester, find.byType(type));
      final round = await _show(
        tester,
        part is LacquerButton
            ? LacquerButton(
                onPressed: () {},
                style: style,
                child: const Text('Keep'),
              )
            : SizedBox(width: 280, child: LacquerTextField(style: style)),
      );
      expect(changed(plain, round, _corner(r)), isNotEmpty, reason: '$type');
    }
  });

  test('the 2.0 part slots copy and blend', () {
    final a = LacquerThemeData.dark();
    final s = LacquerStyle(side: _all(_redSide));
    final b = a.copyWith(
      panelStyle: s,
      sheetStyle: s,
      tooltipStyle: s,
      checkboxStyle: s,
      chartStyle: s,
    );
    expect(b.panelStyle, s);
    expect(b.sheetStyle, s);
    expect(b.tooltipStyle, s);
    expect(b.checkboxStyle, s);
    expect(b.chartStyle, s);
    expect(LacquerThemeData.lerp(a, b, 1).panelStyle, s);
    expect(LacquerThemeData.lerp(a, b, 0).panelStyle, isNull);
    expect(b == a, isFalse);
  });
}
