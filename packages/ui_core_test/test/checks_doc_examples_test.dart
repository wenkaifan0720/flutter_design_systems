// Every doc example of the checks, compiled and run: each fenced dart block
// in their files is written out below, so an example that stops compiling
// fails analysis, and the first test fails when they have an example this
// file lacks. The checks take a tester, so their examples are functions the
// checks' own tests run in their shapes.

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/guidelines.dart';
import 'package:ui_core_test/ui_core_test.dart';
import 'package:ui_core/ui_core.dart';

import 'doc_examples.dart';

/// The screen [DesignTooltipNodeCheck]'s and [DesignOverflowCheck]'s examples
/// check.
class SettingsScreen extends StatelessWidget {
  /// A screen.
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox();
}

/// The theme [DesignContrastCheck.sweep]'s example builds.
class MyThemeData {
  /// The look's own palette.
  const MyThemeData({required this.brightness, this.accent, this.paper});

  /// A named palette.
  const MyThemeData.from({
    required Color this.accent,
    this.paper,
    required this.brightness,
  });

  /// Day or night.
  final Brightness brightness;

  /// The accent.
  final Color? accent;

  /// The paper.
  final Color? paper;
}

/// The app [DesignContrastCheck.sweep]'s example pumps.
class MyApp extends StatelessWidget {
  /// An app showing [home] in [theme].
  const MyApp({super.key, required this.theme, required this.home});

  /// Its theme.
  final MyThemeData theme;

  /// Its screen.
  final Widget home;

  @override
  Widget build(BuildContext context) => home;
}

