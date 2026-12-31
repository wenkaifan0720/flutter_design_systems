// ui_core_test's shared checks over every sheet of Polariscope's gallery, its app's
// Today screen too, as the family's looks run them: nothing thrown; every control a
// finger or a pointer reaches is its floor's size at the least, where a
// screen reader outlines it; each control, field, checkable and tip is one
// node with its name; nothing overflows, at 200% text too; on a desk the
// pointer shows what it may do; a label sits in its control, a face in its
// frame, a shadow uncut; and the words keep their contrast. What a check
// reads as a fault but Polariscope draws on purpose is in [_drawn], with why.
//
// Reading the pixels takes minutes, so three test files share the ways a sheet is
// seen (shared_checks_light_test, _dark_test and _phone_test) and run side by side.
import 'dart:math' as math;

import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/ui_core_test.dart';
import 'package:polariscope_ui_example/sheets/charts.dart';
import 'package:polariscope_ui_example/sheets/feedback.dart';
import 'package:polariscope_ui_example/sheets/forms.dart';
import 'package:polariscope_ui_example/sheets/langs.dart';
import 'package:polariscope_ui_example/sheets/lists.dart';
import 'package:polariscope_ui_example/sheets/material.dart';
import 'package:polariscope_ui_example/sheets/navigation.dart';
import 'package:polariscope_ui_example/sheets/overlays.dart';
import 'package:polariscope_ui_example/sheets/parts.dart';
import 'package:polariscope_ui_example/sheets/pickers.dart';
import 'package:polariscope_ui_example/sheets/work.dart';
import 'package:polariscope_ui/polariscope_ui.dart';
import 'package:polariscope_ui_example/stint/today.dart';

const _label = 'Polariscope';

final _sheets = <String, Widget Function()>{
  'parts': () => const PartsSheet(),
  'forms': () => const FormsSheet(),
  'pickers': () => const PickersSheet(),
  'lists': () => const ListsSheet(),
  'navigation': () => const NavigationSheet(),
  'overlays': () => const OverlaysSheet(),
  'feedback': () => const FeedbackSheet(),
  'charts': () => const ChartsSheet(),
  'work': () => const WorkSheet(),
  'material': () => const MaterialSheet(),
  'langs': () => const LangsSheet(),
  'today': () => const StintToday(),
};
final _sheetNames = _sheets.keys;
Future<void> _fonts() => polariscopeLoadFonts();
const _presetSheet = 'today';
const _presets = <String, Object>{
  'vivid': PolariscopeEffects.vivid,
  'standard': PolariscopeEffects.standard,
  'quiet': PolariscopeEffects.quiet,
  'plain': PolariscopeEffects.plain,
};

Widget _app(String sheet, _Variant v, {Object? effects}) => PolariscopeApp(
  brightness: v.b,
  effects: effects as PolariscopeEffects?,
  builder: (context, child) => MediaQuery(
    data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(v.ts)),
    child: Directionality(textDirection: v.dir, child: child!),
  ),
  home: _sheets[sheet]!(),
);

/// What a check reads as a fault but Polariscope draws on purpose, each with why:
/// a problem of [check] holding [problem], on [sheet] (on any when null).
final _drawn = <({String? sheet, String check, Pattern problem})>[
  // A ruler's figures stand under its marks, below the middle of the scale
  // a finger slides, as a measuring tape's do.
  (
    sheet: 'pickers',
    check: 'DesignLabelCheck',
    problem: 'a slider "Weight": the label',
  ),
  // A ruler's marks and figures fade out towards its ends; in dark mode the check
  // reads a fading figure as the test's own font.
  (
    sheet: 'pickers',
    check: 'DesignFaceInsetCheck',
    problem: 'a slider "Weight" first',
  ),
  // A turned-off field's label and its separators, and a turned-off menu
  // item, take the annealed ink every turned-off control takes.
  (sheet: 'parts', check: 'DesignContrastCheck', problem: 'words "Client"'),
  (sheet: 'parts', check: 'DesignContrastCheck', problem: 'words "Delete"'),
  (sheet: 'forms', check: 'DesignContrastCheck', problem: 'words "Rate"'),
  (sheet: 'pickers', check: 'DesignContrastCheck', problem: 'words "Locked"'),
  (sheet: 'pickers', check: 'DesignContrastCheck', problem: 'words "Fixed"'),
  (sheet: 'pickers', check: 'DesignContrastCheck', problem: 'words ":"'),
  // A day within a range has no fill: two lines run over its whole cell from
  // the one end's disc to the other's (range_band_pixels_test.dart reads
  // them). What stands under its figure is the calendar's own plastic, whose
  // bands the check takes for a fill.
  (
    sheet: 'pickers',
    check: 'DesignLabelCheck',
    problem: RegExp(r'December (9|10|11), .*its chosen fill is'),
  ),
  // A table row's words stand on the row's middle; the box that says it is
  // chosen casts its shadow down, as all Polariscope's plastic does, and the
  // check measures the box with its shadow.
  (sheet: 'lists', check: 'DesignLabelCheck', problem: 'the label "£'),
];

/// The ways each sheet is seen: on a desk in light and dark mode (and in dark mode
/// right to left), and on a phone in light mode, at 200% text, and in dark mode right to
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
  failUnder: DesignContrastLevels(
    words: 4.5,
    largeWords: 3,
    icons: 3,
    controls: 3,
  ),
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

void _load() => setUpAll(() async {
  await _fonts();
  // The parts draw themselves anew once the material is there: loaded here,
  // so that this never falls into the middle of a check.
  expect(await PolariscopeMaterial.load(), isTrue);
});

/// Tests every sheet on a desk in [brightness], or on a phone when there is none.
void testSheets(Brightness? brightness) {
  _load();
  final variants = _variants.where(
    (v) => brightness == null ? !v.desk : v.desk && v.b == brightness,
  );
  for (final sheet in _sheetNames) {
    for (final v in variants) {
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
}

/// Tests what is seen in one way only.
void testOnce() {
  _load();
  // The words keep their contrast under each set of effects, in light and dark
  // mode, at twice the pixels, on the screen they matter most.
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
              controls: 3,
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
      PolariscopeApp(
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
            PolariscopeCard(
              child: PolariscopeTimeline(
                entries: [
                  PolariscopeTimelineEntry(
                    title: 'مراجعة أخطاء الاختبار التجريبي مع المعلّم',
                    subtitle: 'الفصول من الثالث إلى السابع',
                    time: 'الخميس، ١٧ ديسمبر، ٤:٣٠ م',
                  ),
                  PolariscopeTimelineEntry(
                    title: 'الامتحان النهائي',
                    time: 'الجمعة ٩:٠٠',
                    status: PolariscopeTimelineStatus.upcoming,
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
