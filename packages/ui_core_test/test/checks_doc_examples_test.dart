// Every doc example of the checks, compiled and run: each fenced dart block
// in their files is written out below, so an example that stops compiling
// fails analysis, and the first test fails when they have an example this
// file lacks. The checks take a tester, so their examples are functions the
// checks' own tests run in their shapes.

import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/action_sheet.dart';
import 'package:ui_core_test/arrows_heard.dart';
import 'package:ui_core_test/avatar_group.dart';
import 'package:ui_core_test/click_focus.dart';
import 'package:ui_core_test/closing.dart';
import 'package:ui_core_test/contents.dart';
import 'package:ui_core_test/data_grid.dart';
import 'package:ui_core_test/drawn.dart';
import 'package:ui_core_test/enter_in_field.dart';
import 'package:ui_core_test/error_heard.dart';
import 'package:ui_core_test/escape.dart';
import 'package:ui_core_test/even_gaps.dart';
import 'package:ui_core_test/field_height.dart';
import 'package:ui_core_test/field_line.dart';
import 'package:ui_core_test/field_menu.dart';
import 'package:ui_core_test/figures.dart';
import 'package:ui_core_test/guidelines.dart';
import 'package:ui_core_test/held_keys.dart';
import 'package:ui_core_test/hint.dart';
import 'package:ui_core_test/key_signs.dart';
import 'package:ui_core_test/loops_rest.dart';
import 'package:ui_core_test/large_parts.dart';
import 'package:ui_core_test/list_keys.dart';
import 'package:ui_core_test/menu_roles.dart';
import 'package:ui_core_test/menu_tab.dart';
import 'package:ui_core_test/message_in_view.dart';
import 'package:ui_core_test/month_swipe.dart';
import 'package:ui_core_test/named_date_ranges.dart';
import 'package:ui_core_test/navigation_keys.dart';
import 'package:ui_core_test/no_english_left.dart';
import 'package:ui_core_test/open_closed.dart';
import 'package:ui_core_test/opens_heard.dart';
import 'package:ui_core_test/page_keyboard.dart';
import 'package:ui_core_test/page_keys.dart';
import 'package:ui_core_test/page_state.dart';
import 'package:ui_core_test/page_time.dart';
import 'package:ui_core_test/period_pickers.dart';
import 'package:ui_core_test/panel_theme.dart';
import 'package:ui_core_test/phone_money_fields.dart';
import 'package:ui_core_test/progress_bar.dart';
import 'package:ui_core_test/pull_mark.dart';
import 'package:ui_core_test/reader_tree.dart';
import 'package:ui_core_test/reading_order.dart';
import 'package:ui_core_test/round_ends.dart';
import 'package:ui_core_test/row_actions.dart';
import 'package:ui_core_test/schedule.dart';
import 'package:ui_core_test/select_beside_combobox.dart';
import 'package:ui_core_test/select_keys.dart';
import 'package:ui_core_test/shader_pixels.dart';
import 'package:ui_core_test/sheet.dart';
import 'package:ui_core_test/slider_keys.dart';
import 'package:ui_core_test/small_parts.dart';
import 'package:ui_core_test/states_read.dart';
import 'package:ui_core_test/status_bar.dart';
import 'package:ui_core_test/swipe_back.dart';
import 'package:ui_core_test/switch_drag.dart';
import 'package:ui_core_test/table_rows.dart';
import 'package:ui_core_test/tag_input.dart';
import 'package:ui_core_test/text_actions.dart';
import 'package:ui_core_test/text_leading.dart';
import 'package:ui_core_test/toast.dart';
import 'package:ui_core_test/toolbar_keys.dart';
import 'package:ui_core_test/tooltip.dart';
import 'package:ui_core_test/typed_letters.dart';
import 'package:ui_core_test/ui_core_test.dart';
import 'package:ui_core_test/values_heard.dart';
import 'package:ui_core_test/whole_numbers.dart';
import 'package:ui_core/phone.dart';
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

/// An app whose button opens a sheet with [sheet] in it.
class NotesApp extends StatelessWidget {
  /// An app.
  const NotesApp({super.key, required this.sheet});

  /// What its sheet holds.
  final Widget sheet;

  @override
  Widget build(BuildContext context) => sheet;
}

/// What stands for its text while that loads.
class NotesPlaceholder extends StatelessWidget {
  /// A placeholder.
  const NotesPlaceholder({super.key});

