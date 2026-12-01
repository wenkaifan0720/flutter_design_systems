// Civic's five style presets (example/lib/presets), each a style with no colours of its own and its own palette by
// day and by night: each builds, differs from Civic's own and keeps to Civic's laws; between them they show every
// option within those laws; each style leaves a palette's colours as they are and reads in Civic's own palette and in
// another (its chosen row, chip and tab apart); and each is drawn in its own colours on the preset page (a question
// with its fields and choices, a notice, a link, tabs, chips, a list and the buttons) at a phone's width and a desk's
// in the presets sheet (test/goldens/presets), at twice the pixels.
// ignore_for_file: avoid_relative_lib_imports
import 'dart:io';

import 'package:civic_ui/civic_ui.dart';
import 'package:flutter_test/flutter_test.dart';

import '../example/lib/presets/preset_page.dart';
import '../example/lib/presets/presets.dart';
import 'screens_matrix.dart' show loadScreenFonts;

String _slug(String name) => name
    .toLowerCase()
    .replaceAll(RegExp('[^a-z]+'), '_')
    .replaceAll(RegExp(r'^_|_$'), '');

final bool _noGoldens =
    !autoUpdateGoldenFiles && !Directory('test/goldens/presets').existsSync();

void main() {
  setUpAll(loadScreenFonts);

  test('every preset builds by day and by night, each its own', () {
    expect(civicStylePresets, hasLength(6));
    expect(civicStylePresets.first.palette, CivicThemeData.defaultPalette);
    for (final p in civicStylePresets.skip(1)) {
      for (final b in Brightness.values) {
        final own = b == Brightness.dark
            ? CivicThemeData.dark()
            : CivicThemeData.light();
        final theme = p.theme(b);
        expect(theme.brightness, b, reason: p.name);
        expect(theme, isNot(own), reason: p.name);
        expect(theme.copyWith(), theme, reason: p.name);
        expect(CivicThemeData.lerp(own, theme, 1), theme, reason: p.name);
        expect(CivicThemeData.lerp(own, theme, .5), isA<CivicThemeData>());
        expect(p.description, isNotEmpty);
        expect(theme.action, p.palette.swatchesFor(b).first, reason: p.name);
      }
    }
  });

  test("a preset's style leaves the palette's colours as they are", () {
    Map<String, Color> colours(CivicThemeData t) => {
      'ground': t.ground,
      'background': t.background,
      'surface': t.surface,
      'textPrimary': t.textPrimary,
      'textSecondary': t.textSecondary,
      'action': t.action,
      'onAction': t.onAction,
      'danger': t.danger,
      'success': t.success,
      'focus': t.focus,
      'border': t.border,
      'rule': t.rule,
    };
    for (final p in civicStylePresets) {
      for (final palette in [CivicThemeData.defaultPalette, archive.palette]) {
        for (final b in Brightness.values) {
          final base = CivicThemeData.fromPalette(palette, b);
          expect(colours(p.style(base)), colours(base), reason: p.name);
        }
      }
    }
  });

  // Presets keep to Civic's laws: corners square, or each step in its band (extra small 1-3, small 2-6, medium 4-12,
  // large 8-16, extra large 12-20); a solid edge under a button (2-6 deep); links underlined at rest (solid or
  // dotted); a field's strong ink side (2-3); a notice's rule of 4-8; tap floors of at least 40 and 24; density two
  // steps either way at most (controls 40 to 56); words in Atkinson at 16 or more, headings in Atkinson or Fraunces.
  // Between them they show every option within those laws. Off-law options (pill corners or corners past the bands, a
  // flat edge, a link line shown only under a pointer, a dashed, double or wavy line, a hairline field, a thin notice
  // rule, smaller floors, an app's own face) show in the option sheets and the rebrand test alone.
  test(
    "the presets keep to Civic's laws and show every option within them",
    () {
      final themes = [
        for (final p in civicStylePresets)
          for (final b in Brightness.values) p.theme(b),
      ];
      for (final t in themes) {
        final c = t.shapeScheme.corners;
        final steps = [c.extraSmall, c.small, c.medium, c.large, c.extraLarge];
        if (!steps.every((r) => r == 0)) {
          expect(c.extraSmall, inInclusiveRange(1, 3));
          expect(c.small, inInclusiveRange(2, 6));
          expect(c.medium, inInclusiveRange(4, 12));
          expect(c.large, inInclusiveRange(8, 16));
          expect(c.extraLarge, inInclusiveRange(12, 20));
        }
        expect(t.density.vertical, inInclusiveRange(-2, 2));
        expect(t.density.horizontal, inInclusiveRange(-2, 2));
        for (final ramp in [t.text, t.compactText]) {
          expect(ramp.body.fontSize, greaterThanOrEqualTo(16));
          expect(ramp.bodySmall.fontSize, greaterThanOrEqualTo(14));
          expect(ramp.body.fontFamily, CivicTextTheme.atkinson.fontFamily);
          expect(
            ramp.headingL.fontFamily,
            anyOf(
              CivicTextTheme.atkinson.fontFamily,
              CivicTextTheme.fraunces.fontFamily,
            ),
          );
        }
        expect(t.edge.depth, inInclusiveRange(2, 6));
        expect(t.underline.show, CivicUnderlineShow.always);
        expect(
          t.underline.style,
          anyOf(TextDecorationStyle.solid, TextDecorationStyle.dotted),
        );
        expect(t.fieldSide?.width ?? 2, inInclusiveRange(2, 3));
        expect(t.noticeRule, inInclusiveRange(4, 8));
        expect(t.tapTargets.touch.shortestSide, greaterThanOrEqualTo(40));
        expect(t.tapTargets.pointer.shortestSide, greaterThanOrEqualTo(24));
      }
      expect({for (final t in themes) t.edge.sinks}, {true, false});
      expect({
        for (final t in themes) t.edge.depth,
      }, containsAll([2.0, 4.0, 6.0]));
      expect(
        {for (final t in themes) t.underline.style},
        {TextDecorationStyle.solid, TextDecorationStyle.dotted},
      );
      expect(
        {for (final t in themes) t.underline.thickness}.length,
        greaterThan(2),
      );
      expect({for (final t in themes) t.fieldSide?.width ?? 2}, {2.0, 3.0});
      expect({
        for (final t in themes) t.noticeRule,
      }, containsAll([4.0, 6.0, 8.0]));
      expect({for (final t in themes) t.measure}.length, greaterThan(2));
      expect(
        {for (final t in themes) t.tapTargets.touch.shortestSide},
        {40.0, 48.0},
      );
      expect({
        for (final t in themes) t.shapeScheme.corners.medium,
      }, containsAll([0.0, 4.0, 12.0]));
      expect({for (final t in themes) t.density.vertical}, {-2.0, 0.0, 2.0});
      expect({for (final t in themes) t.tabForm}, CivicTabForm.values.toSet());
      expect({for (final t in themes) t.tagForm}, CivicTagForm.values.toSet());
      expect(
        {for (final t in themes) t.text.headingL.fontFamily},
        {
          CivicTextTheme.atkinson.fontFamily,
          CivicTextTheme.fraunces.fontFamily,
        },
      );
      expect({
        for (final t in themes) t.text.headingL.fontWeight,
      }, containsAll([FontWeight.w400, FontWeight.w600, FontWeight.w700]));
      expect({for (final t in themes) t.text.body.fontSize}.length, 3);
      expect(
        {for (final t in themes) t.cardStyle?.side != null},
        {true, false},
      );
      expect(
        {for (final t in themes) t.topBarStyle?.fill != null},
        {true, false},
      );
      expect(
        {for (final t in themes) t.motion},
        {CivicMotion.standard, CivicMotion.none},
      );
    },
  );

  for (final p in civicStylePresets) {
    for (final b in Brightness.values) {
      for (final (width, height) in const [(390.0, 1900.0), (1440.0, 1100.0)]) {
        testWidgets(
          '${p.name} by ${b.name} at ${width.toInt()}: the presets sheet',
          (tester) async {
            await _pump(tester, p.theme, b, width, height, const PresetPage());
            expect(tester.takeException(), isNull);
            await expectLater(
              find.byType(WidgetsApp).first,
              matchesGoldenFile(
                'goldens/presets/${_slug(p.name)}_${b.name}_${width.toInt()}.png',
              ),
            );
          },
          tags: const ['goldens'],
          skip: _noGoldens,
        );
      }
    }
  }

  // The chosen row, chip and tab in each preset, by day and by night: in its own colours, then its style in Civic's
  // own palette and in another preset's; each stands apart from the rest at a glance.
  for (final (i, p) in civicStylePresets.indexed) {
    final other = civicStylePresets[(i + 1) % civicStylePresets.length].palette;
    for (final (tag, palette) in [
      ('', p.palette),
      if (p.palette != CivicThemeData.defaultPalette)
        ('_in_civic', CivicThemeData.defaultPalette),
      ('_in_${other.id}', other),
    ]) {
      for (final b in Brightness.values) {
        testWidgets(
          '${p.name}${tag.replaceAll('_', ' ')} by ${b.name}: the chosen row, chip and tab',
          (tester) async {
            await _pump(
              tester,
              (b) => p.theme(b, palette: palette),
              b,
              390,
              460,
              const _Chosen(),
            );
            expect(tester.takeException(), isNull);
            await expectLater(
              find.byType(WidgetsApp).first,
              matchesGoldenFile(
                'goldens/presets/chosen_${_slug(p.name)}${tag}_${b.name}.png',
              ),
            );
          },
          tags: const ['goldens'],
          skip: _noGoldens,
        );
      }
    }
  }
}