/// The page dots [DesignPageDotsCheck]'s example reads.
class MyPageDots extends StatelessWidget {
  /// A row of page dots.
  const MyPageDots({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox();
}

/// The form [DesignListSideCheck]'s example checks.
class TaskForm extends StatelessWidget {
  /// A form.
  const TaskForm({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox();
}

/// The form [DesignFieldWordsCheck]'s example checks.
class SignUpForm extends StatelessWidget {
  /// A form.
  const SignUpForm({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox();
}

/// The list [DesignFieldNodesCheck]'s example types in.
class TaskList extends StatelessWidget {
  /// A list.
  const TaskList({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox();
}

/// [DesignTooltipNodeCheck]'s and [DesignListSideCheck]'s examples, run by
/// their own tests' shapes (tooltip_node_check_test.dart and
/// list_side_check_test.dart).
void _nodeAndSideChecks(WidgetTester tester) {
  const DesignTooltipNodeCheck(label: 'Mine')
      .check(tester.element(find.byType(SettingsScreen)))
      .verify();
  const DesignListSideCheck(label: 'Mine')
      .check(tester.element(find.byType(TaskForm)))
      .verify();
}

/// [DesignOverlayCheck]'s, [DesignOverflowCheck]'s,
/// [DesignDialogActionsCheck]'s and [DesignFieldWordsCheck]'s examples, run
/// by overlay_overflow_dialog_help_test.dart's shapes.
void _overlayOverflowChecks(WidgetTester tester) {
  const DesignOverlayCheck(label: 'Mine')
      .check(tester.element(find.byType(TaskForm)))
      .verify();
  const DesignOverflowCheck(label: 'Mine')
      .check(tester.element(find.byType(SettingsScreen)))
      .verify();
  const DesignDialogActionsCheck(
    label: 'Mine',
    actions: ['Cancel', 'Discard', 'Save changes'],
  ).check(tester.element(find.byType(TaskForm))).verify();
  const DesignFieldWordsCheck(
    label: 'Mine',
    words: ['We never share it', 'Enter a valid email'],
  ).check(tester.element(find.byType(SignUpForm))).verify();
}

/// The app [DesignNavigationCheck]'s example pumps.
class App extends StatelessWidget {
  /// An app.
  const App({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox();
}

/// The look's status tones [DesignToneCheck]'s example reads.
abstract final class MyTones {
  /// The tones of [palette] in [brightness].
  static Map<String, Color> of(String palette, Brightness brightness) => {
    'signal': const Color(0xFFEE6A26),
    'ready': const Color(0xFF2E8540),
  };
}

/// [DesignControlNodesCheck]'s and [DesignNavigationCheck]'s examples, run by
/// node_check_test.dart's shapes.
void _nodeChecks(WidgetTester tester) {
  const DesignControlNodesCheck(label: 'Mine')
      .check(tester.element(find.byType(SettingsScreen)))
      .verify();
  const DesignNavigationCheck(label: 'Mine')
      .check(tester.element(find.byType(App)), destinations: ['Home', 'Mail'])
      .verify();
}

/// [DesignToneCheck]'s example, run by tone_check_test.dart's shapes: a test
/// of a look's own.
void _toneCheck() {
  const DesignToneCheck(label: 'Mine').check([
    for (final palette in ['warm', 'mint'])
      for (final brightness in Brightness.values)
        DesignToneSet(
          palette: palette,
          brightness: brightness,
          tones: MyTones.of(palette, brightness),
        ),
  ]).verify();
}

/// [DesignPageDotsCheck]'s example: it takes a tester, so it is compiled here
/// and run by page_dots_check_test.dart's shapes.
Future<void> _pageDotsCheck(WidgetTester tester) async {
  final report = await tester.runDesignCheck(
    const DesignPageDotsCheck(label: 'Mine', dots: MyPageDots),
  );
  report.verify();
}

/// [DesignFieldNodesCheck]'s example: it types, so field_nodes_check_test.dart
/// runs it in its shape.
Future<void> _fieldNodesCheck(WidgetTester tester) async {
  const check = DesignFieldNodesCheck(label: 'Mine');
  final empty = check.read(tester.element(find.byType(TaskList)));
  await tester.enterText(find.byType(EditableText), 'p');
  await tester.pump();
  check.check(empty, tester.element(find.byType(TaskList))).verify();
}

/// [DesignDragCursorCheck]'s example: it takes a tester, so it is compiled
/// here and run by drag_cursor_check_test.dart's parts.
Future<void> _dragCursorCheck(WidgetTester tester) async {
  final report = await const DesignDragCursorCheck(label: 'Mine').check(
    tester.element(find.byType(SettingsScreen)),
    sendEventToBinding: tester.sendEventToBinding,
    pump: tester.pump,
  );
  report.verify();
}

/// [DesignLabelCheck]'s example: it takes a tester, so it is compiled
/// here and run by label_check_test.dart.
Future<void> _labelCheck(WidgetTester tester) async {
  final report = await const DesignLabelCheck(label: 'Mine').check(
    tester.element(find.byType(SettingsScreen)),
    runAsync: tester.runAsync,
  );
  report.verify();
}

/// [DesignContrastCheck]'s examples: they take a tester, so they are
/// compiled here and run by contrast_check_test.dart's shapes.
Future<void> _contrastCheck(WidgetTester tester) async {
  final report =
      await const DesignContrastCheck(
        label: 'Mine',
        // WCAG 2's AA levels, for an app that must meet them.
        failUnder: DesignContrastLevels(words: 4.5, largeWords: 3, icons: 3),
      ).check(
        tester.element(find.byType(SettingsScreen)),
        runAsync: tester.runAsync,
      );
  report.verify();
}

/// [DesignContrastCheck.sweep]'s example.
Future<void> _contrastSweep(WidgetTester tester) async {
  final report = await const DesignContrastCheck(label: 'Mine').sweep(
    show: (palette, brightness) async {
      // The look's own colour API takes the palette.
      final theme = palette == null
          ? MyThemeData(brightness: brightness)
          : MyThemeData.from(
              accent: palette.accent,
              paper: palette.neutral,
              brightness: brightness,
            );
      await tester.pumpWidget(
        MyApp(theme: theme, home: const SettingsScreen()),
      );
      await tester.pumpAndSettle();
    },
    screen: () => tester.element(find.byType(SettingsScreen)),
    runAsync: tester.runAsync,
  );
  // Every reading, headed with its palette and brightness.
  report.advisories.forEach(debugPrint);
}

/// [DesignSweep]'s example, run by sweep_test.dart's shape.
Future<void> _sweep(WidgetTester tester) async {
  final report =
      await DesignSweep<double>(
        variants: const {'text scale 1': 1, 'text scale 2': 2},
        show: (scale) async {
          await tester.pumpWidget(
            MediaQuery(
              data: MediaQueryData(textScaler: TextScaler.linear(scale)),
              child: const SettingsScreen(),
            ),
          );
          await tester.pumpAndSettle();
        },
      ).run(
        () =>
            const DesignOverflowCheck(label: 'Mine')
                .check(tester.element(find.byType(SettingsScreen))),
      );
  report.verify();
}

/// [DesignFaceInsetCheck]'s example: it takes a tester, so it is compiled
/// here and run by face_inset_check_test.dart's shape.
Future<void> _faceInsetCheck(WidgetTester tester) async {
  final report = await const DesignFaceInsetCheck(label: 'Mine').check(
    tester.element(find.byType(SettingsScreen)),
    runAsync: tester.runAsync,
  );
  report.verify();
}

/// [DesignWordBreakCheck]'s and [DesignClipCheck]'s examples, run by
/// fit_check_test.dart's shape.
void _fitChecks(WidgetTester tester) {
  const DesignWordBreakCheck(label: 'Mine')
      .check(tester.element(find.byType(SettingsScreen)))
      .verify();
  const DesignClipCheck(label: 'Mine')
      .check(tester.element(find.byType(SettingsScreen)))
      .verify();
}

/// [DesignCursorCheck]'s, [DesignTapTargetCheck]'s,
/// [DesignFieldSemanticsCheck]'s, [DesignCheckableCheck]'s and
/// [DesignShadowClipCheck]'s examples, run by their own tests' shapes
/// (cursor_check_test.dart and its neighbours).
Future<void> _screenChecks(WidgetTester tester) async {
  const DesignCursorCheck(label: 'Mine')
      .check(tester.element(find.byType(SettingsScreen)))
      .verify();
  const DesignFieldSemanticsCheck(label: 'Mine')
      .check(tester.element(find.byType(SettingsScreen)))
      .verify();
  const DesignTapTargetCheck(label: 'Mine')
      .check(tester.element(find.byType(SettingsScreen)))
      .verify();
  const DesignCheckableCheck(label: 'Mine')
      .check(tester.element(find.byType(SettingsScreen)))
      .verify();
  const DesignTapTargetCheck(
    label: 'Mine',
    input: RawInput.pointer,
  ).check(tester.element(find.byType(SettingsScreen))).verify();
  final report = await const DesignShadowClipCheck(label: 'Mine').check(
    tester.element(find.byType(SettingsScreen)),
    runAsync: tester.runAsync,
  );
  report.verify();
}

/// [DesignRadioGroupCheck]'s example: it takes the focusable before the
/// group, so radio_group_check_test.dart runs it in its shape.
Future<void> _radioGroupCheck(WidgetTester tester, FocusNode before) async {
  final report = await const DesignRadioGroupCheck(label: 'Mine').check(
    tester.element(find.byKey(const ValueKey('plan'))),
    before: before,
    sendKeyEvent: tester.sendKeyEvent,
    pump: tester.pump,
  );
  report.verify();
}

/// How [DesignRadioGroupCheck]'s docs find the node of the control before
/// a group; cursor_words_radio_test.dart runs the check on a node no Focus holds.
FocusNode _radioBefore(WidgetTester tester) {
  final before = Focus.of(tester.element(find.text('Notifications')));
  return before;
}

/// [DesignLabelCheck.checkDensities]'s example, run by
/// label_check_test.dart.
Future<void> _labelDensities(
  WidgetTester tester,
  Map<String, DesignThemeWrap> densities,
) async {
  final report = await const DesignLabelCheck(label: 'Mine').checkDensities(
    densities: densities,
    screen: (context) => const SettingsScreen(),
    pump: tester.pumpWidget,
    runAsync: tester.runAsync,
  );
  report.verify();
}

/// The image settling that [DesignLabelCheck]'s docs ask for before a
/// check, run by label_check_test.dart.
Future<void> _settleImages(WidgetTester tester) async {
  await tester.runAsync(
    () => Future.wait([
      for (final e in find.byType(Image).evaluate())
        precacheImage((e.widget as Image).image, e),
    ]),
  );
  await tester.pump();
}

// loadFontManifest's example.
void _fontManifest() {
  setUpAll(loadFontManifest);
}

/// [DesignTextFieldNameCheck]'s example.
void _textFieldNameCheck(WidgetTester tester) {
  const DesignTextFieldNameCheck(label: 'Mine')
      .check(tester.element(find.byType(SettingsScreen)))
      .verify();
}

/// [DesignCheck]'s, [DesignChecks.runDesignCheck]'s and
/// [hasNoDesignProblems]'s examples.
Future<void> _testerChecks(WidgetTester tester) async {
  {
    final report = await tester.runDesignCheck(const DesignTapTargetCheck());
    expect(report, hasNoDesignProblems);
  }
  {
    final report = await tester.runDesignCheck(
      const DesignContrastCheck(),
      at: find.byType(SettingsScreen),
    );
    report.verify();
  }
  expect(
    await tester.runDesignCheck(const DesignOverflowCheck()),
    hasNoDesignProblems,
  );
}

/// The guidelines library's example.
Future<void> _guideline(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(checkableRoleGuideline));
}

void main() {
  test('the checks the examples call are compiled here', () {
    expect(_fontManifest, isNotNull);
    expect(_labelCheck, isNotNull);
    expect(_dragCursorCheck, isNotNull);
    expect(_faceInsetCheck, isNotNull);
    expect(_contrastCheck, isNotNull);
    expect(_contrastSweep, isNotNull);
    expect(_sweep, isNotNull);
    expect(_labelDensities, isNotNull);
    expect(_settleImages, isNotNull);
    expect(_fitChecks, isNotNull);
    expect(_screenChecks, isNotNull);
    expect(_radioGroupCheck, isNotNull);
    expect(_radioBefore, isNotNull);
    expect(_nodeAndSideChecks, isNotNull);
    expect(_fieldNodesCheck, isNotNull);
    expect(_overlayOverflowChecks, isNotNull);
    expect(_nodeChecks, isNotNull);
    expect(_toneCheck, isNotNull);
    expect(_pageDotsCheck, isNotNull);
    expect(_textFieldNameCheck, isNotNull);
    expect(_guideline, isNotNull);
    expect(_testerChecks, isNotNull);
  });

  testDocExamples(
    self: 'test/checks_doc_examples_test.dart',
    examples: const {},
    wrap: (child) => child,
  );
}