  @override
  Widget build(BuildContext context) => const LimitedBox(
    maxWidth: 160,
    child: SizedBox(width: double.infinity, height: 16),
  );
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

/// [DesignFontFamilyCheck]'s example, run by its own test's shapes
/// (font_family_check_test.dart).
Future<void> _fontFamilyCheck(WidgetTester tester) async {
  final report = await tester.runDesignCheck(
    const DesignFontFamilyCheck(families: ['Inter', 'packages/my_fonts/Lora']),
  );
  expect(report, hasNoDesignProblems);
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

/// [DesignKeyboardCheck]'s example: it raises a keyboard, so
/// keyboard_check_test.dart runs it in its shape.
Future<void> _keyboardCheck(WidgetTester tester) async {
  tester.view
    ..devicePixelRatio = 1
    ..physicalSize = const Size(320, 568);
  expect(
    await tester.runDesignCheck(const DesignKeyboardCheck(height: 260)),
    hasNoDesignProblems,
  );
}

/// [DesignListContentCheck]'s example: it opens an overlay, so
/// list_content_check_test.dart runs it in its shape.
Future<void> _listContentCheck(WidgetTester tester) async {
  final check = DesignListContentCheck(
    limitsHeight: true,
    open: (content) async {
      await tester.pumpWidget(NotesApp(sheet: content));
      await tester.tap(find.text('Open'));
    },
  );
  expect(await check.check(tester), hasNoDesignProblems);
}

/// [DesignPaletteFieldCheck]'s example: it types in an open palette, so
/// palette_field_check_test.dart runs it in its shape.
Future<void> _paletteFieldCheck(WidgetTester tester) async {
  expect(
    await tester.runDesignCheck(
      const DesignPaletteFieldCheck(queries: ['pro', 'zzzz']),
    ),
    hasNoDesignProblems,
  );
}

/// [DesignFocusInViewCheck]'s example: it presses Tab, so
/// focus_in_view_check_test.dart runs it in its shape.
Future<void> _focusInViewCheck(WidgetTester tester) async {
  expect(
    await tester.runDesignCheck(const DesignFocusInViewCheck()),
    hasNoDesignProblems,
  );
}

/// [DesignTabRoundCheck]'s example: it presses Tab, so
/// tab_round_check_test.dart runs it in its shape.
Future<void> _tabRoundCheck(WidgetTester tester) async {
  expect(
    await tester.runDesignCheck(const DesignTabRoundCheck()),
    hasNoDesignProblems,
  );
}

/// [DesignFocusMarkCheck]'s example: it presses Tab, so
/// focus_mark_check_test.dart runs it in its shape.
Future<void> _focusMarkCheck(WidgetTester tester) async {
  expect(
    await tester.runDesignCheck(const DesignFocusMarkCheck()),
    hasNoDesignProblems,
  );
}

/// [DesignEdgeShapeCheck]'s example: it presses Tab, so
/// edge_shape_check_test.dart runs it in its shape.
Future<void> _edgeShapeCheck(WidgetTester tester) async {
  expect(
    await tester.runDesignCheck(const DesignEdgeShapeCheck()),
    hasNoDesignProblems,
  );
}

/// [DesignFillWidthCheck]'s example: it pumps the part itself, so
/// fill_width_check_test.dart runs it in its shape.
Future<void> _fillWidthCheck(WidgetTester tester) async {
  final check = DesignFillWidthCheck(
    label: 'a placeholder',
    host: (child) => NotesApp(sheet: child),
    part: () => const NotesPlaceholder(),
    ofItsOwn: true,
  );
  expect(await check.check(tester), hasNoDesignProblems);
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
/// [DesignFieldSemanticsCheck]'s, [DesignCheckableCheck]'s,
/// [DesignBlurCheck]'s and [DesignShadowClipCheck]'s examples, run by their own tests' shapes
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
  const DesignBlurCheck(label: 'Mine')
      .check(tester.element(find.byType(SettingsScreen)))
      .verify();
  const DesignBlurCheck(
    label: 'Mine',
    mostOnWeb: 0,
  ).check(tester.element(find.byType(SettingsScreen))).verify();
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
  setUpAll(() => loadFontManifest(package: 'planner_ui'));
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

/// The app the small parts' example hands over.
class PlannerApp extends StatelessWidget {
  /// An app showing [home].
  const PlannerApp({
    super.key,
    this.typeface,
    this.brightness = Brightness.light,
    this.locale = const Locale('en'),
    this.navigatorKey,
    this.builder,
    this.home,
  });

  /// Light or dark.
  final Brightness brightness;

  /// The family its text is set in; null for its own.
  final String? typeface;

  /// Its language.
  final Locale locale;

  /// Its navigator's key.
  final GlobalKey<NavigatorState>? navigatorKey;

  /// What stands round its navigator.
  final TransitionBuilder? builder;

  /// Its screen.
  final Widget? home;

  @override
  Widget build(BuildContext context) => home!;
}

/// The mark the small parts' example hands over.
class PlannerWorkMark extends StatelessWidget {
  /// A mark for work in [state].
  const PlannerWorkMark({super.key, required this.state, required this.size});

  /// How the work stands.
  final RawWorkState state;

  /// Its width and height.
  final double size;

  @override
  Widget build(BuildContext context) => SizedBox.square(dimension: size);
}

/// The small parts library's example.
void _smallParts() {
  testSmallParts(
    SmallParts(
      app: (child, {required brightness, required locale}) =>
          PlannerApp(brightness: brightness, locale: locale, home: child),
      workMark: (state, size) => PlannerWorkMark(state: state, size: size),
    ),
  );
}

/// The slide the large parts' example hands over.
class PlannerSlideToConfirm extends StatelessWidget {
  /// A slide that says [label] and calls [onConfirm] at its end.
  const PlannerSlideToConfirm({
    super.key,
    required this.label,
    required this.onConfirm,
  });

  /// What it says.
  final String label;

  /// Runs once it is confirmed.
  final RawConfirmCallback onConfirm;

  @override
  Widget build(BuildContext context) => Text(label);
}

/// The large parts library's example.
void _largeParts() {
  testLargeParts(
    LargeParts(
      app: (child, {required brightness, required locale}) =>
          PlannerApp(brightness: brightness, locale: locale, home: child),
      slideToConfirm: (label, onConfirm) =>
          PlannerSlideToConfirm(label: label, onConfirm: onConfirm),
    ),
  );
}

/// A row of [children] over each other, the ones past [max] counted.
class PlannerAvatarGroup extends StatelessWidget {
  /// A group.
  const PlannerAvatarGroup({
    super.key,
    required this.children,
    required this.max,
    required this.size,
  });

  /// The avatars.
  final List<Widget> children;

  /// How many are shown.
  final int max;

  /// How wide each is.
  final double size;

  @override
  Widget build(BuildContext context) =>
      Row(children: children.take(max).toList());
}

/// A person's initials.
class PlannerAvatar extends StatelessWidget {
  /// An avatar.
  const PlannerAvatar({super.key, required this.name});

  /// Whose it is.
  final String name;

  @override
  Widget build(BuildContext context) => Text(name.substring(0, 1));
}

/// The avatar group library's example.
void _avatarGroup() {
  testAvatarGroup(
    app: (child) => PlannerApp(home: child),
    group: (people, size) => PlannerAvatarGroup(
      max: people.length - 2,
      size: size,
      children: [for (final person in people) PlannerAvatar(name: person.name)],
    ),
  );
}

/// A calendar that chooses a range.
class PlannerRangeCalendar extends StatelessWidget {
  /// A calendar with [value] chosen.
  const PlannerRangeCalendar({
    super.key,
    required this.firstDate,
    required this.lastDate,
    required this.currentDate,
    required this.value,
    required this.onChanged,
    required this.namedRanges,
  });

  /// The first and the last day on offer, and today.
  final DateTime firstDate, lastDate, currentDate;

  /// The range chosen.
  final RawDateRange? value;

  /// Told the range chosen.
  final ValueChanged<RawDateRange> onChanged;

  /// The ranges with a name.
  final List<RawNamedDateRange> namedRanges;

  @override
  Widget build(BuildContext context) => const SizedBox();
}

void _namedDateRanges() {
  testNamedDateRanges(
    app: (child, direction) => PlannerApp(
      home: child,
      builder: (context, app) =>
          Directionality(textDirection: direction, child: app!),
    ),
    calendar: (tested) => PlannerRangeCalendar(
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      value: tested.value,
      onChanged: tested.onChanged,
      namedRanges: tested.namedRanges,
    ),
  );
}

/// A date picker that takes a whole week, month, quarter or year.
class PlannerDatePicker extends StatelessWidget {
  /// A picker with [value] chosen.
  const PlannerDatePicker({
    super.key,
    required this.unit,
    required this.firstDate,
    required this.lastDate,
    required this.currentDate,
    required this.firstWeekday,
    required this.value,
    required this.onChanged,
  });

  /// What it takes.
  final RawCalendarUnit unit;

  /// The first and the last day on offer, and today.
  final DateTime firstDate, lastDate, currentDate;

  /// The first day of a week.
  final int firstWeekday;

  /// The first day of what is chosen.
  final DateTime? value;

  /// Told the first day of what people choose.
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) => const SizedBox();
}

/// The period pickers library's example.
void _periodPickers() {
  testPeriodPickers(
    app: (child, direction) => PlannerApp(
      home: child,
      builder: (context, app) =>
          Directionality(textDirection: direction, child: app!),
    ),
    picker: (tested) => PlannerDatePicker(
      unit: tested.unit,
      firstDate: tested.firstDate,
      lastDate: tested.lastDate,
      currentDate: tested.currentDate,
      firstWeekday: tested.firstWeekday,
      value: tested.value,
      onChanged: tested.onChanged,
    ),
    confirm: 'Done',
  );
}

/// A full part of a line.
class PlannerMeter extends StatelessWidget {
  /// A meter that is [value] full, from 0 to 1.
  const PlannerMeter({super.key, required this.value});

  /// How full it is.
  final double value;

  @override
  Widget build(BuildContext context) =>
      Text(RawWidgetsLocalizations.of(context).formatPercent(value));
}

/// A number on a mark.
class PlannerBadge extends StatelessWidget {
  /// A badge that says [count].
  const PlannerBadge({super.key, required this.count});

  /// How many there are.
  final int count;

  @override
  Widget build(BuildContext context) =>
      Text(RawWidgetsLocalizations.of(context).formatDecimal(count));
}

/// The figures library's example.
void _figures() {
  testFigures(
    app: (child, {required brightness, required locale}) =>
        PlannerApp(brightness: brightness, locale: locale, home: child),
    parts: {
      'meter': () => const PlannerMeter(value: .4),
      'badge': () => const PlannerBadge(count: 12),
    },
  );
}

/// A page with a bar over it.
class PlannerPage extends StatelessWidget {
  /// A page.
  const PlannerPage({super.key, this.topBar, required this.body});

  /// The bar.
  final Widget? topBar;

  /// What stands under it.
  final Widget body;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      ?topBar,
      Expanded(child: body),
    ],
  );
}

/// A page's bar.
class PlannerTopBar extends StatelessWidget {
  /// A bar.
  const PlannerTopBar({
    super.key,
    required this.title,
    this.actions = const [],
  });

  /// The page's name.
  final Widget title;

  /// The buttons at its end.
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(child: title),
      ...actions,
    ],
  );
}

/// The status bar library's example.
void _statusBar() {
  testStatusBar(
    app: (brightness, home) => PlannerApp(brightness: brightness, home: home),
    pages: {
      'a page with a top bar': (context) => const PlannerPage(
        topBar: PlannerTopBar(title: Text('Today')),
        body: SizedBox.expand(),
      ),
    },
  );
}

/// [testStatusBarTap]'s example.
void _statusBarTap() {
  testStatusBarTap(
    app: (brightness, home) => PlannerApp(brightness: brightness, home: home),
    pages: {
      'a page': (context) => const PlannerPage(
        topBar: PlannerTopBar(title: Text('Today')),
        body: SizedBox(height: 2000),
      ),
    },
  );
}

