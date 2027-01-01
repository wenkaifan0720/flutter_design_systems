---
name: ui_core_design_system
description: Build a Flutter app's own design on the ui_core package, where ui_core carries the behaviour (focus, keyboard, screen-reader semantics, overlays, tap targets, motion policy, built-in words) and the app paints every part. Use when asked to give a Flutter app a look of its own that is neither Material nor Cupertino (a brand, a designer's mock-ups, or a named style such as Swiss, neumorphic, brutalist or glass), to build the app's screens in that design, to add parts or states to it, or to review it for usability, accessibility, motion and layout. Not for restyling Material's widgets through ThemeData.
---

# An app's own design on ui_core

Written for ui_core 3.5 and ui_core_test 2.2 or later, on Flutter 3.47 or later.

This skill builds one app's design and the screens made of it: the design's
laws, its theme, the face its parts share, then each part the screens need,
in every state, at the widths the app runs at, for every reader. The design
lives in the app, in a folder of its own (`lib/design/`); the screens use its
parts and paint nothing themselves. Only the published API of ui_core and
ui_core_test is used.

ui_core splits the work in two:

- **ui_core owns behaviour.** Focus, keyboard, screen-reader semantics, tap
  targets, overlays and routes, dialog layout, radio-group keys, tooltip
  triggers, Reduce Motion, built-in words in 30 languages. It draws nothing
  you would ship.
- **The design owns paint.** Colour, type, shape, depth, motion tokens and
  its idea of every state. Each part is a ui_core `Raw*` widget (or a
  Flutter one) with a builder that paints the design's face for the states
  it is given.

Do not rebuild what ui_core carries: a hand-rolled `FocusableActionDetector`
or `GestureDetector` button misses the semantics, the focus-visible rule, the
press-inside-a-scroll rule and the tap-target floor that `RawButton` and
`RawTapTargetPadding` already hold, and the checks will find it. Where a
control does need a detector of its own, give it a `RawPressAction` for its
`ActivateIntent`, so that Space or Enter held down presses it once.

To install the skill, copy this folder into the project's `.claude/skills/`
(or `~/.claude/skills/` for every project). The app takes:

```text
flutter pub add ui_core:^3.5.0
flutter pub add flutter_localizations --sdk=flutter
flutter pub add 'dev:ui_core_test:^2.2.0' dev:leak_tracker_flutter_testing
```

The app stands on Flutter's `WidgetsApp`, with no Material or Cupertino
under it: an app depends on one design system, its own. flutter_localizations
gives each language its reading direction beside ui_core's words. Delete
`uses-material-design: true` from the pubspec: the design draws its own
glyphs.

## Flutter habits that differ

Each line is a Flutter or Material habit that is wrong on ui_core, and the
right form.

- A dialog's title is a `String`, which the design draws:
  `RawAlertDialog(title: 'Delete?', titleBuilder: (context, title) => Text(title, style: …))`,
  never `title: Text(…)`.
- An action is words and a callback, by name:
  `RawDialogAction(label: 'Delete', onPressed: …)`. `actions:` takes
  `RawDialogAction`s, not buttons; the design draws each one in
  `actionBuilder`.
- A dialog opens on a route:
  `Navigator.of(context).push(RawModalDialogRoute(builder: (context, details) => …))`,
  or the design's own `show…Dialog`, not Material's `showDialog`.
- A segmented control is
  `RawSegmentedButton(options: […], selected: {…}, onSelectionChanged: …, itemBuilder: (context, value, states) => …)`.
  ui_core has no `segments:`, `ButtonSegment` or `RawButtonSegment` (those are
  Material's `SegmentedButton`). `segmentBuilder` belongs to `RawDateField`
  and `RawTimeField`. Segments that fill a track share its width, each
  face filling its share:
  `layoutBuilder: (context, items) => Row(children: [for (final i in items) Expanded(child: i)])`,
  and `itemBuilder` returns its face in `SizedBox(width: double.infinity, child: …)`
  (else a face as wide as its words stands in the middle of its share).
- A screen is pushed with `RawPageRoute` (or listed as a `RawPage`), not
  `MaterialPageRoute` or `CupertinoPageRoute`: it plays the design's
  transition, and the swipe back on iOS.
- A calendar is
  `RawCalendarDatePicker(controller: RawCalendarController(firstDate: …, lastDate: …), dayBuilder: …)`.
  The controller holds the month and the selection, and `onChanged` reports a
  pick; there is no `initialDate` or `onDateChanged`. Each day stands in a
  tap target at least the minimum size tall (`RawTapTargets.of(context).sizeOn()`),
  its visible box centred: a day box that draws the grid's rules (borders that
  meet the next row's) is built at that height, or the rules gap between
  rows. A day's number is `day.label` (the app's digits, Arabic-Indic in
  Arabic), not `'${day.date.day}'`.
