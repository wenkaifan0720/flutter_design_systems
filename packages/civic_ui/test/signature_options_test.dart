// Civic's own options (CivicThemeData.edge, underline, fieldSide, noticeRule, shapeScheme, glyphs, the button
// tokens, density, tabForm, tagForm, the card's and the top bar's styles, and the lettering: mapText, apply and
// withHeadings): each a value with copyWith, lerp and ==, Civic's own the default, and each drawn on a few parts by
// day and by night in the option sheets (test/goldens/options).
import 'dart:io';

import 'package:civic_ui/civic_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

import 'screens_matrix.dart' show loadScreenFonts;

CivicThemeData _own(Brightness b) =>
    b == Brightness.dark ? CivicThemeData.dark() : CivicThemeData.light();

/// One row of a sheet: its name and the theme its parts wear.
typedef _Row = (String, CivicThemeData Function(CivicThemeData own));

Widget _sheet(Brightness b, List<_Row> rows, List<Widget> Function() parts) =>
    CivicApp(
      debugShowCheckedModeBanner: false,
      theme: _own(Brightness.light),
      darkTheme: _own(Brightness.dark),
      brightness: b,
      home: Builder(
        builder: (context) {
          final own = context.civicTheme;
          return ColoredBox(
            color: own.background,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final (name, theme) in rows)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          SizedBox(
                            width: 170,
                            child: Text(name, style: context.civicText.label),
                          ),
                          Expanded(
                            child: CivicTheme(
                              data: theme(own),
                              child: Wrap(
                                spacing: 20,
                                runSpacing: 12,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                children: parts(),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          );
        },
      ),
    );

Future<void> _shot(
  WidgetTester tester,
  String name,
  Brightness b,
  Widget sheet, {
  double height = 640,
}) async {
  tester.view.physicalSize = Size(2000, height * 2);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(sheet);
  await tester.pumpAndSettle();
  expect(tester.takeException(), isNull);
  await expectLater(
    find.byType(WidgetsApp).first,
    matchesGoldenFile('goldens/options/${name}_${b.name}.png'),
  );
}

final bool _noGoldens =
    !autoUpdateGoldenFiles && !Directory('test/goldens/options').existsSync();

List<Widget> _buttons() => [
  CivicButton(onPressed: () {}, child: const Text('Continue')),
  CivicButton.secondary(onPressed: () {}, child: const Text('Save')),
  CivicButton(
    isDestructiveAction: true,
    onPressed: () {},
    child: const Text('Withdraw'),
  ),
];

List<Widget> _links() => [
  CivicLink(onPressed: () {}, child: const Text('Read the guidance')),
  CivicLink.quiet(onPressed: () {}, child: const Text('Change')),
  SizedBox(
    width: 340,
    child: CivicTabBar(
      tabs: const [
        CivicTab(label: Text('Details')),
        CivicTab(label: Text('Documents')),
        CivicTab(label: Text('History')),
      ],
      selectedIndex: 0,
      onTap: (_) {},
    ),
  ),
];

List<Widget> _fields() => [
  const SizedBox(
    width: 260,
    child: CivicTextField(labelText: 'Postcode', widthInCharacters: 10),
  ),
  CivicCheckbox(value: true, onChanged: (_) {}, labelText: 'By text'),
];

List<Widget> _notices() => [
  const SizedBox(
    width: 520,
    child: CivicInset(
      child: Text('It can take up to 5 working days to decide.'),
    ),
  ),
];

void main() {
  setUpAll(loadScreenFonts);

  group('the options are values', () {
    test("Civic's own are the defaults", () {
      final t = CivicThemeData.light();
      expect(t.edge, const CivicEdge());
      expect(t.edge.depth, 4);
      expect(t.underline, const CivicUnderline());
      expect(t.fieldSide, isNull);
      expect(t.noticeRule, 4);
      expect(t.measure, CivicLayout.readingWidth);
      expect(t.motion, CivicMotion.standard);
      expect(t.typeface, CivicTextTheme.atkinson);
      expect(t.density, RawDensity.standard);
      expect(t.controlHeight, 48);
      expect(t.choiceBox, 40);
      expect(t.tabForm, CivicTabForm.underlined);
      expect(t.tagForm, CivicTagForm.tinted);
      expect(t.mapText((text) => text), t);
      expect(t.text.apply(), t.text);
    });

    test('density, the forms and the lettering are values', () {
      final t = CivicThemeData.light();
      final roomy = t.copyWith(
        density: const RawDensity(horizontal: 2, vertical: 2),
        tabForm: CivicTabForm.boxed,
        tagForm: CivicTagForm.solid,
      );
      expect(roomy, isNot(t));
      expect(roomy.copyWith(), roomy);
      expect(roomy.controlHeight, 56);
      expect(roomy.choiceBox, 48);
      expect(t.copyWith(density: RawDensity.compact).controlHeight, 40);
      expect(CivicThemeData.lerp(t, roomy, .5).density.vertical, 1);
      expect(CivicThemeData.lerp(t, roomy, .6).tabForm, CivicTabForm.boxed);
      final big = t.mapText((text) => text.apply(fontSizeFactor: 1.5));
      expect(big.text.body.fontSize, t.text.body.fontSize! * 1.5);
      expect(big.compactText.body.fontSize, t.compactText.body.fontSize! * 1.5);
      final serif = t.text.withHeadings(
        CivicTextTheme.fraunces,
        weight: FontWeight.w600,
      );
      expect(serif.headingXL.fontFamily, CivicTextTheme.fraunces.fontFamily);
      expect(serif.headingS.fontWeight, FontWeight.w600);
      expect(serif.body, t.text.body);
    });

    test('copyWith, lerp and == on each option', () {
      const a = CivicEdge(), b = CivicEdge(depth: 8, sinks: false);
      expect(a.copyWith(), a);
      expect(a.copyWith(depth: 8, sinks: false), b);
      expect(CivicEdge.lerp(a, b, .5).depth, 6);
      expect(CivicEdge.flat.depth, 0);
      const u = CivicUnderline(),
          v = CivicUnderline(thickness: 2, hoverThickness: 5);
      expect(CivicUnderline.lerp(u, v, .5).thickness, closeTo(1.6, 1e-9));
      expect(u.thicknessAt(1), 3);
      expect(
        const CivicUnderline(show: CivicUnderlineShow.hover)
            .colorAt(const Color(0xFF000000), 0)
            .a,
        0,
      );
      expect(CivicMotion.none, isNot(CivicMotion.standard));
      final t = CivicThemeData.light();
      final u2 = t.copyWith(edge: b, underline: v, noticeRule: 8, measure: 800);
      expect(u2, isNot(t));
      expect(u2.copyWith(), u2);
      expect(CivicThemeData.lerp(t, u2, .5).noticeRule, 6);
    });
  });

  for (final b in Brightness.values) {
    testWidgets(
      'the edge sheet by ${b.name}',
      (tester) async {
        await _shot(
          tester,
          'edge',
          b,
          _sheet(b, [
            ("Civic's own: 4", (t) => t),
            ('depth 2', (t) => t.copyWith(edge: const CivicEdge(depth: 2))),
            (
              'depth 8, its colour',
              (t) => t.copyWith(
                edge: const CivicEdge(depth: 8, color: Color(0xFF0B0B0B)),
              ),
            ),
            ('flat', (t) => t.copyWith(edge: CivicEdge.flat)),
            (
              'own button tokens',
              (t) => t.copyWith(
                buttonFill: const Color(0xFF005F69),
                buttonEdge: const Color(0xFF003A40),
                destructiveFill: const Color(0xFF8E1B10),
                destructiveEdge: const Color(0xFF5A0F08),
              ),
            ),
          ], _buttons),
        );
      },
      tags: const ['goldens'],
      skip: _noGoldens,
    );

    testWidgets(
      'the link line sheet by ${b.name}',
      (tester) async {
        await _shot(
          tester,
          'underline',
          b,
          _sheet(b, [
            ("Civic's own", (t) => t),
            (
              'thin',
              (t) => t.copyWith(underline: const CivicUnderline(thickness: .8)),
            ),
            (
              'dotted, heavier',
              (t) => t.copyWith(
                underline: const CivicUnderline(
                  thickness: 2,
                  style: TextDecorationStyle.dotted,
                ),
              ),
            ),
            (
              'dashed',
              (t) => t.copyWith(
                underline: const CivicUnderline(
                  style: TextDecorationStyle.dashed,
                ),
              ),
            ),
            (
              'under a pointer only',
              (t) => t.copyWith(
                underline: const CivicUnderline(show: CivicUnderlineShow.hover),
              ),
            ),
          ], _links),
          height: 460,
        );
      },
      tags: const ['goldens'],
      skip: _noGoldens,
    );

    testWidgets(
      'the field and notice sheet by ${b.name}',
      (tester) async {
        await _shot(
          tester,
          'fields',
          b,
          _sheet(b, [
            ("Civic's own", (t) => t),
            (
              'a hairline side',
              (t) => t.copyWith(
                fieldSide: const BorderSide(color: Color(0xFF6B757D)),
                noticeRule: 2,
              ),
            ),
            (
              'a thick side in the action',
              (t) => t.copyWith(
                fieldSide: BorderSide(color: t.action, width: 3),
                noticeRule: 8,
              ),
            ),
          ], () => [..._fields(), ..._notices()]),
          height: 760,
        );
      },
      tags: const ['goldens'],
      skip: _noGoldens,
    );

    testWidgets(
      'the shapes sheet by ${b.name}',
      (tester) async {
        RawShapeScheme scheme(double s, double m) =>
            CivicThemeData.defaultShapeScheme.copyWith(
              corners: RawCornerScale(
                extraSmall: s / 2,
                small: s,
                medium: m,
                large: m + 4,
                extraLarge: m + 8,
              ),
            );
        await _shot(
          tester,
          'shapes',
          b,
          _sheet(b, [
            ("Civic's own", (t) => t),
            ('square', (t) => t.copyWith(shapeScheme: scheme(0, 0))),
            ('rounded', (t) => t.copyWith(shapeScheme: scheme(10, 14))),
            ('round ends', (t) => t.copyWith(shapeScheme: scheme(24, 16))),
          ], () => [..._buttons(), ..._fields()]),
          height: 760,
        );
      },
      tags: const ['goldens'],
      skip: _noGoldens,
    );

    testWidgets(
      'the glyphs sheet by ${b.name}',
      (tester) async {
        await _shot(
          tester,
          'glyphs',
          b,
          _sheet(
            b,
            [
              ("Civic's own", (t) => t),
              (
                "an app's own",
                (t) => t.copyWith(
                  glyphs: const RawGlyphs.icons({
                    RawGlyph.forward: LucideIcons.chevronsRight,
                    RawGlyph.chevronEnd: LucideIcons.arrowRight,
                    RawGlyph.close: LucideIcons.circleX,
                    RawGlyph.back: LucideIcons.arrowLeft,
                  }),
                ),
              ),
            ],
            () => [
              CivicButton.start(
                onPressed: () {},
                child: const Text('Start now'),
              ),
              CivicBackLink(onPressed: () {}),
              SizedBox(
                width: 320,
                child: CivicListGroup(
                  children: [
                    CivicListRow(
                      title: const Text('Your permits'),
                      onTap: () {},
                    ),
                  ],
                ),
              ),
            ],
          ),
          height: 360,
        );
      },
      tags: const ['goldens'],
      skip: _noGoldens,
    );

    testWidgets(
      'the density sheet by ${b.name}',
      (tester) async {
        await _shot(
          tester,
          'density',
          b,
          _sheet(b, [
            ("Civic's own", (t) => t),
            ('compact', (t) => t.copyWith(density: RawDensity.compact)),
            ('comfortable', (t) => t.copyWith(density: RawDensity.comfortable)),
            (
              'roomy (+2)',
              (t) => t.copyWith(
                density: const RawDensity(horizontal: 2, vertical: 2),
              ),
            ),
          ], () => [..._buttons(), ..._fields(), ..._choices()]),
          height: 1700,
        );
      },
      tags: const ['goldens'],
      skip: _noGoldens,
    );

    testWidgets(
      'the forms sheet by ${b.name}',
      (tester) async {
        await _shot(
          tester,
          'forms',
          b,
          _sheet(b, [
            ("Civic's own", (t) => t),
            (
              'boxed tabs, solid tags',
              (t) => t.copyWith(
                tabForm: CivicTabForm.boxed,
                tagForm: CivicTagForm.solid,
              ),
            ),
            (
              'bordered cards, a light band',
              (t) => t.copyWith(
                cardStyle: CivicStyle.from(
                  backgroundColor: const Color(0x00000000),
                  side: BorderSide(color: t.rule),
                ),
                topBarStyle: CivicStyle.from(
                  backgroundColor: t.background,
                  foregroundColor: t.textPrimary,
                  side: BorderSide(color: t.rule),
                ),
              ),
            ),
          ], _forms),
          height: 900,
        );
      },
      tags: const ['goldens'],
      skip: _noGoldens,
    );

    testWidgets(
      'the lettering sheet by ${b.name}',
      (tester) async {
        await _shot(
          tester,
          'lettering',
          b,
          _sheet(b, [
            ("Civic's own", (t) => t),
            (
              'serif headings',
              (t) => t.mapText(
                (text) => text.withHeadings(
                  CivicTextTheme.fraunces,
                  weight: FontWeight.w600,
                ),
              ),
            ),
            (
              'light headings',
              (t) => t.mapText(
                (text) => text.withHeadings(
                  CivicTextTheme.atkinson,
                  weight: FontWeight.w400,
                ),
              ),
            ),
            (
              'tight',
              (t) => t.mapText(
                (text) => text
                    .apply(letterSpacing: -0.3)
                    .withHeadings(
                      CivicTextTheme.atkinson,
                      letterSpacing: -0.8,
                      height: 1.05,
                    ),
              ),
            ),
            (
              'bigger (1.2)',
              (t) => t.mapText((text) => text.apply(fontSizeFactor: 1.2)),
            ),
            (
              'smaller (0.9)',
              (t) => t.mapText((text) => text.apply(fontSizeFactor: 0.9)),
            ),
          ], _lettering),
          height: 1000,
        );
      },
      tags: const ['goldens'],
      skip: _noGoldens,
    );
  }
}

List<Widget> _choices() => [
  CivicRadioGroup<String>(
    labelText: 'Vehicle',
    groupValue: 'car',
    onChanged: (_) {},
    children: const [
      CivicRadio(value: 'car', labelText: 'Car'),
      CivicRadio(value: 'van', labelText: 'Van'),
    ],
  ),
  CivicChip(label: const Text('Zone B'), selected: true, onSelected: (_) {}),
  SizedBox(
    width: 340,
    child: CivicTabBar(
      tabs: const [
        CivicTab(label: Text('Details')),
        CivicTab(label: Text('Files')),
        CivicTab(label: Text('History')),
      ],
      selectedIndex: 1,
      onTap: (_) {},
    ),
  ),
];

List<Widget> _forms() => [
  SizedBox(
    width: 340,
    child: CivicTabBar(
      tabs: const [
        CivicTab(label: Text('Details')),
        CivicTab(label: Text('Files')),
        CivicTab(label: Text('History')),
      ],
      selectedIndex: 1,
      onTap: (_) {},
    ),
  ),
  for (final tone in CivicTone.values)
    CivicTag(label: Text(tone.name), tone: tone),
  const SizedBox(
    width: 300,
    child: CivicCard(
      title: Text('Resident permit'),
      child: Text('Runs out on 3 November 2027.'),
    ),
  ),
  const SizedBox(
    width: 420,
    child: CivicTopBar(title: Text('Parking permits')),
  ),
];

List<Widget> _lettering() => [
  Builder(
    builder: (context) => SizedBox(
      width: 560,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Question 2 of 5', style: context.civicText.caption),
          Text('Your vehicle', style: context.civicText.headingXL),
          Text('Your applications', style: context.civicText.headingM),
          Text(
            'It can take up to 5 working days to decide.',
            style: context.civicText.body,
          ),
        ],
      ),
    ),
  ),
  CivicButton(onPressed: () {}, child: const Text('Continue')),
];