/// A field for a phone number.
class PlannerPhoneField extends StatelessWidget {
  /// A field with the number [value].
  const PlannerPhoneField({
    super.key,
    required this.value,
    required this.onChanged,
    this.labelText,
    this.errorText,
    this.countries,
    this.topCountries = const [],
    this.readOnly = false,
  });

  /// Whether the number can only be read.
  final bool readOnly;

  /// The number.
  final RawPhoneNumber? value;

  /// The countries to choose from.
  final List<String>? countries;

  /// Those that come first.
  final List<String> topCountries;

  /// Called with another number.
  final ValueChanged<RawPhoneNumber?>? onChanged;

  /// Its label.
  final String? labelText;

  /// What is wrong in it.
  final String? errorText;

  @override
  Widget build(BuildContext context) => const SizedBox();
}

/// A field for an amount.
class PlannerMoneyField extends StatelessWidget {
  /// A field with the amount [value].
  const PlannerMoneyField({
    super.key,
    required this.value,
    required this.onChanged,
    this.currencies = const [],
    this.min,
    this.labelText,
    this.errorText,
    this.readOnly = false,
  });

  /// The amount.
  final RawMoney? value;

  /// The least amount.
  final RawMoney? min;

  /// Whether the amount can only be read.
  final bool readOnly;

  /// Called with another amount.
  final ValueChanged<RawMoney?>? onChanged;

  /// The currencies to select from.
  final List<String> currencies;

  /// Its label.
  final String? labelText;

  /// What is wrong in it.
  final String? errorText;

  @override
  Widget build(BuildContext context) => const SizedBox();
}

/// A phone field in a form.
class PlannerPhoneFormField extends StatelessWidget {
  /// A field for the form above it.
  const PlannerPhoneFormField({
    super.key,
    this.labelText,
    this.initialCountry,
    this.countries,
    this.validator,
    this.onSaved,
  });

  /// Its label.
  final String? labelText;

  /// The country of an empty one.
  final String? initialCountry;

  /// The countries to choose from.
  final List<String>? countries;

  /// Returns the error.
  final FormFieldValidator<RawPhoneNumber>? validator;

  /// Called with the number when the form is saved.
  final FormFieldSetter<RawPhoneNumber>? onSaved;

  @override
  Widget build(BuildContext context) => const SizedBox();
}

/// A money field in a form.
class PlannerMoneyFormField extends StatelessWidget {
  /// A field for the form above it.
  const PlannerMoneyFormField({
    super.key,
    this.labelText,
    this.currencies = const [],
    this.min,
    this.onSaved,
  });

  /// Its label.
  final String? labelText;

  /// The currencies to select from.
  final List<String> currencies;

  /// The lowest amount.
  final RawMoney? min;

  /// Called with the amount when the form is saved.
  final FormFieldSetter<RawMoney>? onSaved;

  @override
  Widget build(BuildContext context) => const SizedBox();
}

/// The page state library's example.
void _pageState() {
  testPageKeepsState(
    app: (home) => PlannerApp(home: home),
    pages: {
      'a page with a top bar': (body) => PlannerPage(
        topBar: const PlannerTopBar(title: Text('New task')),
        body: body,
      ),
    },
  );
}

/// A page with the list of its headings.
class PlannerContents extends StatelessWidget {
  /// A list.
  const PlannerContents({super.key, required this.child});

  /// The page.
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// Events by days and hours.
class PlannerSchedule<T extends Object> extends StatelessWidget {
  /// A schedule.
  const PlannerSchedule({
    super.key,
    required this.events,
    required this.slotOf,
    required this.labelOf,
    this.controller,
    this.view,
    this.selected,
    this.onViewChanged,
    this.onEventPressed,
    this.onCreate,
    this.onMove,
    this.onDaysChanged,
    this.workingHours,
  });

  /// The events.
  final List<T> events;

  /// When one is.
  final RawScheduleSlot Function(T event) slotOf;

  /// What it is called.
  final String Function(T event) labelOf;

  /// Which day is shown.
  final RawScheduleController? controller;

  /// What is shown.
  final RawScheduleView? view;

  /// The selected event.
  final T? selected;

  /// Called for another view.
  final ValueChanged<RawScheduleView>? onViewChanged;

  /// Called on a press.
  final ValueChanged<T>? onEventPressed;

  /// Called for a new event.
  final ValueChanged<RawScheduleSlot>? onCreate;

  /// Called for an event that was moved.
  final void Function(T event, RawScheduleSlot slot)? onMove;

  /// Called with the days in sight.
  final FutureOr<void> Function(RawDateRange days)? onDaysChanged;

  /// When people work.
  final RawScheduleHours? Function(DateTime day, Object? resource)?
  workingHours;

  @override
  Widget build(BuildContext context) => const SizedBox();
}

/// A title of a part of a page.
class PlannerSectionTitle extends StatelessWidget {
  /// A title.
  const PlannerSectionTitle(this.title, {super.key});

  /// What it says.
  final String title;

  @override
  Widget build(BuildContext context) => Text(title);
}

/// A page over the app's tab bar.
class PlannerShell extends StatelessWidget {
  /// A shell.
  const PlannerShell({super.key, required this.body});

  /// The page.
  final Widget body;

  @override
  Widget build(BuildContext context) => body;
}

/// A text field.
class PlannerField extends StatelessWidget {
  /// A field.
  const PlannerField({
    super.key,
    this.labelText = '',
    this.controller,
    this.focusNode,
  });

  /// Its name.
  final String labelText;

  /// Its words.
  final TextEditingController? controller;

  /// Its focus.
  final FocusNode? focusNode;

  @override
  Widget build(BuildContext context) => Text(labelText);
}

/// The reading order library's example.
void _readingOrder() {
  testBarReadFirst(
    app: (home) => PlannerApp(home: home),
    page: (title, actions, body) => PlannerPage(
      topBar: PlannerTopBar(title: Text(title), actions: actions),
      body: body,
    ),
  );
}

/// The page keyboard library's example.
void _pageKeyboard() {
  testPageKeyboard(
    app: (home) => PlannerApp(home: home),
    page: (body) => PlannerPage(body: body),
    overTabBar: (body) => PlannerShell(body: PlannerPage(body: body)),
    field: const PlannerField(labelText: 'Comment'),
  );
}

/// A sheet of the design system.
Future<T?> showPlannerSheet<T>({
  required BuildContext context,
  required Widget title,
  required WidgetBuilder builder,
  double? dialogFrom = 600,
}) async => null;

/// The sheet library's example.
void _sheetPlace() {
  testSheetPlace(
    app: (home) => PlannerApp(home: home),
    open: (context, builder) => showPlannerSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openAtFoot: (context, builder) => showPlannerSheet<void>(
      context: context,
      title: const Text('New task'),
      dialogFrom: null,
      builder: builder,
    ),
    field: (controller, focusNode) =>
        PlannerField(controller: controller, focusNode: focusNode),
  );
}

/// testActionSheetPlace's example.
void _actionSheetPlace() {
  testActionSheetPlace(
    app: (home) => PlannerApp(home: home),
    open: (context, rows) => showPlannerActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) PlannerSheetAction(row, onPressed: () {}),
      ],
    ),
  );
}

/// testBesideSheet's example.
void _besideSheet() {
  testBesideSheet(
    app: (home) => PlannerApp(home: home),
    open: (context, builder) => showPlannerSheet<void>(
      context: context,
      title: const Text('New task'),
      dialogFrom: null,
      builder: builder,
    ),
  );
}

/// testSheetOverBar's example.
void _sheetOverBar() {
  testSheetOverBar(
    app: (home) => PlannerApp(home: home),
    overBar: (body) => PlannerShell(body: body),
    open: (context, builder) => showPlannerSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    openActions: (context, rows) => showPlannerActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) PlannerSheetAction(row, onPressed: () {}),
      ],
    ),
  );
}

/// testSheetKeyboard's example.
void _sheetKeyboard() {
  testSheetKeyboard(
    app: (home) => PlannerApp(home: home),
    open: (context, builder) => showPlannerSheet<void>(
      context: context,
      title: const Text('New task'),
      builder: builder,
    ),
    field: const PlannerField(labelText: 'Title'),
  );
}

/// An action of the design system's action sheet.
class PlannerSheetAction {
  /// An action.
  const PlannerSheetAction(this.label, {required this.onPressed});