- Built-in words come from `RawWidgetsLocalizations.of(context)`, not
  `MaterialLocalizations`.
- The app is a `WidgetsApp`, not a `MaterialApp` or a `CupertinoApp`, and
  takes no material_ui: typing is `EditableText` (`TextField` asks for a
  `Material` above it), and a glyph is the design's own (`TendGlyph`), not
  one of `Icons`.
- A field's words are strings named as `InputDecoration` names them:
  `labelText`, `hintText`, `helperText`, `errorText`. In Flutter `label`,
  `hint`, `helper` and `error` are `Widget` slots. The label, help and error
  go to `RawInputDecorator`, which reads them with the field; the hint goes
  on the entry (`Semantics(hint:)`), since the drawn hint is not heard.

## Pages

| Page | Read it when |
|---|---|
| [references/contract.md](references/contract.md) | Wiring any part: each `Raw*` widget, the builder pattern, semantics, `RawStyleOf`, tap targets, motion, fields, dialogs, toasts, tabs, lists and menus, routes, words; and the ui_core API each kind of part is painted on. |
| [ui_core's recipes](https://pub.dev/documentation/ui_core/latest/topics/Recipes-topic.html) | Starting one of the thirteen controls most designs need (text field, date field, switch row, slider, progress bar, segmented choice, list row, pagination, dialog, app shell, select, disclosure, sheet that keeps a draft): its parts, and which of them paints, takes taps, sets the cursor and carries semantics. contract.md's "Recipes" sums them up. |
| [references/taste.md](references/taste.md) | Designing any state, size or motion; making parts read as one family; deciding what to leave out. |
| [references/examples.md](references/examples.md) | Seeing the pattern in three published designs on ui_core: brutal_ui, neumorphism_ui and minimal_ui. |
| [Tend](https://github.com/wenkaifan0720/flutter_design_systems/tree/main/tool/skill_evals/samples) | A small app with a design of its own, in the repository beside this skill: `lib/design/` is the design, `lib/screens/` three screens made of it, `test/` the checks. Every Dart block in these pages is taken from it. |

## Workflow

Work in this order. Each step ends with the app building and its checks
green, so a fault is found where it was made.

### 1. Write the design's laws

Before code, write four to eight lines that say what the design is made of
and how that material behaves, from the brief, the brand or the mock-ups:

- what a surface is (paper with ink rules, frosted glass, extruded plastic,
  a terminal's character grid);
- how it shows that something acts, is pressed, chosen, focused, turned off,
  or wrong, *in that material*;
- its type, its one control height, its corner, its motion (stiff and quick,
  soft and slow, or instant);
- whether it follows an established language faithfully (and which), or is
  its own.

Every later decision is derived from these laws; keep them at the top of
the design folder's library file. When a part has no precedent in the
language, design it as the language would have; when unsure, leave it
plainer. See [taste.md](references/taste.md).

### 2. Build the theme

One immutable `ThemeData`-like class for the design (`copyWith`, `lerp`,
`==`) and a widget that installs it, with `of` and `maybeOf`, through an
`InheritedTheme` so dialogs and menus carry it. It holds:

- colours by role, a light set and a dark set chosen separately (not
  inverted); for a brand or a named palette, `RawPalette` gives the numbers:
  `RawPalette.readableTone(brand, on: [page, panel])` for words that read
  on every ground they are painted on, `RawPalette.accentFill` for a filled
  control's colour and its label's ink, and `RawNeutralTones` for a tinted
  ground's tones in light and dark mode;
- a type ramp that works with the family the app loads, and that family as
  a `RawTypeface` with its cap height (`RawTypeface.fromAsset` reads it from
  the font), installed under a `RawTypefaceScope` so every `RawCapCenter`
  centres by it;
- its glyphs by role, a `RawGlyphs` (drawn, from an icon font, or from
  characters), which an app swaps role by role with `merge`;
- **one control height** every part that can share a row stands at, and a
  `RawDensity` that moves faces, never tap targets;
- motion tokens as `RawMotion`s: springs (damping ratio and stiffness), or
  a duration on a curve where the design times its motion;
- a style slot per part the screens restyle (`RawStyle`), the design's own
  slots (a relief, a grain) keyed by `RawStyleSlot`s;
- tokens of its own beyond these, as `RawThemeExtension`s, found by type.

Every value an app gives is drawn as given: the design's laws live in its
defaults, its presets (code an app copies) and its docs, never in a clamp.

The `InheritedTheme` mixes in `RawRebuildWhenSystemFontsChangeMixin`. On the
web, the font for a script the app doesn't bundle (Arabic, Japanese) arrives
after the first frame: a `Text` lays out again by itself, but a part that
measured its words with a `TextPainter` as it built keeps the old width, and
cuts or breaks them. With the mixin every part that reads the theme measures
again as the font arrives, and everything under the theme lays out and paints
again:

```dart
class _TendScope extends InheritedTheme
    with RawRebuildWhenSystemFontsChangeMixin {
```

What keeps a `TextPainter` it has laid out still clears it itself: a render
object of the design's own mixes in Flutter's
`RelayoutWhenSystemFontsChangeMixin`.

The theme widget also installs the tap-target floors and the spacing grid:

```dart
child: RawTapTargetScope(
  targets: RawTapTargets.fallback,
  child: RawSpacingScope(
    spacing: RawSpacing.fallback,
```

`RawSpacing.fallback` is a 4 px grid; a design on another unit names it
(`RawSpacing(grid: 8)`), and its gaps, insets and control heights are
multiples of it.

The app installs the design in its `WidgetsApp`'s `builder`, so every
route, dialog and toast stands under it, and every page on the design's
route:

```dart
localizationsDelegates: const [
  RawWidgetsLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
],
supportedLocales: RawWidgetsLocalizations.supportedLocales,
builder: (context, child) =>
    tendHost(context, child!, _brightness(context)),
// Every page, the first too, stands on the design's route: its push,
// the swipe back on iOS and a fade under Reduce Motion.
pageRouteBuilder: <T>(settings, builder) =>
    TendPageRoute<T>(settings: settings, builder: builder),
home: const PlantsScreen(),
```

```dart
Widget tendHost(BuildContext context, Widget child, Brightness brightness) {
  final data = TendThemeData.of(brightness);
  return TendTheme(
    data: data,
    // Toasts over every route, under the design's theme.
    child: TendToaster(
      child: ColoredBox(color: data.colors.ground, child: child),
    ),
  );
}
```

The design needs nothing above it but a `WidgetsApp`; an app that already
stands on Material or Cupertino moves its screens over, rather than keeping
two design systems.

The builder only installs the design. A sign-in gate goes in the router (a
`GoRouter` redirect, or the first route), never as
`account == null ? SignIn() : child` in the builder: that unmounts the
router, so deep links and page previews can't reach a page.

### 3. Make the face, then the button

Model what a part looks like at one moment as a value with a `lerp` (a
"face"), and draw it with one animated surface that springs from wherever it
stands to each new face. Every part then animates every state the same way,
and a press released half-way turns back without a jump:

```dart
_from = _now;
_to = widget.face;
final motion = TendTheme.of(context).motion;
_controller
  ..value = 0
  ..springTo(
    1,
    RawMotionPolicy.of(context).effects(
      dampingRatio: motion.stateDampingRatio,
      stiffness: motion.stateStiffness,
    ),
  );
```

Build the button first. It fixes the control height, the label's centring,
focus, press, disabled and the motion every later part reuses:

```dart
return RawTapTargetPadding(
  child: RawButton(
    onPressed: onPressed,
    focusNode: focusNode,
    autofocus: autofocus,
    builder: (context, states, _) {
      final styled = RawStyleOf([style, theme.buttonStyle], states);
      return AnimatedTendSurface(
        face: tendButtonFace(
// ...
          child: RawControlBox(
            minHeight:
                styled.minimumSize?.height ??
                theme.density.height(theme.controlHeight),
// ...
                  child: RawCapCenter(
                    capHeightFactor: theme.capHeightFactor,
```

- `RawTapTargetPadding` outermost: the area a tap reaches is the box a screen
  reader outlines, at least 40 by 40 for touch and 24 by 24 for a pointer.
- `RawButton` gives the states: `pressed`, `hovered`, `focused` (only while
  focus should show, as a browser's focus-visible; `focusOnClick: true` gives
  and shows it after a click too), `disabled`, `selected`,
  `error`.
- `RawStyleOf` reads the part's own `style:`, then the theme's slot, then
  the design's default, state by state; a design's own slot reads the same
  way (`styled.slot(relief)`, for a `RawStyleSlot` the design declares).
- `RawControlBox` and `RawCapCenter` put the label's capitals on the
  face's middle, so a button, a field and a select in one row line up.

### 4. Build the parts the screens need

List the parts the app's screens use, and build them in the order a screen
meets them: actions, then fields and choices, then lists and menus, then
what is raised over the screen. Build only those; a part no screen uses is
not built. For each part:

1. Find its ui_core API in [contract.md](references/contract.md) ("Parts
   and the API they are painted on"). A part with a behaviour API (tabs,
   menus, combobox, date picker, data table, carousel, toaster, sheet, and
   since ui_core 3.5 a toolbar, checkbox group, accordion, guided tour, day
   and time together, ruler or dial picker, stat, chat message, heatmap and
   gauge) is painted on that API, never rebuilt. One of the thirteen controls
   ui_core's recipes build (contract.md, "Recipes") starts from its recipe.
2. Give it the semantics Flutter's own widget has. A checkbox says
   `checked`, a switch `toggled`, a toggle button `semanticSelected` (still a
   button), a radio is a `RawRadio` in a `RadioGroup`.
3. Draw every state it has, light and dark mode, in the design's material.
4. Reuse what an earlier part decided: a face two parts share (a resting
   panel, a well, a chosen row) is named once, on the face's class or the
   theme, and both use it; a face spelled out in three parts is one the
   theme is missing.
5. Give it the API Flutter's own widget has: `value` and `onChanged`, a null
   callback to turn it off, an optional controller and focus node.

### 5. Raise things the design's way

Each raised part (dialog, sheet, menu, popover, tooltip, toast) is shown by
a function or a widget of the design that owns its route or overlay, scrim,
motion, dismissal (Escape, Android back, a tap outside where it applies) and
the return of focus to its opener. A route builds under the navigator, not
under its opener, so carry the opener's themes into it:

```dart
final themes = InheritedTheme.capture(from: context, to: navigator.context);
```

[contract.md](references/contract.md) has each: dialogs on
`RawModalDialogRoute` with their actions on a `RawActionBar`, a modal page
that is not a dialog on `RawModalRoute`, a sheet's own buttons, a picker
that opens whole, a popover placed where the design wants it, and toasts
that stand clear of the bars. A list opened from inside a popover (a select
in a filter popover) leaves the popover open: an overlay of the design's
own goes in a `RawPopoverTapRegion`, a route is pushed through
`RawPopover.stayOpenWhile` (ui_core 3.8).

### 6. Make the screens of the parts

A screen is made of the design's parts and holds no paint of its own: no
colours, borders, `GestureDetector` presses or text styles that are not the
theme's. A screen that needs something the design lacks gets a new part (or
a new slot) in the design folder, so the next screen has it too.

```dart
return TendScaffold(
  title: 'Plants',
  actions: [
    TendIconButton(
      icon: TendGlyphs.settings,
      semanticLabel: 'Settings',
      onPressed: () => Navigator.of(context).push(
        TendPageRoute<void>(builder: (context) => const SettingsScreen()),
      ),
    ),
  ],
```

- **Pages.** Push screens on `RawPageRoute` (here `TendPageRoute`, which
  names the design's transition), the first one included (step 2). A
  screen's bar shows back or close from `RawRoutePresentation.of(context)`
  ([contract.md](references/contract.md), "Pages and where a screen stands").
- **Widths.** Lay each screen out for the widths the app runs at. Content
  keeps a readable width on a wide screen, and controls keep their own
  width from 600 px ([taste.md](references/taste.md), "Alignment and size").
- **Leaving with changes.** A screen that holds unsaved changes asks before
  it goes, through Flutter's `PopScope` (back, Escape, the swipe back and the
  bar's key all reach it):

```dart
return PopScope<Object?>(
  canPop: !_changed,
  onPopInvokedWithResult: (didPop, result) {
    if (!didPop) unawaited(_leave());
  },
```

- **Figures.** Numbers and dates come from `RawWidgetsLocalizations`
  (`formatDecimal`; `formatMediumDate` for a date shown, `formatFullDate`
  for one said), and a time's hour and minute from
  its `formatHour` and `formatMinute` (the `RawTimeFormatting`
  extension). Never `n.toString().padLeft(2, '0')`, which stays ASCII in
  every language.
- **Capitals.** Words printed in capitals (a legend, an overline) are
  `upperCaseFor(words, Localizations.maybeLocaleOf(context))` (ui_core
  3.7), and a screen reader gets the words as written
  (`semanticsLabel`). Never `toUpperCase()`, which drops the dot from a
  Turkish `i` and keeps Greek accents.
- **Toasts.** Shown with the toaster the app's builder holds; a pane's
  toasts go to a `RawToaster` round the pane, centred on it. Each part
  along the bottom toasts must not cover (a page's foot with its Save, a
  status line) stands in `RawToasterKeepClear`
  ([contract.md](references/contract.md), "Toasts"):

```dart
TendToaster.of(context).show(
  RawToast(
    message: 'Watered ${plant.name}',
    actionLabel: 'Undo',
    onAction: () => garden.put(before),
  ),
);
```

### 7. Check every screen, then look at it

A widget test pumps the app as `main` runs it, at each width the app runs
at, in light and dark mode, left to right and right to left (a right-to-left
locale such as Arabic), at 1x and 2x text, opens each screen, and runs
ui_core_test's checks over what shows:

```dart
List<String> problemsOn(WidgetTester tester, {required bool touch}) {
  final screen = tester.element(find.byType(Navigator).first);
  return [
    for (final report in [
      const DesignCheckableCheck(label: 'Tend').check(screen),
      const DesignTextFieldNameCheck(label: 'Tend').check(screen),
      const DesignFieldSemanticsCheck(label: 'Tend').check(screen),
      const DesignControlNodesCheck(label: 'Tend').check(screen),
      DesignTapTargetCheck(
        label: 'Tend',
        input: touch ? RawInput.touch : RawInput.pointer,
      ).check(screen),
      if (!touch) const DesignCursorCheck(label: 'Tend').check(screen),
      const DesignOverflowCheck(label: 'Tend').check(screen),
      const DesignClipCheck(label: 'Tend').check(screen),
      const DesignWordBreakCheck(label: 'Tend').check(screen),
    ])
      ...report.problems,
  ];
}
```

```dart
tester.platformDispatcher
  ..platformBrightnessTestValue = brightness
  ..localesTestValue = [locale]
  ..textScaleFactorTestValue = textScale;
```

Then a test per flow the screens carry: a dialog opened (its actions with
`DesignDialogActionsCheck` at 320 and 390 wide and at 2x text, focus on the
safe action, Escape closing it and focus back on its opener), a field typed
into (`DesignFieldNodesCheck`), a field's help and error read with it
(`DesignFieldWordsCheck`), a list opened (`DesignListSideCheck`), a toast
standing above the bar, a radio group's keys (`DesignRadioGroupCheck`).

| Check | Catches |
|---|---|
| `DesignCheckableCheck` | A checkbox, radio, switch or toggle with the wrong role, no name, or also saying "button" |
| `DesignTextFieldNameCheck` | A text field a screen reader cannot name |
| `DesignFieldSemanticsCheck` | A field whose label, help or error is not on its node, or is read twice |
| `DesignFieldNodesCheck` | A field whose text entry moves to another node as its text goes from empty to a letter |
| `DesignFieldWordsCheck` | A field's help or error read apart from the field; give it the words the screen shows |
| `DesignControlNodesCheck` | Two controls on one semantics node (a row merged with its switch), so a screen reader's tap reaches one of them |
| `DesignNavigationCheck` | A shell's destination (a rail's, a sidebar's) that leaves the semantics tree or takes no tap while a page is pushed |
| `DesignTooltipNodeCheck` | A tooltip read apart from the control it names |
| `DesignFontFamilyCheck` | An app's own font family put behind the design system's package by a text style made with `package:`; give it the families the screen names |
| `DesignListSideCheck` | An open list above its field while below holds it; a whole picker on a side that cuts it |
| `DesignOverlayCheck` | A popover, list, menu, tooltip or dialog running off the screen |
| `DesignDialogActionsCheck` | A dialog's or sheet's actions out of their row or stack ([contract.md](references/contract.md), "Dialogs and sheets"); it reads the first control on screen with each action's words, so test a dialog over a screen whose keys don't share them |
| `DesignOverflowCheck` | A part that overflows its box or runs off its screen |
| `DesignTapTargetCheck` | A target under the floor, or a semantics box larger than where a tap reaches |
| `DesignCursorCheck` | A live part that shows the arrow, or a handle without grab |
| `DesignRadioGroupCheck` | A radio group that is more than one Tab stop, or whose arrows do not choose, wrap, skip and mirror |
| `DesignLabelCheck` | A label's ink off its face's middle |
| `DesignFaceInsetCheck` | A label's ink closer than 4 px to its face's edge |
| `DesignToneCheck` | Two of a design's tones (a signal and a ready) too close to tell apart in one of its palettes, in light or dark mode |
| `DesignContrastCheck` | A measurement, not a gate: each word's, icon's and hint's contrast on what is drawn under it, and each checkbox's, radio's and switch's at rest on the background round it, as advisories; it fails only under the levels an app that must meet them passes (`failUnder: DesignContrastLevels(...)`). `DesignContrastCheck.sweep` reads a screen in the palettes people name most and the design's own, in light and dark mode |
| `DesignPageDotsCheck` | A page dot (one not the current page's, most often) under 3:1 against the background it is drawn on; `dots` names the design system's page dots widget |
| `DesignKeyboardCheck` | With the on-screen keyboard up (`height`), a field of an open dialog, sheet, popover or palette not in view while typed in, or a control that can't be scrolled to |
| `DesignListContentCheck` | A dialog, sheet, side sheet or popover that can't hold a list given as its content: one that can't be laid out, builds every row at once, or doesn't scroll to its last row |
| `DesignPaletteFieldCheck` | The field of an open command palette that moves as the reader types `queries` in it |
| `DesignFocusInViewCheck` | A control Tab goes to that stays out of view on a page scrolled away from it (Flutter scrolls only the way the key goes: `rawFocusInView`), or a page that scrolls though the control was in sight |
| `DesignFillWidthCheck` | A part without a width (a placeholder, a bar, a divider, a field) that is 0 wide or draws nothing in a `Column` lined up at the start, or throws in a `Row` though it has a width of its own; it pumps the `part` in the `host` itself |
| `DesignWordBreakCheck`, `DesignClipCheck` | A word broken across lines; words or a face cut |
| `DesignShadowClipCheck` | A shadow cut by its parent's clip |
| `DesignBlurCheck` | A blur whose sigma is 0.5 or less, which a phone draws slowly in every frame; with `mostOnWeb: 0` every blur, for a browser: the first of a visit holds the page while its programs are compiled, that of a pill or a key is drawn again in every frame. ui_core has `RawBoxDecoration`, `RawShapeDecoration`, `paintSoftShadow` and `paintBoxShadow` in their place |

They come from `package:ui_core_test/ui_core_test.dart`; each takes a name
for its messages and a `BuildContext`, and its report (a `DesignReport`)
fails `verify()` with one line per problem. `DesignSweep` runs any check
over named variants of a screen (the design's presets, densities, text
scale 2, right to left), each line headed with its variant. The checks that measure ink and words need the
app's real fonts loaded first (in a test, text is drawn in a stand-in font
whose boxes break words a real font keeps whole). A design that bundles its
fonts loads every family its FontManifest.json lists with ui_core_test's
`setUpAll(loadFontManifest)`; Tend draws in the SDK's own Roboto, which no
manifest lists, so its test loads that from the SDK's cache:

```dart
await tester.runAsync(() async {
  await (FontLoader('Roboto')
        ..addFont(read('Roboto-Regular.ttf'))
        ..addFont(read('Roboto-Medium.ttf')))
```

Every test runs leak-tracked (`test/flutter_test_config.dart`), so a
controller or focus node the design makes and never disposes fails it:

```dart
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  if (!kIsWeb) {
    LeakTesting.enable();
    LeakTracking.warnForUnsupportedPlatforms = false;
    LeakTesting.settings = LeakTesting.settings.withIgnored(
      createdByTestHelpers: true,
    );
  }
```

Then look: shoot every screen at full size, light and dark mode, at each width,
left to right and right to left, at 1x and 2x text, with each list, menu,
dialog and sheet open, and mid-way through each transition; read every
picture before calling the screen done. Checks pass parts that look wrong.

Never change what a screen says to pass a check: a shorter label, a dropped
helper. The check then passes and the part still fails at the length real
words give it. Fix the part; if the part is right and the check is wrong,
report it to the ui_core maintainers with a test that shows it.

## Done means

- [ ] Every screen the app needs is built of the design's parts, and holds
      no paint of its own.
- [ ] Every interactive part has rest, hover, focus, pressed, disabled and,
      where it has them, selected, error and busy, light and dark mode; each
      differs from rest; each change animates on the design's motion tokens.
- [ ] Keyboard: Tab reaches every part in reading order; Enter and Space
      act; arrows move inside radio groups, tabs, menus and lists; Escape
      closes what was raised and focus returns.
- [ ] Screen readers hear each part as Flutter's own widget: role, name,
      value, state.
- [ ] Tap targets reach the floor; rows line up; labels sit on their faces'
      middles; nothing overflows at the app's widths or at 2x text.
- [ ] Parts of one kind read as one family ([taste.md](references/taste.md), "Parts of one kind").
- [ ] Right to left mirrors; built-in words come from
      `RawWidgetsLocalizations`; dates and numbers follow the locale.
- [ ] Under Reduce Motion nothing overshoots or travels far, and colour
      and opacity changes settle within 100 ms; with motion off
      (`RawMotionScope`) every part lands at once.
- [ ] No part is harder to use than Material's at the same width, text size,
      direction and state.
- [ ] On the final code, after the last edit: `dart format --set-exit-if-changed
      lib test`, `dart analyze --fatal-infos` and `flutter test` are clean, and
      every picture has been read.

## Pitfalls

- **A label nudged by padding until it looks centred.** Use `RawCapCenter`
  with the family's factor and even leading; `DesignLabelCheck` measures it.
  A `Text` given the face's height (`SizedBox(height: 32, child: Text(…))`)
  draws at its top: give the height to `RawControlBox`, not to the text.
- **Disposing a controller or focus node the caller handed in.** Own one
  only when none was given; swap it in `didUpdateWidget`.
- **A control inside a row's button.** `RawButton` merges what it holds into
  its own node: a "…" key inside a row that opens is read and pressed as the
  row. Put it beside the row's button ([contract.md](references/contract.md),
  "Semantics").
- **A page that is drawn anew as it scrolls.** A `SingleChildScrollView` paints
  all of its child again for every step, and a phone's browser has no time for
  that. Put a `RepaintBoundary` round the child, as a `ListView` does round
  each of its rows.
- **Hundreds of small things in one painter.** A browser draws each dot, hatch
  line and speck by itself, again in every frame. Repeat a pattern with
  `tileShader`, draw dots, lines and a pen's outline at once with `RawMarks`,
  shadows with `paintSoftShadow`, and continuous or cut corners with
  `paintShape` (ui_core 3.22).
- **Many kinds of gradient.** A browser builds a program for every combination of
  a gradient's colours, shape and clip, and a phone stands still for each. Take
  `RawLinearGradient` and its kin, or `RawGradient` in a painter, and put a
  `RawGradientHost` round your app (ui_core 3.22).
