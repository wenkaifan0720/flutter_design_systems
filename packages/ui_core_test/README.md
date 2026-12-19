# ui_core_test

Widget-test checks for Flutter UIs, of what is wrong in any design: a checkbox that says it is a button, a radio group
the arrow keys cannot cross, a text field a screen reader calls "text field" alone, a tap target smaller than it looks,
a click cursor missing, a label off the middle of its visible box, a word broken mid-word, text clipped, a shadow cut
flat. Each report names the control and what is wrong with it. The checks read Material, Cupertino and hand-built
widgets alike, and know ui_core's parts: the minimum sizes a `RawTapTargetScope` declares, a `RawInputDecorator`'s
field, a `RawCapCenter`'s label. Contrast is measured on request, against the levels a test sets, and any check runs
over named variants of a screen (palettes, text scale 2, right to left).

A test takes it as a dev dependency, beside `flutter_test`:

```yaml
dev_dependencies:
  ui_core_test: ^2.2.0
```

A test pumps a screen, runs a check on its tester and expects a report with no problems:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ui_core_test/ui_core_test.dart';

void main() {
  testWidgets('the settings screen reads right', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: ListView(
            children: [
              const TextField(
                decoration: InputDecoration(labelText: 'Display name'),
              ),
              SwitchListTile(
                title: const Text('Notifications'),
                value: true,
                onChanged: (_) {},
              ),
            ],
          ),
        ),
      ),
    );
    for (final check in const <DesignCheck>[
      DesignCheckableCheck(),
      DesignTextFieldNameCheck(),
      DesignTapTargetCheck(),
      DesignCursorCheck(),
    ]) {
      expect(await tester.runDesignCheck(check), hasNoDesignProblems);
    }
  });
}
```

A failed expectation lists each problem, under the check's `label` when a test gives one
(`DesignTapTargetCheck(label: 'Settings')`). `at:` checks one part of the screen:
`tester.runDesignCheck(check, at: find.byType(SettingsCard))`. The example (`example/`) runs these checks on a settings
screen, and shows what a report says of a switch whose tap target is too small.

The checks that read pixels (label, visible-box inset, contrast, shadow clip) need the app's fonts:
`setUpAll(loadFontManifest)` loads every family in the package's FontManifest.json, and text drawn in the test's own
font fails the label check once, with that reason.

## As Flutter's accessibility guidelines

`package:ui_core_test/guidelines.dart` offers the behaviour checks as guidelines, beside Flutter's
`androidTapTargetGuideline` and `labeledTapTargetGuideline`. Each reads every view's whole screen and fails with the
check's own lines:

```dart
import 'package:flutter_test/flutter_test.dart';
import 'package:ui_core_test/guidelines.dart';

import 'package:my_app/main.dart';