  /// Its words.
  final String label;

  /// What it does.
  final VoidCallback onPressed;
}

/// An action sheet of the design system.
Future<void> showPlannerActionSheet({
  required BuildContext context,
  required Widget title,
  required List<PlannerSheetAction> actions,
}) async {}

/// The action sheet library's example.
void _actionSheet() {
  testActionSheet(
    app: (home) => PlannerApp(home: home),
    open: (context, rows) => showPlannerActionSheet(
      context: context,
      title: const Text('Move to'),
      actions: [
        for (final row in rows) PlannerSheetAction(row, onPressed: () {}),
      ],
    ),
  );
}

/// A select whose choices come up as a sheet.
class PlannerSelect extends StatelessWidget {
  /// A select.
  const PlannerSelect({
    super.key,
    required this.options,
    this.value,
    required this.onChanged,
  });

  /// Its choices.
  final List<String> options;

  /// The one chosen.
  final String? value;

  /// Told of the one chosen.
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Text(value ?? options.first);
}

/// Radio buttons.
class PlannerRadioGroup extends StatelessWidget {
  /// Radio buttons.
  const PlannerRadioGroup({
    super.key,
    required this.options,
    this.value,
    required this.onChanged,
  });

  /// Its choices.
  final List<String> options;

  /// The one chosen.
  final String? value;

  /// Told of the one chosen.
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) => Text(value ?? options.first);
}

/// A field that finds one of its options as one types.
class PlannerCombobox extends StatelessWidget {
  /// A combobox.
  const PlannerCombobox({
    super.key,
    required this.options,
    this.value,
    required this.onSelected,
  });

  /// Its choices.
  final List<String> options;

  /// The one chosen.
  final String? value;

  /// Told of the one chosen.
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) => Text(value ?? '');
}

/// A field for a number.
class PlannerNumberField extends StatelessWidget {
  /// A number field.
  const PlannerNumberField({
    super.key,
    required this.value,
    required this.min,
    required this.max,
    required this.onChanged,
  });

  /// The number.
  final double value;

  /// The smallest number.
  final double min;

  /// The largest number.
  final double max;

  /// Called with a new number.
  final ValueChanged<double> onChanged;

  @override
  Widget build(BuildContext context) => Text(value.toStringAsFixed(0));
}

/// A field that holds several of its options.
class PlannerTagInput extends StatelessWidget {
  /// A tag input.
  const PlannerTagInput({
    super.key,
    required this.options,
    required this.values,
    required this.onChanged,
  });

  /// Its choices.
  final List<String> options;

  /// The ones chosen.
  final List<String> values;

  /// Told of the ones chosen.
  final ValueChanged<List<String>> onChanged;

  @override
  Widget build(BuildContext context) => Text(values.join(', '));
}

/// The select_beside_combobox library's example.
void _selectBesideCombobox() {
  testSelectBesideCombobox(
    app: (brightness, home) => PlannerApp(brightness: brightness, home: home),
    select: (options, value) =>
        PlannerSelect(options: options, value: value, onChanged: (_) {}),
    combobox: (options, value) =>
        PlannerCombobox(options: options, value: value, onSelected: (_) {}),
    tagInput: (options) =>
        PlannerTagInput(options: options, values: const [], onChanged: (_) {}),
  );
}

/// The select_keys library's example.
void _selectKeys() {
  testSelectKeys(
    app: (home) => PlannerApp(home: home),
    select: (options, value, onChanged) =>
        PlannerSelect(options: options, value: value, onChanged: onChanged),
  );
}

/// The contents library's example.
void _contents() {
  testContents(
    app: (home) => PlannerApp(home: home),
    contents: (page) => PlannerContents(child: page),
    heading: PlannerSectionTitle.new,
    pagePadding: 16,
  );
}

/// The phone_money_fields library's example.
void _phoneMoneyFields() {
  testPhoneAndMoneyFields(
    app: (child, locale) => PlannerApp(locale: locale, home: child),
    textField: () => const PlannerTextField(labelText: 'Name'),
    phoneField: (field) => PlannerPhoneField(
      labelText: 'Phone',
      value: field.value,
      onChanged: field.onChanged,
      errorText: field.errorText,
      countries: field.countries,
      topCountries: field.topCountries,
      readOnly: field.readOnly,
    ),
    moneyField: (field) => PlannerMoneyField(
      labelText: 'Rate',
      value: field.value,
      currencies: field.currencies,
      min: field.min,
      onChanged: field.onChanged,
      errorText: field.errorText,
      readOnly: field.readOnly,
    ),
    phoneFormField: (countries, validator, onSaved) => PlannerPhoneFormField(
      labelText: 'Phone',
      initialCountry: 'GB',
      countries: countries,
      validator: validator,
      onSaved: onSaved,
    ),
    moneyFormField: (min, onSaved) => PlannerMoneyFormField(
      labelText: 'Rate',
      currencies: const ['EUR'],
      min: min,
      onSaved: onSaved,
    ),
  );
}

/// The closing library's example.
void _closing() {
  testClosing(
    app: (home) => PlannerApp(home: home),
    parts: {
      'a select': () => PlannerSelect(
        options: const ['Hall', 'Garden'],
        value: 'Hall',
        onChanged: (_) {},
      ),
    },
  );
}

/// The click_focus library's example.
void _clickFocus() {
  testClickHidesFocus(
    app: (home) => PlannerApp(home: home),
    controls: {
      'radios': () => PlannerRadioGroup(
        options: const ['Week', 'Month'],
        value: 'Week',
        onChanged: (_) {},
      ),
    },
  );
}

/// The enter_in_field library's example.
void _enterInField() {
  testEnterKeepsField(
    app: (home) => PlannerApp(home: home),
    fields: {
      'a combobox': () => PlannerCombobox(
        options: const ['Hall', 'Garden'],
        onSelected: (_) {},
      ),
    },
  );
}

/// The escape library's example.
void _escape() {
  testEscapeCloses(
    app: (home) => PlannerApp(home: home),
    parts: {
      'a select': () => PlannerSelect(
        options: const ['Hall', 'Garden'],
        value: 'Hall',
        onChanged: (_) {},
      ),
      'a time field': () => PlannerTimeField(
        value: const PlannerTime(hour: 9, minute: 30),
        onChanged: (_) {},
      ),
    },
  );
  testFieldOpensAgain(
    app: (home) => PlannerApp(home: home),
    fields: {
      'a combobox': () => PlannerCombobox(
        options: const ['Hall', 'Garden'],
        onSelected: (_) {},
      ),
    },
  );
  testEscapeClearsSearch(
    app: (home) => PlannerApp(home: home),
    field: (onChanged) => PlannerSearchField(onChanged: onChanged),
  );
}

/// The menu_roles library's example.
void _menuRoles() {
  testMenuRoles(
    app: (home) => PlannerApp(home: home),
    menus: {
      'a select': (
        () => PlannerSelect(
          options: const ['Hall', 'Garden'],
          value: 'Hall',
          onChanged: (_) {},
        ),
        const ['Hall', 'Garden'],
      ),
    },
  );
}

/// The arrows_heard library's example.
void _arrowsHeard() {
  testArrowsHeard(
    app: (home) => PlannerApp(home: home),
    lists: {
      'a select': (
        () => PlannerSelect(
          options: const ['Hall', 'Garden'],
          value: 'Hall',
          onChanged: (_) {},
        ),
        const ['Hall', 'Garden'],
      ),
    },
  );
}

/// The opens_heard library's example.
void _opensHeard() {
  testOpensHeard(
    app: (home) => PlannerApp(home: home),
    opens: {
      'a sheet': (
        () => Builder(
          builder: (context) => PlannerButton(
            onPressed: () => unawaited(
              showPlannerSheet<void>(
                context: context,
                title: const Text('New task'),
                builder: (context) => const Text('Nothing in it yet.'),
              ),
            ),
            child: const Text('Add'),
          ),
        ),
        'New task',
      ),
    },
  );
}

/// The values_heard library's example.
void _valuesHeard() {
  testValuesHeard(
    app: (home) => PlannerApp(home: home),
    widgets: {'a meter': () => const PlannerMeter(value: 0.7)},
  );
}

