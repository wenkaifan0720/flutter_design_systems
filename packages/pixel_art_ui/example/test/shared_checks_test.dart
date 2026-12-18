// ui_core_test's shared checks over every sheet of Pixel's gallery, its app's
// Today screen too, as the family's looks run them: nothing thrown; every control a
// finger or a pointer reaches is its floor's size at the least, where a
// screen reader outlines it; each control, field, checkable and tip is one
// node with its name; nothing overflows, at 200% text too; on a desk the
// pointer shows what it may do; a label sits in its control, a face in its
// frame, a shadow uncut; and the words keep their contrast. What a check
// reads as a fault but Pixel draws on purpose is in [_drawn], with why.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';
import 'package:pixel_art_ui/pixel_art_ui.dart';
import 'package:pixel_art_ui_example/main.dart';

const _label = 'Pixel';

const _sheetNames = [
  'states',
  'today',
  'reading',
  'langs',
  'inputs',
  'pickers',
  'actions',
  'containers',
  'feedback',
  'sliders',
  'charts',
  'navigation',
];
Future<void> _fonts() => pixelLoadFonts();
const _presetSheet = 'today';
final _presets = <String, Object>{
  for (final e in PixelEffects.values) e.name: e,
};
Widget _app(String sheet, _Variant v, {Object? effects}) => Gallery(
  query: {
    's': sheet,
    if (v.b == Brightness.dark) 'night': '1',
    if (v.dir == TextDirection.rtl) 'lang': 'ar',
    'ts': '${v.ts}',
    if (v.desk) 'form': 'desktop',
    if (effects != null) 'fx': (effects as PixelEffects).name,
  },
);

/// What a check reads as a fault but Pixel draws on purpose, each with why:
/// a problem of [check] holding [problem], on [sheet] (on any when null).
const _drawn = <({String? sheet, String check, String problem})>[
  // A chosen key stands raised on its band: its face is drawn smaller than
  // the cell that takes its tap (the band under it, the reach round it).
  (
    sheet: null,
    check: 'DesignLabelCheck',
    problem: 'the chosen ground fills the cell',
  ),
  // A number field's minus and plus keys are drawn inside its well, over
  // the entry: the field's node steps (increase, decrease), and a tap
  // through the semantics tree on a key lands on the field.
  (
    sheet: 'inputs',
    check: 'DesignFieldSemanticsCheck',
    problem: "on its stepper's button",
  ),
  // A tag input that is off: its tags are off with it (WCAG leaves an
  // inactive control's words out), which the field's own node says.
  (sheet: 'inputs', check: 'DesignContrastCheck', problem: 'words "Poetry"'),
  // The states matrix is a desk's table, scrolled sideways on a phone; at
  // 200% a tab bar in it scrolls too, and a tab the two scrollers cut at
  // the screen's edge is outlined a hair past where its tap is cut.
  (
    sheet: 'states',
    check: 'DesignTapTargetCheck',
    problem: 'a tap target "Day": a screen reader outlines',
  ),
];

/// The ways each sheet is seen: on a desk by day and by night (and by night
/// right to left), and on a phone by day, at 200% text, and by night right to
/// left at 200% text.
typedef _Variant = ({
  String name,
  Brightness b,
  TextDirection dir,
  bool desk,
  double ts,
});

const _variants = <_Variant>[
  (
    name: 'desk day',
    b: Brightness.light,
    dir: TextDirection.ltr,
    desk: true,
    ts: 1,
  ),
  (
    name: 'desk night',
    b: Brightness.dark,
    dir: TextDirection.ltr,
    desk: true,
    ts: 1,
  ),
  (
    name: 'desk night rtl',
    b: Brightness.dark,
    dir: TextDirection.rtl,
    desk: true,
    ts: 1,
  ),
  (
    name: 'phone day',
    b: Brightness.light,
    dir: TextDirection.ltr,
    desk: false,
    ts: 1,
  ),
  (
    name: 'phone day 200%',
    b: Brightness.light,
    dir: TextDirection.ltr,
    desk: false,
    ts: 2,
  ),
  (
    name: 'phone night rtl 200%',
    b: Brightness.dark,
    dir: TextDirection.rtl,
    desk: false,
    ts: 2,
  ),
];

/// Lays [app] out at a desk's or a phone's width, the view grown to the
/// page's whole height so that every section is built and checked.
Future<void> _show(
  WidgetTester tester,
  Widget app, {
  required bool desk,
}) async {
  final width = desk ? 1440.0 : 390.0;
  var height = desk ? 900.0 : 844.0;
  tester.view
    ..physicalSize = Size(width, height)
    ..devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(app);
  Future<void> settle() async {
    // A spinner turns for ever: a few frames lay everything out.
    for (var i = 0; i < 3; i++) {
      await tester.pump(const Duration(milliseconds: 300));
    }
  }

  await settle();
  for (var round = 0; round < 4 && height < 12000; round++) {
    var extra = 0.0;
    for (final e in find.byType(Scrollable).evaluate()) {
      final s = (e as StatefulElement).state as ScrollableState;
      if (s.position.axis != Axis.vertical ||
          !s.position.hasContentDimensions) {
        continue;
      }
      final box = e.renderObject as RenderBox?;
      if (box == null || !box.hasSize || box.size.height < height / 2) {
        continue;
      }
      extra = math.max(extra, s.position.maxScrollExtent);
    }
    if (extra < 1) break;
    height = math.min(height + extra, 12000);
    tester.view.physicalSize = Size(width, height);
    await settle();
  }
}