void main() {
  testWidgets('the settings screen meets the guidelines', (tester) async {
    await tester.pumpWidget(const MyApp());
    await expectLater(tester, meetsGuideline(checkableRoleGuideline));
    await expectLater(tester, meetsGuideline(textFieldNameGuideline));
  });
}
```

`checkableRoleGuideline`, `fieldSemanticsGuideline`, `textFieldNameGuideline`, `tapTargetReachGuideline`,
`cursorGuideline`, `labelPlacementGuideline`, `tooltipNodeGuideline`, `listSideGuideline`, `overlayGuideline`,
`overflowGuideline` and `controlNodesGuideline`. Only these eleven are guidelines; the other twelve checks (radio group,
field nodes, navigation, drag cursor, field words, dialog actions, visible-box inset, contrast, word break, clip, shadow
clip and tone) run as the sections below show. Contrast is no guideline: it measures, and fails only under the levels a
test passes; Flutter's `textContrastGuideline` holds text to WCAG's level as a guideline. Four of them could not be
guidelines, since a guideline reads a screen without changing it: the radio group check presses keys, the field nodes
check types, the drag cursor check drags and the navigation check needs a page pushed.

## The checks

What a control says and does, from the semantics tree, layout boxes and hit testing, each run from a screen's root
(a showcase page, an app screen), but the radio group check, run on one group:
- `DesignCheckableCheck`: each checkbox, radio and switch says what it is, as Flutter's do: a node that says it is
  checked or toggled does not also say it is a button, and a radio says whether it is checked.
- `DesignRadioGroupCheck`: a group of radios answers the keyboard as Flutter's `RadioGroup` does: one tab stop, on
  the chosen radio, and arrow keys that move round the radios that can be chosen and choose them. It moves the focus
  and presses keys, so it takes the tester's `sendKeyEvent` and `pump`.
- `DesignFieldSemanticsCheck`: each control inside a `RawInputDecorator` takes a tap through the semantics tree (a
  screen reader's, or a click on the web with semantics on) on a node of its own, a stepper's buttons lie under no
  node that would take their tap, and the field's label is read once.
- `DesignTextFieldNameCheck`: each text field says a name (a label, a hint or a tooltip) on its own node, so a
  screen reader does not read it as "text field" alone.
- `DesignFieldNodesCheck`: a text field keeps its nodes as its text changes: its entry is the same node after the first
  letter, and no node it had goes or changes role (on the web the entry's node is the browser's input, and a new one
  loses what was typed meanwhile). A test reads the fields, types, then checks them.
- `DesignTooltipNodeCheck`: each tooltip is on the node of the control it tips, so a screen reader reads them as one.
- `DesignControlNodesCheck`: each control keeps a node of its own: two controls that come to one node (a row's
  trailing "more" button merged into the row's node) are named, as a tap through the semantics tree reaches one of
  them. A checkbox, radio or switch merged into its row is one control with the row, as Flutter's `CheckboxListTile` is.
- `DesignNavigationCheck`: with a page pushed in the body, each destination of the navigation (a bar's, a rail's, a
  sidebar's) is still in the semantics tree and takes a tap. A rail painted before the body's navigator drops out
  under the page's barrier, though it shows.
- `DesignListSideCheck`: each open list that asks for below opens below its field while the room below holds it, or
  200 px of a longer one, as Material's menus and autocomplete do. A popover is held to its placement: its
  `preferredExtent`, and all of a surface placed with `RawPopoverFit.whole` (a month), which opens above where only
  above holds it whole.
- `DesignFieldWordsCheck`: a text field's help and error are read with the field, on its node or inside it, as
  Material's `TextField` reads them, not on a node beside it.
- `DesignOverlayCheck`: each open overlay (a popover, a menu, a picker, a sheet, a dialog) shows whole: all it paints
  stands on the screen, nothing in it is cut, and a grid in it (a month) doesn't shrink and scroll where the other
  side of its anchor holds it whole, nor scroll sideways by less than one of its controls.
- `DesignOverflowCheck`: no row or column holds more than it has room for; run it at text scale 2 too.
- `DesignDialogActionsCheck`: a dialog's actions stand in one row, or else in one column of one width with the
  confirming action on top; never some side by side and one under them.
- `DesignTapTargetCheck`: every control's tap target reaches the minimum size for the input (a phone's screen is read
  for a finger, a desk's for a pointer), and its target is where it is drawn; a text field's own keys (a clear or reveal
  key whose node lies in the field's) are part of the field's reach.
- `DesignCursorCheck`: a pointer over a live control shows the click cursor over its whole hit area, or one that
  says more (a text field's text cursor, a handle's grab, a divider's resize), and over an off control nothing of
  its own.
- `DesignDragCursorCheck`: each part a mouse drags says so and holds it for the whole drag, as `RawRangeSlider`
  and `RawReorderableList` do: a slider's track shows the click cursor and its thumb grabs, a handle, a wheel or a
  knob grabs (a divider or a colour area may show its own resize or crosshair), a drag shows grabbing (or that
  cursor) after every move and every frame until the drop, and an off slider shows the arrow. It drags each part
  with a mouse of its own, so it takes the tester's `sendEventToBinding` and `pump`.

The minimum sizes are the ones the `RawTapTargetScope` round each control declares (ui_core's `RawTapTargets.fallback`
where none does).

What is drawn wrong, from the painted pixels where only they show it (each check's documentation says what it reads):

- `DesignLabelCheck` needs no list of controls: on any screen (each showcase page, each app screen) it reads every
  control that draws a visible box around one line of text or an icon, and checks that the label sits on the middle of
  the box (text by its capitals, so descenders do not count; an icon by its drawn pixels), giving the offset as laid out
  and as drawn. A label beside a text entry of more than one line (a note field) stands on the entry's first line and is
  held to that line's capitals instead. A painted mark that starts the row of a control's text (a way back's triangle,
  drawn by a custom paint holding no text) is read by its drawn pixels, as an icon is. Its `checkDensities` runs a
  screen under each density a design system ships. Given a `drawnTolerance` (a design system that wraps its labels in
  `RawCapCenter` gives 0.5), it holds each label's capitals, as drawn, to the middle of its visible box in device
  pixels, and an icon or a painted mark beside a label to the label's capitals.
- `DesignFaceInsetCheck`: a filled or outlined visible box keeps its label's drawn pixels at least 4 px from its edges,
  the least Material's buttons, chips and segments keep at any text scale.
- `DesignContrastCheck` measures the contrast each run of text and each icon a screen draws reads against what is drawn
  under it, and each checkbox, radio and switch at rest (unchecked, not chosen, at off) against the background round it:
  its advisories list every reading, with the colours and the ratio. It holds no levels of its own, and fails only under
  those a test passes (`failUnder: DesignContrastLevels(words: 4.5, largeWords: 3, icons: 3, controls: 3)`, WCAG 2's
  AA, for an app that must meet it). A disabled control is left out, as is text over a background the read boundary holds
  translucent. Its `sweep` reads a screen in each of `DesignPalette.common`, the palettes people name most, by day and
  by night.
- `DesignPageDotsCheck` reads each dot of a row of page dots (a carousel's, a paged view's; `dots` names the
  design system's widget) against the background it is drawn on, as the colour of its drawing that stands out most, and
  fails under 3:1, WCAG 2's level for the graphics a control needs (1.4.11): a dot that isn't the current page shows no
  mark of its state, so only its own drawing tells a page is there.
- `DesignWordBreakCheck` names a word broken across two lines ("Groce" over "ries"): a box too narrow for its longest
  word.
- `DesignClipCheck` names a control a clip round it cuts (a month's Saturday cut by the room it is in), giving how much
  of it shows, and text cut by a clip or by its box (a line past its end, text past its last line with no ellipsis);
  what scrolls is read only against the clips inside its viewport, so the rest of a list is not cut, and a control
  wholly past a clip is hidden, not cut.
- `DesignShadowClipCheck`: no shadow, glow or rim is cut flat by a clip round it, and none shows square behind a round
  visible box. A scroll view's edge along its scroll, with more content past it, is scrolling, not a cut; at the end of
  its content, and across its scroll, the cut counts. Given `near:` (a control's rect), it reads only the casts that
  reach it, as a test of one control's press, hover or focus needs.

The checks that read pixels read what is painted, and only that: not an `IndexedStack`'s other children, nor what
`Offstage` or `Visibility` keeps laid out, nor what a transform scales to nothing (an empty checkbox's check), nor a
list's rows laid out past what it shows (its cache extent); the rest of the screen is read without them. Before any of
them, a test loads every font family in the package's FontManifest.json (`setUpAll(loadFontManifest)`) and lets the
screen's images decode (each check's documentation shows how); text drawn in the test's own font fails the label check
once, with that reason, and a screen repainted since its last frame stops a check with that reason.

## What each check takes

Every check takes an optional `label`, which heads its messages (`'Settings: 2 problem(s)'`). Nineteen of them are
`DesignCheck`s, which `tester.runDesignCheck` runs on the whole app or, given `at:`, one part of it; each also has a
`check` method that takes an element and the tester's `pump` or `runAsync` as functions, so it can run outside a test
too. The other four take inputs a screen doesn't hold. Each check's documentation has its optional arguments
(tolerances, minimum sizes).

| Check | Run with |
| --- | --- |
| `DesignCheckableCheck` | `await tester.runDesignCheck(check)` |
| `DesignRadioGroupCheck` | `await check(group, before: node, sendKeyEvent: tester.sendKeyEvent, pump: tester.pump)`: `group` an element inside the group, `before` the focus node of the control just before it (`Focus.of(tester.element(find.text('Previous')))`) |
| `DesignFieldSemanticsCheck` | `await tester.runDesignCheck(check)` |
| `DesignTextFieldNameCheck` | `await tester.runDesignCheck(check)` |
| `DesignFieldNodesCheck` | `final before = check.read(screen);`, then type, pump and `check(before, screen)` |
| `DesignTooltipNodeCheck` | `await tester.runDesignCheck(check)` |
| `DesignControlNodesCheck` | `await tester.runDesignCheck(check)` |
| `DesignNavigationCheck` | `check(screen, destinations: ['Home', 'Search'])`, with a page pushed in the body |
| `DesignListSideCheck` | `await tester.runDesignCheck(check)`, with the list open |
| `DesignFieldWordsCheck` | `await tester.runDesignCheck(check)`; made with `words`, the help and error text of the fields on the screen |
| `DesignOverlayCheck` | `await tester.runDesignCheck(check)`, with the overlay open |
| `DesignOverflowCheck` | `await tester.runDesignCheck(check)` |
| `DesignDialogActionsCheck` | `await tester.runDesignCheck(check)` with `at:` the dialog; made with `actions`, the action labels as a screen reader reads them, in order |
| `DesignTapTargetCheck` | `await tester.runDesignCheck(check)` |
| `DesignCursorCheck` | `await tester.runDesignCheck(check)` |
| `DesignDragCursorCheck` | `await tester.runDesignCheck(check)`; values change and lists reorder, so show the screen afresh before another check |
| `DesignLabelCheck` | `await tester.runDesignCheck(check)`, or `await checkDensities(densities: ..., screen: ..., pump: tester.pumpWidget, runAsync: tester.runAsync)` |
| `DesignFaceInsetCheck` | `await tester.runDesignCheck(check)` |
| `DesignContrastCheck` | `await tester.runDesignCheck(check)`, or `await sweep(show: ..., screen: ..., runAsync: tester.runAsync)`; made with `failUnder`, the levels the app must meet (none by default) |
| `DesignWordBreakCheck` | `await tester.runDesignCheck(check)` |
| `DesignClipCheck` | `await tester.runDesignCheck(check)` |
| `DesignShadowClipCheck` | `await tester.runDesignCheck(check)` |
| `DesignToneCheck` | `check(sets)`: the design system's `DesignToneSet`s |

Each returns a `DesignReport`: `expect(report, hasNoDesignProblems)`, or `report.verify()`, fails the test with its
problems, and `advisories` lists what it reports without failing.

## Over variants

`DesignSweep` runs any check over named variants of a screen: a design system's style presets, its palettes, its
densities, text scale 2, right to left. `show` puts the screen in each variant and pumps it; `run` checks it after each,
and returns one report whose lines are headed with the variant's name:

```dart
final report = await DesignSweep<double>(
  variants: const {'text scale 1': 1, 'text scale 2': 2},
  show: (scale) async {
    await tester.pumpWidget(
      MediaQuery(
        data: MediaQueryData(textScaler: TextScaler.linear(scale)),
        child: const MyApp(),
      ),
    );
    await tester.pumpAndSettle();
  },
).run(() => tester.runDesignCheck(const DesignOverflowCheck()));
expect(report, hasNoDesignProblems);
```

A design system runs its checks on its own defaults and its presets this way. None of them is a limit on an app: an app
that shrinks a target or a padding fails only its own tests, if it runs them.

## A design system's colours

One check reads what a test gives it, not a screen:

- `DesignToneCheck`: a design system's status tones (info, success, warning, danger and its own) stand apart in each
  palette, by day and by night: at least 24 apart in Material's HCT colour space, tone and chroma along the hue read as
  one line (Material's error red and an orange stand about 25 apart; two greens of one lightness, under 24).

Its documentation shows the test that lists the tones from the theme.

## Names

Every check is named `Design…Check`, and the report it returns is a `DesignReport`. A check is named for what it reads
in a design, not for a widget. 2.2.0 renamed `look` to `label`, `isAligned` to `isClean` and `DesignPalette.briefs` to
`DesignPalette.common`; the former names work until 3.0.0, and `dart fix --apply` makes the change.

## Versions and what counts as breaking

Version 2.2.2 takes ui_core `>=2.0.0 <4.0.0` and requires Flutter 3.47 or later (Dart 3.13), no newer
Flutter than the ui_core it takes.

ui_core_test follows semantic versioning, and for a checks package what a check counts as a fault is part of its API: a
design whose tests pass on one version passes on every later version on the same line. pub's caret reads a line as a
major from 1.0.0 on (^1.2.0 takes 1.x), and as a minor before it (^0.7.0 takes 0.7.x only), so before 1.0.0 a breaking
change takes a new minor and every other change a patch.

- **Breaking** (a new major; before 1.0.0, a new minor):
  - a check that fails a design it passed before: a new rule on by default, a stricter threshold, a kind of control it
    did not read before, an advisory that becomes a fault;
  - a check, a member or a parameter removed or renamed, or a parameter's default changed;
  - a change to the shape of `DesignReport` or to what `verify` throws on;
  - a ui_core constraint that leaves out a ui_core line it took.
- **Minor** (before 1.0.0, a patch):
  - a new check, guideline or parameter;
  - a new or stricter rule behind an opt-in that is off by default, or reported in `advisories`, which `verify` does not
    fail. The rule becomes the default only in the next major, and the CHANGELOG says so when it lands.
- **Patch**: a check that stops failing a design it failed wrongly (a false fault), clearer messages, docs.

A report's lines are written for people: their wording may change in a minor or a patch, so a test that matches a
problem's exact words may need its words updated. What `verify` passes and fails does not change within a line.

From 1.0.0 on, a ui_core minor needs no ui_core_test release: the caret takes it.

See the CHANGELOG for changes to measurements and migration instructions: its "Moving from 1.x" lists every change
2.0.0 makes, and `dart fix --apply` makes the renames of 2.0.0 and 2.2.0.