/// The reader_tree library's example.
void _readerTree() {
  ReaderTreeBinding.ensureInitialized();

  testWidgets('a screen reader finds the page after the menu', (tester) async {
    await tester.pumpWidget(
      PlannerApp(
        home: PlannerMenu(label: 'Sort', items: [('Name', () {})]),
      ),
    );
    await tester.tap(find.text('Sort'));
    await tester.pumpAndSettle();
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
  }, variant: TargetPlatformVariant.only(TargetPlatform.macOS));
}

/// The error_heard library's example.
void _errorHeard() {
  testErrorHeard(
    app: (home) => PlannerApp(home: home),
    fields: {
      'a text field': (error) =>
          PlannerTextField(hintText: 'City', errorText: error),
    },
    errorWidgets: {
      'a text field': (error) =>
          PlannerTextField(hintText: 'City', error: error),
    },
  );
}

/// The open_closed library's example.
void _openAndClosed() {
  testOpenAndClosed(
    app: (home) => PlannerApp(home: home),
    parts: {
      'a select': () => PlannerSelect(
        options: const ['Hall', 'Garden'],
        value: 'Hall',
        onChanged: (_) {},
      ),
    },
  );
  testFieldOpenAndClosed(
    app: (home) => PlannerApp(home: home),
    fields: {
      'a combobox': () => PlannerCombobox(
        options: const ['Hall', 'Garden'],
        onSelected: (_) {},
      ),
    },
  );
}

/// A button with a menu.
class PlannerMenu extends StatelessWidget {
  /// A menu.
  const PlannerMenu({super.key, required this.label, required this.items});

  /// The button's name.
  final String label;

  /// The items, each with what it does.
  final List<(String, VoidCallback)> items;

  @override
  Widget build(BuildContext context) => Text(label);
}

/// The typed_letters library's example.
void _typedLetters() {
  testTypedLetters(
    app: (home) => PlannerApp(home: home),
    menu: (items, onChosen) => PlannerMenu(
      label: 'Sort',
      items: [for (final item in items) (item, () => onChosen(item))],
    ),
  );
}

/// A slider.
class PlannerSlider extends StatelessWidget {
  /// A slider.
  const PlannerSlider({
    super.key,
    required this.value,
    required this.max,
    this.divisions,
    required this.onChanged,
    this.onChangeEnd,
  });

  /// The value.
  final double value;

  /// The largest value.
  final double max;

  /// How many steps it has.
  final int? divisions;

  /// Told of a new value.
  final ValueChanged<double> onChanged;

  /// Told of the value at the end of a drag.
  final ValueChanged<double>? onChangeEnd;

  @override
  Widget build(BuildContext context) => Text('$value of $max');
}

/// The held_keys library's example.
void _heldKeys() {
  testHeldKeys(
    app: (home) => PlannerApp(home: home),
    once: {
      'button': (act) =>
          PlannerButton(onPressed: act, child: const Text('Send')),
      'switch': (act) => PlannerSwitch(value: true, onChanged: (_) => act()),
    },
    again: {
      'number field': (act) =>
          PlannerNumberField(value: 2, min: 1, max: 9, onChanged: (_) => act()),
    },
  );
}

/// The slider_keys library's example.
void _sliderKeys() {
  testSliderKeys(
    app: (home) => PlannerApp(home: home),
    slider: (value, onChanged) => PlannerSlider(
      value: value,
      max: 100,
      divisions: 20,
      onChanged: onChanged,
    ),
  );
  testSliderEscape(
    app: (home) => PlannerApp(home: home),
    slider: (value, onChanged, onChangeEnd) => PlannerSlider(
      value: value,
      max: 100,
      onChanged: onChanged,
      onChangeEnd: onChangeEnd,
    ),
  );
}

/// A progress bar.
class PlannerProgressBar extends StatelessWidget {
  /// A bar.
  const PlannerProgressBar({
    super.key,
    required this.value,
    required this.label,
  });

  /// How far the work is.
  final double value;

  /// The name for a screen reader.
  final String label;

  @override
  Widget build(BuildContext context) => RawProgressSemantics(
    value: value,
    semanticLabel: label,
    child: const SizedBox(height: 4),
  );
}

/// The progress_bar library's example.
void _progressBars() {
  testProgressBars(
    app: (home) => PlannerApp(home: home),
    bars: {
      'a bar': (value, label) => PlannerProgressBar(value: value, label: label),
    },
  );
}

/// A list that a pull refreshes.
class PlannerRefreshIndicator extends StatelessWidget {
  /// An indicator over [child].
  const PlannerRefreshIndicator({
    super.key,
    required this.onRefresh,
    required this.child,
  });

  /// Loads the list again.
  final Future<void> Function() onRefresh;

  /// The list.
  final Widget child;

  @override
  Widget build(BuildContext context) => RawRefreshIndicator(
    onRefresh: onRefresh,
    indicatorBuilder: (context, details) =>
        const Center(child: FittedBox(child: SizedBox.square(dimension: 24))),
    child: child,
  );
}

/// The pull_mark library's example.
void _pullMark() {
  testPullMark(
    app: (home) => PlannerApp(home: home),
    refresh: (onRefresh, list) =>
        PlannerRefreshIndicator(onRefresh: onRefresh, child: list),
  );
}

/// A list with a selection.
class PlannerList extends StatelessWidget {
  /// A list.
  const PlannerList({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelected,
  });

  /// The rows.
  final List<String> items;

  /// The selected row.
  final String? selected;

  /// Told of a selected row.
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) =>
      Column(children: [for (final item in items) Text(item)]);
}

/// The list_keys library's example.
void _listKeys() {
  testListKeys(
    app: (home) => PlannerApp(home: home),
    list: (items, selected, onSelected) =>
        PlannerList(items: items, selected: selected, onSelected: onSelected),
  );
}

/// A list whose rows can be moved.
class PlannerReorderableList extends StatelessWidget {
  /// A list.
  const PlannerReorderableList({
    super.key,
    required this.items,
    required this.onReorder,
  });

  /// The rows.
  final List<String> items;

  /// Told of a moved row.
  final void Function(int from, int to) onReorder;

  @override
  Widget build(BuildContext context) =>
      Column(children: [for (final item in items) Text(item)]);
}

/// The row_actions library's example.
void _rowMoves() {
  testRowMoves(
    app: (home) => PlannerApp(home: home),
    list: (items, onReorder) =>
        PlannerReorderableList(items: items, onReorder: onReorder),
  );
}

/// The menu_tab library's example.
void _menuTab() {
  testTabLeavesMenu(
    app: (home) => PlannerApp(home: home),
    menus: {
      'a menu': () =>
          PlannerMenu(label: 'Sort', items: [('Name', () {}), ('Date', () {})]),
    },
  );
}

/// A column with the app's destinations.
class PlannerRail extends StatelessWidget {
  /// A rail.
  const PlannerRail({
    super.key,
    required this.labels,
    required this.selectedIndex,
    required this.onDestinationSelected,
  });

  /// The names of the destinations.
  final List<String> labels;

  /// The index of the selected one.
  final int selectedIndex;

  /// Told of the one that was pressed.
  final ValueChanged<int> onDestinationSelected;

  @override
  Widget build(BuildContext context) =>
      Column(children: [for (final label in labels) Text(label)]);
}

/// The navigation_keys library's example.
void _navigationKeys() {
  testNavigationKeys(
    'the rail',
    app: (labels, selected, onSelected) => PlannerApp(
      home: PlannerRail(
        labels: labels,
        selectedIndex: selected,
        onDestinationSelected: onSelected,
      ),
    ),
  );
}

/// The page_keys library's example.
void _pageKeys() {
  testPageKeys(
    app: (home) => PlannerApp(home: home),
    page: (content) => PlannerPage(body: content),
  );
}

/// The switch_drag library's example.
void _switchDrag() {
  testSwitchDrag(
    app: (home) => PlannerApp(home: home),
    control: (value, onChanged) =>
        PlannerSwitch(value: value, onChanged: onChanged),
  );
  testSwitchRowDrag(
    app: (home) => PlannerApp(home: home),
    row: (value, onChanged) =>
        PlannerSwitchRow(value: value, onChanged: onChanged),
  );
}

/// A row that is a switch.
class PlannerSwitchRow extends StatelessWidget {
  /// A row that is on or off.
  const PlannerSwitchRow({
    super.key,
    required this.value,
    required this.onChanged,
  });