/// ui_core_test's shared checks for [v]. What is read off the pixels (the
/// words' contrast, a label's place in its control, a face in its frame, a
/// shadow's clip) is read at 100% text left to right; the contrast on a desk.
List<DesignCheck> _checks(_Variant v) {
  final pixels = v.ts == 1 && v.dir == TextDirection.ltr;
  return [
    const DesignCheckableCheck(label: _label),
    const DesignTextFieldNameCheck(label: _label),
    const DesignControlNodesCheck(label: _label),
    const DesignTapTargetCheck(label: _label),
    const DesignTooltipNodeCheck(label: _label),
    const DesignFieldSemanticsCheck(label: _label),
    const DesignOverflowCheck(label: _label),
    if (v.desk) const DesignCursorCheck(label: _label),
    if (pixels) ...const [
      DesignLabelCheck(label: _label),
      DesignFaceInsetCheck(label: _label),
      DesignShadowClipCheck(label: _label),
    ],
    if (pixels && v.desk) _contrast,
  ];
}

const _contrast = DesignContrastCheck(
  label: _label,
  failUnder: DesignContrastLevels(words: 4.5, largeWords: 3, icons: 3),
  pixelRatio: 1,
);

/// [problems] less what [_drawn] lets through on [sheet].
Iterable<String> _faults(
  String sheet,
  String check,
  Iterable<String> problems,
) => problems.where(
  (p) => !_drawn.any(
    (d) =>
        (d.sheet == null || d.sheet == sheet) &&
        d.check == check &&
        p.contains(d.problem),
  ),
);

void main() {
  setUpAll(_fonts);
  for (final sheet in _sheetNames) {
    for (final v in _variants) {
      testWidgets(
        '$sheet, ${v.name}',
        (tester) async {
          await _show(tester, _app(sheet, v), desk: v.desk);
          expect(tester.takeException(), isNull);
          final semantics = tester.ensureSemantics();
          final faults = <String>[];
          for (final check in _checks(v)) {
            final report = await tester.runDesignCheck(check);
            faults.addAll(
              _faults(sheet, '${check.runtimeType}', report.problems),
            );
          }
          semantics.dispose();
          DesignReport('$_label, $sheet, ${v.name}', faults).verify();
        },
        variant: TargetPlatformVariant.only(
          v.desk ? TargetPlatform.macOS : TargetPlatform.android,
        ),
      );
    }
  }
  // The words keep their contrast under each set of effects, by day and by
  // night, at twice the pixels, on the screen they matter most.
  for (final MapEntry(key: name, value: effects) in _presets.entries) {
    for (final b in Brightness.values) {
      testWidgets('contrast with the $name effects, ${b.name}', (tester) async {
        final _Variant v = (
          name: 'contrast',
          b: b,
          dir: TextDirection.ltr,
          desk: true,
          ts: 1,
        );
        await _show(
          tester,
          _app(_presetSheet, v, effects: effects),
          desk: true,
        );
        final report = await tester.runDesignCheck(
          const DesignContrastCheck(
            label: _label,
            failUnder: DesignContrastLevels(
              words: 4.5,
              largeWords: 3,
              icons: 3,
            ),
            pixelRatio: 2,
          ),
        );
        DesignReport(
          '$_label, $name, ${b.name}',
          _faults(
            _presetSheet,
            'DesignContrastCheck',
            report.problems,
          ).toList(),
        ).verify();
      }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
    }
  }

  // A timeline at twice the text, in Arabic, on a phone: a long title, and a
  // time too wide to stand beside it, which goes under it.
  testWidgets('timeline, a long entry, phone night rtl 200% in Arabic', (
    tester,
  ) async {
    final v = _variants.firstWhere((v) => v.name == 'phone night rtl 200%');
    await _show(
      tester,
      PixelApp(
        brightness: v.b,
        locale: const Locale('ar'),
        supportedLocales: const [Locale('en'), Locale('ar')],
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: TextScaler.linear(v.ts)),
          child: Directionality(textDirection: v.dir, child: child!),
        ),
        home: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            PixelCard(
              child: PixelTimeline(
                entries: [
                  PixelTimelineEntry(
                    title: 'مراجعة أخطاء الاختبار التجريبي مع المعلّم',
                    subtitle: 'الفصول من الثالث إلى السابع',
                    time: 'الخميس، ١٧ ديسمبر، ٤:٣٠ م',
                  ),
                  PixelTimelineEntry(
                    title: 'الامتحان النهائي',
                    time: 'الجمعة ٩:٠٠',
                    status: PixelTimelineStatus.upcoming,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      desk: false,
    );
    expect(tester.takeException(), isNull);
    final semantics = tester.ensureSemantics();
    final faults = <String>[];
    for (final check in _checks(v)) {
      final report = await tester.runDesignCheck(check);
      faults.addAll(report.problems);
    }
    semantics.dispose();
    DesignReport('$_label, timeline, ${v.name}', faults).verify();
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));
}