Future<void> _pump(
  WidgetTester tester,
  CivicThemeData Function(Brightness) preset,
  Brightness b,
  double width,
  double height,
  Widget home,
) async {
  tester.view.devicePixelRatio = 2;
  tester.view.physicalSize = Size(width * 2, height * 2);
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    CivicApp(
      debugShowCheckedModeBanner: false,
      theme: preset(Brightness.light),
      darkTheme: preset(Brightness.dark),
      brightness: b,
      home: home,
    ),
  );
  await tester.pumpAndSettle();
}

/// The chosen tab, chip and row, each beside ones not chosen.
class _Chosen extends StatelessWidget {
  const _Chosen();

  @override
  Widget build(BuildContext context) => ColoredBox(
    color: context.civicTheme.ground,
    child: Padding(
      padding: const EdgeInsets.all(CivicSpacing.s16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          CivicTabBar(
            tabs: const [
              CivicTab(label: Text('Details')),
              CivicTab(label: Text('Documents')),
              CivicTab(label: Text('History')),
            ],
            selectedIndex: 1,
            onTap: (_) {},
          ),
          const SizedBox(height: CivicSpacing.s16),
          Wrap(
            spacing: CivicSpacing.s8,
            children: [
              for (final (words, on) in const [
                ('Open now', false),
                ('Zone B', true),
                ('Free', false),
              ])
                CivicChip(label: Text(words), selected: on, onSelected: (_) {}),
            ],
          ),
          const SizedBox(height: CivicSpacing.s16),
          CivicListGroup(
            children: [
              for (final (words, on) in const [
                ('Resident permit', false),
                ('Visitor permits', true),
                ('Business permit', false),
              ])
                CivicListRow(title: Text(words), selected: on, onTap: () {}),
            ],
          ),
        ],
      ),
    ),
  );
}
