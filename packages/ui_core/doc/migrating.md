# Migrating

Each release that changes what you write says so here, newest first. Within a major version nothing breaks: an old
name keeps working, deprecated, until the next major removes it, and `dart fix --apply` moves your code where it can
(`lib/fix_data.yaml`; `test_fixes/` holds each fix, before and after). A design system that re-exports ui_core lists
its own libraries in its own fix data, as `dart fix` follows no re-export. The [release policy](release_policy.md)
says what each kind of release may change.

## Moving from 3.4 to 3.5

Raise the constraint to `ui_core: ^3.5.0`. Nothing is renamed or deprecated. A cap-centred label (`RawCapCenter`,
`RawLabel`) now reports its baseline where it is drawn, so a `Row` aligned by baseline puts it on its neighbours' line
without a hand-made offset: take such an offset out. The disclosures under a `RawAccordion` now answer the arrow keys,
Home and End; a design system that moved the focus between them itself gives `shortcuts: const {}` or drops its own.

## Moving from 3.3 to 3.4

Raise the constraint to `ui_core: ^3.4.0`. Nothing is renamed or deprecated. A form field's error now reaches the
controls inside it: ui_core's text, date, time, number and value controls take it themselves, and a design system's
control on a `RawButton` shows it with `isError: RawInputDecorator.isErrorOf(context)`. A group whose fields say for
themselves which is wrong (a date's day, month and year boxes) keeps its error to itself with
`errorMarksInside: false`.

## Moving from 3.2 to 3.3

Raise the constraint to `ui_core: ^3.3.0`. Nothing is renamed or deprecated. An app on `WidgetsApp` can give
`localizationsDelegates: RawWidgetsLocalizations.delegates` and drop `flutter_localizations`. A frame built on
`RawTextFieldHint` now draws a hint with no style of its own in the field's text style, on the field's lines at most:
give the hint's `Text` a `fontSize`, `maxLines` or `overflow` to keep another.

## Moving from 3.1 to 3.2

Raise the constraint to `ui_core: ^3.2.0`. Nothing is renamed or deprecated. `RawWidgetsLocalizations` has new
words (the text selection menu's, `remainingTextFieldCharacterCount`, and Material's picker, menu and scrim words):
a class that extends it gets them in English, and one that implements it adds them.

## Moving from 3.0 to 3.1

Raise the constraint to `ui_core: ^3.1.0` and run `dart fix --apply`. The deprecated names stay until 4.0.0.

| 3.0 | 3.1 | How |
|---|---|---|
| `dampingRatio` and `stiffness` on a part | `motion: RawMotion.spring(dampingRatio: d, stiffness: k)` | dart fix |
| `closeDampingRatio` and `closeStiffness` on a route | `closeMotion: RawMotion.spring(...)` | dart fix |
| `dampingRatio` and `stiffness` on `RawAdaptiveShell` | `navigationMotion: RawMotion.spring(...)` | dart fix |
| `RawStyle`'s `fill`, `foreground`, `edge`, `overlay` | `backgroundColor`, `foregroundColor`, `sideColor`, `overlayColor` | dart fix |
| `RawStyle.from`'s `disabledFill`, `disabledForeground` | `disabledBackgroundColor`, `disabledForegroundColor` | dart fix |
| `RawTapTargets.floorFor`, `floorOn` | `sizeFor`, `sizeOn` | dart fix |
| `RawSelectOpenPlace.unlitChosen` | `chosenNotHighlighted` | dart fix |
| `RenderTapTargetPadding.faceRectOf`, `faceRect` | `visibleRectOf`, `visibleRect` | dart fix |
| `RawAccentFill.ink`; `accentFill`'s `lightInk`, `darkInk` | `foreground`; `lightForeground`, `darkForeground` | dart fix |
| `RawButton`'s `button`, `link`, `tab`, `toggled`, `inMutuallyExclusiveGroup` | `role` (below) | by hand |
| `RawKeylineRegion` | nothing: it had no effect at run time | by hand |
| `RawKeylineFace` | ui_core_test's `faces:` on the checks | by hand |
| `RawCapCenter.knownCapHeights` | a `RawTypeface` with its `capHeight` in a `RawTypefaceScope` | by hand |

A call that gives one of a spring pair gets the part's default for the other. A timed token
(`RawMotion.timed`) runs as the critically damped spring that settles in its duration, and `RawMotion.none` lands at
once.

`RawButton` says what a screen reader hears it as with one `role`. `dart fix` cannot read a flag's value, so move
these by hand; left at the default role, the old flags still decide.

| 3.0 | 3.1 |
|---|---|
| `button: false` | `role: RawButtonRole.none` |
| `link: true` | `role: RawButtonRole.link` |
| `tab: true` | `role: RawButtonRole.tab` |
| `toggled: x` | `role: RawButtonRole.toggleSwitch, checked: x` |
| `inMutuallyExclusiveGroup: true` | `role: RawButtonRole.radio`, with `checked` |
| a checkbox's `checked: x` | unchanged (`checked` alone still means a checkbox), or `role: RawButtonRole.checkbox, checked: x` |

## Moving from 2.x to 3.0

Each break, and what to write instead. `dart fix --apply` makes the one marked "dart fix" (`lib/fix_data.yaml`;
`test_fixes/` holds it, before and after).

- **`package:ui_core/host.dart` is gone.** `NavTab`, `ShellAction`, `ChromeGround`, `ChromeGroundScope`,
  `PreviewPlatform`, `PreviewDevice`, `PreviewFrameData`, `PreviewFrame`, `PreviewStage`, `PreviewPlatformDevice` and
  `MediaSlotImage` have no replacement in ui_core: a design system keeps what it needs of them as its own code.
- **`package:ui_core/inventory.dart` is gone.** `RawInventory`, `RawInventoryRow`, `RawInventoryEntry`,
  `RawInventoryError`, `RawInventoryGallery`, `RawInventoryRowBuilder` and `RawInventoryGroupBuilder` have no
  replacement.
- **`ShellInsets` is `RawShellInsets`, in `package:ui_core/ui_core.dart`.** The bottom inset a shell's bar asks its
  pages to keep clear is ui_core's own, beside `RawAdaptiveShell`: a design system's shell publishes it over its pages,
  and its screens and toasts spend it. `RawShellInsets(bottomInset: 80, child: page)` and
  `RawShellInsets.of(context)` read as before. `dart fix` renames the class where it is used; an import that names it
  (`show ShellInsets`) you rename by hand, as `dart fix` leaves combinators (the analyzer flags it).
- **`RawRoutePresentation` and `RawRoutePresentationScope` come from `package:ui_core/ui_core.dart` alone.**
  `host.dart` re-exported them; import the main library.
- **2.0's `dart fix` changes are gone** (`RawShapeLimits` and the others "Moving from 1.x" marks). Move a 1.x app to
  2.x first.

## Moving from 1.x to 2.0

Each break, and what to write instead. `dart fix --apply` makes the ones marked "dart fix" (`lib/fix_data.yaml`).

- **`RawShapeLimits` is `RawShapeRanges`, and nothing applies it.** `clamp`, `clampCorners`, `nearestStyle`,
  `nearestStep`, `cornerFreedom`, `cornerSteps` and `debugDescribeClamps` are removed. Use the scheme as given;
  keep the ranges for docs and tests: `ranges.describe(scheme)` lists what lies outside, `contains` asks, and `fit`
  moves a scheme in for an editor's reset. `dart fix` renames the class.
- **`RawCornerFreedom` is removed.** Drop it: a part draws every corner its style gives. A design system that keeps its
  corners symmetric says so in its docs and presets (`RawCorners.vertical`, `RawCorners.horizontal`).
- **`RawStyle` has twelve more slots.** A subclass that overrides `copyWith`, `merge` or `==` adds them (no
  published look subclasses it).
- **`RawPalette.readableTone` and `RawPalette.accentFill` take `ratio` with no default.** Pass the ratio you
  chose (`ratio: 4.5` is what 1.x used). ui_core holds no contrast number of its own.
- **`RawTab.icon`, `RawNavigationDestination.icon` and `selectedIcon` are widgets.** Wrap the `IconData` in
  `Icon(...)`; a `destinationBuilder` that drew a glyph by its code point draws the widget, in an `IconTheme` of its
  own (`IconTheme.merge(data: IconThemeData(color: ...), child: destination.icon)`). A design system without an icon font gives
  its glyphs as widgets, or by role through `RawGlyphs`.
- **`RenderCapCenter` takes its factor by name, and the factor may be null.** Write
  `RenderCapCenter(capHeightFactor: f)`; `RawCapCenter.capHeightFactor` and `RenderCapCenter.capHeightFactor`
  are `double?` (null: the platform typeface's). A check that read the factor reads
  `RenderCapCenter.effectiveCapHeightFactor`, the one the label is centred by. (`dart fix` cannot move a positional
  argument to a name.)
- **A label centres by its own family first.** `RawCapCenter` looks the label's family up in the
  `RawTypefaceScope` above, then in `RawCapCenter.knownCapHeights`, and only then takes the factor it was given.
  A label in a family neither lists draws exactly as in 1.x. A design system that gave a listed family another number puts
  that typeface in its scope: `RawTypefaceScope(typefaces: [RawTypeface(family: 'Inter', capHeight: f)], ...)`.
- **`RawDensity.height` and `RawDensity.padding` hold no minimum of their own.** `least` is 0 (it was 16 for a
  height and 4 for padding). Pass `least: 16` (or your own minimum) where you relied on it.
- **`RawMotionPolicy` takes a mode.** `RawMotionPolicy(reduceMotion: true)` is
  `RawMotionPolicy(mode: RawMotionMode.reduced)`; the `reduceMotion` getter stays (true when reduced or off), and
  `RawMotionPolicy.of` reads `RawMotionScope.of`. `dart fix` writes
  `mode: x ? RawMotionMode.reduced : RawMotionMode.full` for `reduceMotion: x`.
- **`RawCarousel.duration` is `motion`.** `duration: d` is
  `motion: RawMotion.timed(duration: d, curve: Curves.easeInOutCubic)` (the curve 1.x turned on); a spring or
  `RawMotion.none` works too. `dart fix` makes the change.
- **`RawAdaptiveShell.branches(transitionDuration:)` is `transitionMotion:`.** `transitionDuration: d` is
  `transitionMotion: RawMotion.timed(duration: d, curve: Curves.linear)` (the controllers 1.x ran were linear; the
  builder curves them), and `Duration.zero` is `RawMotion.none`. `dart fix` makes the change.
- **`RawInputDecorator.invalid` and `RawInputDecoratorDetails.invalid` are `isError`**, as on `RawButton`,
  `RawInputGroup` and `RawOtpField`. `dart fix` renames the arguments and the reads.
- **`RawSwipeAction.destructive` is `isDestructiveAction`**, as on `RawDialogAction` and `RawMenuEntry`.
  `dart fix` renames it.
- **`RawSegmentedButton.selectFollowsFocus` is removed.** It changed nothing: a one-choice group chooses as the
  arrows move, as a radio group does, and a group of many never does. `dart fix` drops the argument.
- **`RawToaster.tick` is removed.** A toast's time is counted in tenths of a second. `dart fix` drops the
  argument.
- **`RawAlertDialog.actionWidgets` is removed.** Give `RawDialogAction`s with a `labelWidget` (each keeps the
  dialog's focus order, safe action and screen reader label), or draw the whole bar with `actionsBuilder`.
- **`dart fix` carries 2.0's changes only.** The renames of 0.4.0 to 0.9.0, kept through 1.x, are gone: move a
  0.x app to 1.x's names with ui_core 1.x first.

## Moving from 0.8 to 0.9

0.9.0 renamed the behaviours for what they do: `RadioGroupKeyboardFix` is `RawRadioGroupTraversal`,
`RawTooltipFocusFix` is `RawTooltipFocusTrigger`, `TapTargetPadding` is `RawTapTargetPadding`, and
`RoutePresentation` and `RoutePresentationScope` are `RawRoutePresentation` and `RawRoutePresentationScope`.

1. Raise the constraint to `ui_core: ^0.9.0` and run `dart fix --apply`. It renames those five classes,
   `RawForm(onSubmit:)` and `RawFocusShown.focused`, in every file that imports `ui_core.dart` or `host.dart`, or a
   published design system's `_ui`, `_parts` or `_host` library. dart fix leaves alone a name in a `show` or `hide` list,
   in a `const` creation (`const RadioGroupKeyboardFix(…)`) or in an `is` test, a parameter passed through a typedef
   of `RawForm`, Dart in Markdown (a README's blocks), and a file that reaches ui_core another way: rename those by
   hand, where `dart analyze` names each. It leaves comments too, `///` examples among them: search for the old
   names, since only a test that compiles the examples will name those.
   Inside a split-button or scroll-area builder it may write `onFocusChange` for the builder's own `focused` value;
   the builder edit below replaces that line. The longer names can wrap a one-line `if` that a lint then wants
   braced.
2. By hand, as `dart analyze` points at them:
   - `buttonBuilder: (context, part, states, open) => …` becomes `buttonBuilder: (context, details) => …`, reading
     `details.part`, `details.states` and `details.isOpen`.
   - `frameBuilder: (context, focused, area) => …` becomes `frameBuilder: (context, states, area) => …`, with
     `states.contains(WidgetState.focused)` for `focused`.
   - `controller.setExpanded(node, true)` becomes `controller.expand(node)`; `false`, `controller.collapse(node)`.
   - `RawChartTable(…)` names its first column: `xHeader: 'Month'`. A slices table may drop `valueHeader` and
     `shareHeader` for the localized words.
   - `DisplayFormat` from `host.dart`: format with `RawWidgetsLocalizations.of(context)` (`formatMediumDate`,
     `formatDecimal`, `formatPercent`…), or keep the English formats in your own code.
   - A test that set `RawCalendarController.hovered` moves a mouse over the day instead.
   - `RawOtpField(semanticLabel: null)` used to mean no name; pass `''` for that now.