  /// Whether it is on.
  final bool value;

  /// Told of its new value.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => const SizedBox(height: 20);
}

/// The text_leading library's examples.
void _leading() {
  testLeading(
    app: (home) => PlannerApp(home: home),
    field: (hint, lines) =>
        PlannerTextField(hintText: hint, minLines: lines, maxLines: lines),
  );
}

void _textLeading(Map<String, Widget> pages) {
  testWidgets('all texts share their leading', (tester) async {
    final leadings = TextLeadings();
    for (final MapEntry(key: name, value: page) in pages.entries) {
      await tester.pumpWidget(PlannerApp(home: page));
      leadings.add(tester, name);
    }
    expect(leadings.mixed, isEmpty);
  });
}

/// The month_swipe library's example.
void _monthSwipe() {
  testMonthSwipe(
    app: (home) => PlannerApp(home: home),
    calendar: () =>
        PlannerCalendar(value: DateTime(2026, 5, 6), onChanged: (_) {}),
  );
}

/// The field_menu library's example.
void _fieldMenu() {
  testFieldMenu(
    app: (home) => PlannerApp(home: home),
    field: (controller) => PlannerTextField(controller: controller),
  );
}

/// The table_rows library's example.
void _tableRows() {
  testTableRows(
    app: (home) => PlannerApp(home: home),
    table: (rows) => PlannerTable(rows: rows),
  );
}

/// A table.
class PlannerTable extends StatelessWidget {
  /// A table.
  const PlannerTable({super.key, required this.rows});

  /// Its rows.
  final List<String> rows;

  @override
  Widget build(BuildContext context) => const SizedBox();
}

/// The data_grid library's example.
void _dataGrid() {
  testDataGrid(
    app: (home) => PlannerApp(home: home),
    grid: (controller, layout, onLayoutChanged, onRowsChanged) =>
        PlannerDataGrid(
          controller: controller,
          semanticLabel: 'Work',
          layout: layout,
          onLayoutChanged: onLayoutChanged,
          onRowsChanged: onRowsChanged,
        ),
    waiting: find.byType(PlannerSkeleton),
  );
}

/// A table with cells that people change.
class PlannerDataGrid extends StatelessWidget {
  /// A grid.
  const PlannerDataGrid({
    super.key,
    required this.controller,
    required this.semanticLabel,
    required this.layout,
    required this.onLayoutChanged,
    required this.onRowsChanged,
  });

  /// Its rows and columns.
  final RawDataGridController<DataGridTestRow> controller;

  /// Its name for a screen reader.
  final String semanticLabel;

  /// The widths and the order of its columns.
  final RawTableLayout layout;

  /// Called when people change that.
  final ValueChanged<RawTableLayout> onLayoutChanged;

  /// Called with the rows that people changed.
  final ValueChanged<List<RawDataGridChange<DataGridTestRow>>>? onRowsChanged;

  @override
  Widget build(BuildContext context) => const SizedBox();
}

/// A calendar.
class PlannerCalendar extends StatelessWidget {
  /// A calendar.
  const PlannerCalendar({
    super.key,
    required this.value,
    required this.onChanged,
  });

  /// The selected day.
  final DateTime value;

  /// Called with the day the user selects.
  final ValueChanged<DateTime> onChanged;

  @override
  Widget build(BuildContext context) => const SizedBox();
}

/// The toolbar_keys library's example.
void _toolbarKeys() {
  testToolbarKeys(
    app: (home) => PlannerApp(home: home),
    toolbar: (children) => PlannerToolbar(children: children),
    button: (label, onPressed) =>
        PlannerButton(onPressed: onPressed, child: Text(label)),
    controls: const {'a search field': PlannerSearchField()},
  );
}

/// What shows that something loads.
class PlannerSpinner extends StatelessWidget {
  /// A spinner.
  const PlannerSpinner({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox.square(dimension: 20);
}

/// A grey shape in the place of something that still loads.
class PlannerSkeleton extends StatelessWidget {
  /// A line.
  const PlannerSkeleton({super.key});

  @override
  Widget build(BuildContext context) => const SizedBox(height: 16);
}

/// The loops_rest library's example.
void _loopsRest() {
  testLoopsRest(
    app: (home) => PlannerApp(home: home),
    parts: {
      'spinner': () => const PlannerSpinner(),
      'skeleton': () => const PlannerSkeleton(),
    },
  );
}

/// The schedule library's example.
void _schedule() {
  testSchedule(
    app: (home) => PlannerApp(home: home),
    schedule: (it) => PlannerSchedule(
      events: it.events,
      slotOf: it.slotOf,
      labelOf: it.labelOf,
      controller: it.controller,
      view: it.view,
      selected: it.selected,
      onViewChanged: it.onViewChanged,
      onEventPressed: it.onEventPressed,
      onCreate: it.onCreate,
      onMove: it.onMove,
      onDaysChanged: it.onDaysChanged,
      workingHours: it.workingHours,
    ),
  );
}

/// The tag_input library's example.
void _tagInput() {
  testTagInput(
    app: (home) => PlannerApp(home: home),
    field: (tags, onChanged) => PlannerTagInput(
      options: const ['Work', 'Home', 'Travel'],
      values: tags,
      onChanged: onChanged,
    ),
  );
}

/// A row of controls.
class PlannerToolbar extends StatelessWidget {
  /// A toolbar.
  const PlannerToolbar({super.key, required this.children});

  /// Its controls.
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Row(children: children);
}

/// A button.
class PlannerButton extends StatelessWidget {
  /// A button.
  const PlannerButton({
    super.key,
    required this.onPressed,
    required this.child,
  });

  /// Called on a press.
  final VoidCallback onPressed;

  /// Its label.
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// A field for a search.
class PlannerSearchField extends StatelessWidget {
  /// A search field.
  const PlannerSearchField({super.key, this.onChanged});

  /// Called with the text.
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) => const SizedBox();
}

/// A step of a [PlannerBreadcrumb].
class PlannerCrumb {
  /// A step.
  const PlannerCrumb({required this.label, required this.onPressed});

  /// Its name.
  final String label;

  /// Called on a press.
  final VoidCallback onPressed;
}

/// The way to a page.
class PlannerBreadcrumb extends StatelessWidget {
  /// A breadcrumb.
  const PlannerBreadcrumb({super.key, required this.crumbs});

  /// Its steps.
  final List<PlannerCrumb> crumbs;

  @override
  Widget build(BuildContext context) =>
      Row(children: [for (final crumb in crumbs) Text(crumb.label)]);
}

/// A time of a [PlannerTimeField].
class PlannerTime {
  /// A time.
  const PlannerTime({required this.hour, required this.minute});

  /// Its hour and its minute.
  final int hour, minute;
}

/// A field for a time.
class PlannerTimeField extends StatelessWidget {
  /// A field.
  const PlannerTimeField({
    super.key,
    required this.value,
    required this.onChanged,
  });

  /// The time in it.
  final PlannerTime value;

  /// Told of a new one.
  final ValueChanged<PlannerTime> onChanged;

  @override
  Widget build(BuildContext context) => Text('${value.hour}:${value.minute}');
}

/// The even_gaps library's example.
void _evenGaps() {
  testCrumbGaps(
    loadFonts: () => loadFontManifest(package: 'planner_ui'),
    app: (child) => PlannerApp(home: child),
    breadcrumb: (words) => PlannerBreadcrumb(
      crumbs: [
        for (final word in words) PlannerCrumb(label: word, onPressed: () {}),
      ],
    ),
  );
  testTypedGaps(
    loadFonts: () => loadFontManifest(package: 'planner_ui'),
    app: (child) => PlannerApp(home: child),
    textField: (words) => PlannerTextField(controller: words),
    times: {
      'time field': (hour, minute) => PlannerTimeField(
        value: PlannerTime(hour: hour, minute: minute),
        onChanged: (_) {},
      ),
    },
  );
}

/// The whole_numbers library's example.
void _wholeNumbers() {
  testWholeNumbers(
    loadFonts: () => loadFontManifest(package: 'planner_ui'),
    app: (child) => PlannerApp(home: child),
    fields: {
      'number field': (value, max) =>
          PlannerNumberField(value: value, min: 0, max: max, onChanged: (_) {}),
    },
  );
}

/// The field_height library's example.
void _fieldHeight() {
  testFieldHeight(
    loadFonts: () => loadFontManifest(package: 'planner_ui'),
    app: (child) => PlannerApp(home: child),
    fields: {
      'text field': () => const PlannerTextField(),
      'text field with a button': () => PlannerTextField(
        trailing: PlannerIconButton(semanticLabel: 'Send', onPressed: () {}),
      ),
      'tag input with a tag': () => PlannerTagInput(
        options: const ['Hall'],
        values: const ['Hall'],
        onChanged: (_) {},
      ),
    },
  );
}

/// The shader_pixels library's example.
void _shaderPixels() {
  testWidgets('a page of cards goes through the program twice at most', (
    tester,
  ) async {
    await tester.pumpWidget(const PlannerApp(home: PlannerCards()));
    expect(shaderScreens(tester), lessThan(2));
  });
}

/// The field_line library's example.
void _fieldLine() {
  testFieldLine(
    loadFonts: () => loadFontManifest(package: 'planner_ui'),
    app: (child) => PlannerApp(home: child),
    fields: {
      'text field': (words, mark) =>
          PlannerTextField(controller: words, trailing: mark),
      'select': (words, mark) => PlannerSelect(
        options: [words.text],
        value: words.text,
        onChanged: (_) {},
      ),
    },
    messageFields: {
      'message field': (words, mark) => PlannerTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: mark,
      ),
    },
  );
}

/// The message_in_view library's example.
void _messageInView() {
  testMessageInView(
    app: (child) => PlannerApp(home: child),
    messageFields: {
      'message field': (words) => PlannerTextField(
        controller: words,
        minLines: 1,
        maxLines: 6,
        trailing: const Text('Send'),
      ),
    },
  );
}

/// [readDrawnHole]'s example.
Future<void> _drawnHole(WidgetTester tester) async {
  final part = Offset.zero & const Size(120, 44);
  final edge = await readDrawnHole(
    tester,
    (canvas) => paintSoftShadow(
      canvas,
      RRect.fromRectAndRadius(part, const Radius.circular(12)),
      color: const Color(0x66000000),
      sigma: 4,
      outside: true,
    ),
    area: part.inflate(20),
  );
  expect(edge!.getBounds().width, closeTo(120, .5));
  expect(edge.contains(const Offset(1, 1)), isFalse, reason: 'it is round');
}

/// The states_read library's example.
void _statesRead() {
  testStatesRead(
    loadFonts: () => loadFontManifest(package: 'planner_ui'),
    apps: {
      'light': (child) => PlannerApp(home: child),
      'dark': (child) => PlannerApp(brightness: Brightness.dark, home: child),
    },
    parts: {
      'select': () => PlannerSelect(
        options: const ['Draft', 'Review', 'Final'],
        value: 'Review',
        onChanged: (_) {},
      ),
    },
  );
}

/// testMenuSheet's example.
void _menuSheet() {
  testMenuSheet(
    app: (home) => PlannerApp(home: home),
    control: (rows) => PlannerSelect(options: rows, onChanged: (_) {}),
  );
}

/// A theme of its own round a part of the page.
class PlannerTheme extends StatelessWidget {
  /// Light or dark round [child].
  const PlannerTheme({
    super.key,
    required this.brightness,
    required this.child,
  });

  /// Light or dark.
  final Brightness brightness;

  /// The part of the page.
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// A card.
class PlannerCard extends StatelessWidget {
  /// A card with [child] on it.
  const PlannerCard({super.key, required this.child});

  /// What is on it.
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// The panel theme library's example.
void _panelTheme() {
  testPanelTheme(
    app: (brightness, home) => PlannerApp(brightness: brightness, home: home),
    theme: (brightness, child) =>
        PlannerTheme(brightness: brightness, child: child),
    card: (child) => PlannerCard(child: child),
    panels: {
      'a sheet': (context, words) => showPlannerSheet<void>(
        context: context,
        title: const Text('New task'),
        builder: (context) => Text(words),
      ),
    },
    controls: {
      'a select': (words) =>
          PlannerSelect(options: ['Rename', words], onChanged: (_) {}),
    },
  );
}

/// A page route of the design system.
class PlannerPageRoute<T> extends PageRouteBuilder<T> {
  /// A page of [builder].
  PlannerPageRoute({required WidgetBuilder builder})
    : super(pageBuilder: (context, _, _) => builder(context));
}

/// The page time library's example.
void _pageTime() {
  testPageTime(
    app: PlannerApp.new,
    route: (builder) => PlannerPageRoute<void>(builder: builder),
  );
}

/// The design system's corners for [child].
class PlannerCorners extends StatelessWidget {
  /// [corners] round [child].
  const PlannerCorners({super.key, required this.corners, required this.child});

  /// The corner scale.
  final RawCornerScale corners;

  /// What has these corners.
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// A chip.
class PlannerChip extends StatelessWidget {
  /// A chip that says [label].
  const PlannerChip({super.key, required this.label, required this.onPressed});

  /// Its words.
  final String label;

  /// Called on a press.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Text(label);
}

/// A switch.
class PlannerSwitch extends StatelessWidget {
  /// A switch that is on or off.
  const PlannerSwitch({
    super.key,
    required this.value,
    required this.onChanged,
  });

  /// Whether it is on.
  final bool value;

  /// Told of its new value.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) => const SizedBox.square(dimension: 20);
}

/// The round ends library's example.
void _roundEnds() {
  testRoundEnds(
    app: (most, home) => PlannerCorners(
      corners: RawCornerScale(fullMaxRadius: most),
      child: PlannerApp(home: home),
    ),
    ends: {'a chip': () => PlannerChip(label: 'Draft', onPressed: () {})},
    always: {'a switch': () => PlannerSwitch(value: true, onChanged: (_) {})},
  );
}

/// The swipe back library's example.
void _swipeBack() {
  testSwipeBack(
    app: PlannerApp.new,
    route: (builder) => PlannerPageRoute<void>(builder: builder),
  );
}

/// A key.
class PlannerKbd extends StatelessWidget {
  /// The key [name].
  const PlannerKbd(this.name, {super.key});

  /// What stands on the key.
  final String name;

  @override
  Widget build(BuildContext context) => Text(name);
}

/// A toast of the design system.
void showPlannerToast(
  BuildContext context,
  String message, {
  String? actionLabel,
  VoidCallback? onAction,
}) => RawToaster.of(context).show(
  RawToast(message: message, actionLabel: actionLabel, onAction: onAction),
);

/// A tooltip of the design system.
class PlannerTooltip extends StatelessWidget {
  /// Words over [child].
  const PlannerTooltip({
    super.key,
    this.message,
    this.richMessage,
    required this.child,
  });

  /// The words.
  final String? message;

  /// What is shown in their place.
  final Widget? richMessage;

  /// What it is about.
  final Widget child;

  @override
  Widget build(BuildContext context) => child;
}

/// An icon button of the design system.
class PlannerIconButton extends StatelessWidget {
  /// A button.
  const PlannerIconButton({
    super.key,
    required this.semanticLabel,
    required this.onPressed,
  });

  /// Its name.
  final String semanticLabel;

  /// Called on a press.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => const SizedBox();
}

/// The toast library's example.
void _toast() {
  testToast(
    app: (home) => PlannerApp(home: home),
    show: (context, message, action) => showPlannerToast(
      context,
      message,
      actionLabel: action,
      onAction: () {},
    ),
    showWithoutAction: showPlannerToast,
  );
}

/// A text field of the design system.
class PlannerTextField extends StatelessWidget {
  /// A field with [hintText] while it is empty.
  const PlannerTextField({
    super.key,
    this.controller,
    this.labelText,
    this.hintText,
    this.errorText,
    this.error,
    this.minLines,
    this.maxLines = 1,
    this.trailing,
  });

  /// What is typed in it.
  final TextEditingController? controller;

  /// Its label.
  final String? labelText;

  /// What an empty field shows.
  final String? hintText;

  /// What is wrong in it.
  final String? errorText;

  /// A widget in place of [errorText].
  final Widget? error;

  /// What stands at its end.
  final Widget? trailing;

  /// The least and the most lines it shows.
  final int? minLines, maxLines;

  @override
  Widget build(BuildContext context) => RawTextField(
    controller: controller,
    hintText: hintText,
    minLines: minLines,
    maxLines: maxLines,
    builder: (context, field) =>
        RawTextFieldHint(field: field, hint: Text(field.hintText!)),
  );
}

/// The no English library's example.
void _noEnglish() {
  testNoEnglishLeft(
    library: 'lib',
    app: (locale, child) => PlannerApp(locale: locale, home: child),
    parts: {
      'text field': () => const PlannerTextField(),
      'select': () =>
          PlannerSelect(options: const ['Rom', 'Oslo'], onChanged: (_) {}),
    },
  );
}

/// A design system's own texts.
const plannerTexts = {
  'de': {'week': 'Woche {week}'},
};

/// [testTextsTranslated]'s example.
void _translated() {
  testTextsTranslated(
    source: 'lib/src/localizations.dart',
    english: {'PlannerLocalizationsEn'},
    translated: {'_PlannerLocalizationsTranslated'},
    texts: plannerTexts,
  );
}

/// [testOneTextChanged]'s example.
void _oneText() {
  testOneTextChanged<PlannerLocalizations>(
    source: 'lib/src/localizations.dart',
    english: {'PlannerLocalizationsEn'},
    translated: {'_PlannerLocalizationsTranslated'},
    app: AppTexts.new,
    of: PlannerLocalizations.of,
    texts: {'send': (t) => t.send, 'dismiss': (t) => t.dismiss},
  );
}

/// The design system's texts, and an app's.
class PlannerLocalizations {
  PlannerLocalizations.forLocale(Locale locale)
    : _shared = RawWidgetsLocalizations.forLocale(locale);

  static PlannerLocalizations of(BuildContext context) =>
      Localizations.of<PlannerLocalizations>(context, PlannerLocalizations) ??
      PlannerLocalizations.forLocale(Localizations.localeOf(context));

  final RawWidgetsLocalizations _shared;

  String get send => _shared.sendButtonLabel;
  String get dismiss => _shared.modalBarrierDismissLabel;
}

class AppTexts extends PlannerLocalizations {
  AppTexts(super.locale) : super.forLocale();

  @override
  String get send => 'Post';
}

/// The hint library's example.
void _hint() {
  testHint(
    app: (home) => PlannerApp(home: home),
    field: (hint, minLines, maxLines) => PlannerTextField(
      hintText: hint,
      minLines: minLines,
      maxLines: maxLines,
    ),
  );
}

/// The tooltip library's example.
void _tooltip() {
  testTooltip(
    app: (home) => PlannerApp(home: home),
    tooltip: (message, child) => PlannerTooltip(message: message, child: child),
    richTooltip: (words, child) =>
        PlannerTooltip(richMessage: Text(words), child: child),
    iconButton: (name) => PlannerTooltip(
      message: name,
      child: PlannerIconButton(semanticLabel: name, onPressed: () {}),
    ),
  );
}

/// The key_signs library's example.
void _keySigns() {
  testKeySigns(
    app: (home) => PlannerApp(home: home),
    ownTypeface: (home) => PlannerApp(typeface: 'Mine', home: home),
    parts: () => [const PlannerKbd('⌘')],
  );
}

/// [answerTextActions]'s example, a package's flutter_test_config.dart.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  answerTextActions();
  await testMain();
}

/// The guidelines library's example.
Future<void> _guideline(WidgetTester tester) async {
  await expectLater(tester, meetsGuideline(checkableRoleGuideline));
}

/// [DesignTapTargetGuideline]'s example.
Future<void> _tapTargetGuideline(WidgetTester tester) async {
  await expectLater(
    tester,
    meetsGuideline(const DesignTapTargetGuideline(size: Size.square(40))),
  );
}

void main() {
  test('the checks the examples call are compiled here', () {
    expect(_tapTargetGuideline, isNotNull);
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
    expect(_fontFamilyCheck, isNotNull);
    expect(_nodeAndSideChecks, isNotNull);
    expect(_fieldNodesCheck, isNotNull);
    expect(_overlayOverflowChecks, isNotNull);
    expect(_nodeChecks, isNotNull);
    expect(_toneCheck, isNotNull);
    expect(_pageDotsCheck, isNotNull);
    expect(_keyboardCheck, isNotNull);
    expect(_listContentCheck, isNotNull);
    expect(_paletteFieldCheck, isNotNull);
    expect(_focusInViewCheck, isNotNull);
    expect(_tabRoundCheck, isNotNull);
    expect(_focusMarkCheck, isNotNull);
    expect(_edgeShapeCheck, isNotNull);
    expect(_fillWidthCheck, isNotNull);
    expect(_textFieldNameCheck, isNotNull);
    expect(_guideline, isNotNull);
    expect(_smallParts, isNotNull);
    expect(_largeParts, isNotNull);
    expect(_avatarGroup, isNotNull);
    expect(_namedDateRanges, isNotNull);
    expect(_periodPickers, isNotNull);
    expect(_pageState, isNotNull);
    expect(_statusBar, isNotNull);
    expect(_statusBarTap, isNotNull);
    expect(_figures, isNotNull);
    expect(_readingOrder, isNotNull);
    expect(_pageKeyboard, isNotNull);
    expect(_sheetPlace, isNotNull);
    expect(_actionSheetPlace, isNotNull);
    expect(_besideSheet, isNotNull);
    expect(_sheetOverBar, isNotNull);
    expect(_sheetKeyboard, isNotNull);
    expect(_pageTime, isNotNull);
    expect(_roundEnds, isNotNull);
    expect(_swipeBack, isNotNull);
    expect(_actionSheet, isNotNull);
    expect(_menuSheet, isNotNull);
    expect(_selectBesideCombobox, isNotNull);
    expect(_selectKeys, isNotNull);
    expect(_closing, isNotNull);
    expect(_contents, isNotNull);
    expect(_phoneMoneyFields, isNotNull);
    expect(_clickFocus, isNotNull);
    expect(_enterInField, isNotNull);
    expect(_escape, isNotNull);
    expect(_openAndClosed, isNotNull);
    expect(_menuRoles, isNotNull);
    expect(_arrowsHeard, isNotNull);
    expect(_opensHeard, isNotNull);
    expect(_errorHeard, isNotNull);
    expect(_valuesHeard, isNotNull);
    expect(_readerTree, isNotNull);
    expect(_typedLetters, isNotNull);
    expect(_listKeys, isNotNull);
    expect(_heldKeys, isNotNull);
    expect(_sliderKeys, isNotNull);
    expect(_progressBars, isNotNull);
    expect(_pullMark, isNotNull);
    expect(_rowMoves, isNotNull);
    expect(_menuTab, isNotNull);
    expect(_navigationKeys, isNotNull);
    expect(_pageKeys, isNotNull);
    expect(_monthSwipe, isNotNull);
    expect(_leading, isNotNull);
    expect(_textLeading, isNotNull);
    expect(_fieldMenu, isNotNull);
    expect(_tableRows, isNotNull);
    expect(_dataGrid, isNotNull);
    expect(_switchDrag, isNotNull);
    expect(_toolbarKeys, isNotNull);
    expect(_schedule, isNotNull);
    expect(_tagInput, isNotNull);
    expect(_loopsRest, isNotNull);
    expect(_evenGaps, isNotNull);
    expect(_wholeNumbers, isNotNull);
    expect(_fieldHeight, isNotNull);
    expect(_fieldLine, isNotNull);
    expect(_shaderPixels, isNotNull);
    expect(_messageInView, isNotNull);
    expect(_statesRead, isNotNull);
    expect(_panelTheme, isNotNull);
    expect(_toast, isNotNull);
    expect(_noEnglish, isNotNull);
    expect(_translated, isNotNull);
    expect(_oneText, isNotNull);
    expect(_hint, isNotNull);
    expect(_tooltip, isNotNull);
    expect(_keySigns, isNotNull);
    expect(testExecutable, isNotNull);
    expect(_testerChecks, isNotNull);
  });

  testWidgets("readDrawnHole's example", _drawnHole);

  testDocExamples(
    self: 'test/checks_doc_examples_test.dart',
    examples: const {},
    wrap: (child) => child,
  );
}

class PlannerCards extends StatelessWidget {
  const PlannerCards({super.key});
  @override
  Widget build(BuildContext context) => const SizedBox();
}
