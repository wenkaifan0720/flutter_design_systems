## Unreleased

### Added

- `DesignPageDotsCheck`: each dot of a row of page dots (a carousel's, a paged view's) against the background it is
  drawn on, failing under 3:1, the contrast WCAG 2 holds the graphics a control needs to (1.4.11): a dot that isn't the
  current page shows no mark of its state, so only its own drawing tells a page is there. `dots` names the design
  system's page dots widget; each row's background is the commonest colour in its box, each dot a run of pixels apart
  from it, read as the colour that stands out most over at least a line a pixel wide and four long: `page dot 3 of 5:
  #c8c8c8 on #ffffff reads 1.66:1`.

## 2.3.0

### Added

- `DesignContrastLevels.controls`: `DesignContrastCheck` reads each checkbox, radio and switch at rest (unchecked, not
  chosen, at off, and enabled) against the background round it, the contrast WCAG 2 holds to 3:1 (1.4.11):
  `a checkbox "Remember me" at rest: #767676 on #ffffff reads 4.54:1`. A control at rest shows no mark of its state,
  so only its own drawing tells it is there, and the check read only text and icons: a checkbox drawn in its card's
  own colour passed it. Each reading is an advisory, and a problem under `controls`; one that draws nothing reads 1:1.
  It is read as the colour of its drawing that stands out most from the background (over at least a line a pixel wide
  and four long, outside its words), at three times its size at least, so a thin line covers whole pixels. Left out: a
  control that wears its words or its icon at its middle (a segment, a chip, a toggle button), which they tell; one
  whose own focus can't be taken (a disabled `RawRadio`); and one over a background of many colours.

## 2.2.2

### Fixed

- `DesignClipCheck` (and `DesignOverlayCheck`, which reads with it) no longer counts a line's letter spacing past
  its last glyph as text. A glyph's letter spacing follows it on its right, and a left-to-right paragraph sets its
  line half its spacing to the right, so every letter-spaced line was reported cut by half its spacing (a `Text`
  with `letterSpacing: 2.2`, "cut at their right by 1.1 px") where nothing is drawn. A clip that cuts into the last
  glyph itself is still named, by how far it cuts into the glyph.

## 2.2.1

### Fixed

- `DesignControlNodesCheck` reads each control where a pointer reaches it, not at its centre. A sheet's barrier,
  its centre under the sheet's panel, was read through a control on the panel and reported as one node with it.

## 2.2.0

A pre-release of 2.2.0, so design systems can move to its names first. A design that passed 2.1 passes it, but
for the tap target fix below.

### Added

- **`tester.runDesignCheck(check)` and `hasNoDesignProblems`**: a test runs a check on its tester and expects a report
  with no problems; a mismatch lists them. `at:` checks one part of the screen. The 19 checks whose only input is the
  screen are `DesignCheck`s; the radio group, field nodes, navigation and tone checks keep their `check` calls.
- `DesignReport.isClean`.
- `DesignCheckError` is a `TestFailure`, so a failed `verify()` reads as a failed expectation.
- `faces` on `DesignLabelCheck`, `DesignFaceInsetCheck`, `DesignOverlayCheck` and `DesignClipCheck`: the widget
  types that draw a face their pixels may not show (glass, a face drawn by its shadows). They replace ui_core's
  `RawKeylineFace` marker, which ui_core 3.1 deprecates; the checks read the marker until ui_core 4.0.

### Deprecated

Each has its new name beside it until 3.0.0, and `dart fix --apply` makes the change
(`test_fixes/check_names.dart`).

- `look` is `label` on every check, `DesignReport` and `DesignCheckError`: it names what a check reads (a design
  system, a screen, a part) and may be left out. A report with no label heads its lines "2 problem(s)".
- `DesignReport.isAligned` is `isClean`, and `DesignPalette.briefs` is `DesignPalette.common`.

### Fixed

- `DesignTapTargetCheck` reads the `RawTapTargetScope` round each control. Run from a screen's root, it held the
  controls under a scope declared lower down (in `MaterialApp.builder`, or a design system's app) to
  `RawTapTargets.fallback`'s 40 × 40, and passed controls it should have named.
- `DesignTapTargetCheck` measures a control whose node is a container's (a list item's index, a merge round a tile) by
  the box that declares its tap: it named a stock Material `TextField` padded in a `ListView`, whose node is the
  list item's.

### Changed

- The README opens with a Material screen; the example is a settings screen and its tests.
- Older entries in this file are shorter.

## 2.1.1

- Takes ui_core 3.0 as well as 2.x (`ui_core: ">=2.0.0 <4.0.0"`): the checks read nothing ui_core 3.0 moved out.

## 2.1.0

- **`DesignDragCursorCheck`**: each part a mouse drags says so and holds it for the whole drag, as `RawRangeSlider` and
  `RawReorderableList` do. A slider's track shows the click cursor and its thumb grabs; a handle, a wheel or a knob
  grabs (a divider or a colour area may show its own cursor); a drag from a thumb, a track or a handle shows grabbing
  (or that cursor) after every move and every frame until the drop, so a cursor that flickers as a quick hand passes
  the thumb fails; an off slider shows the arrow. It drags with a mouse of its own:
  `await check(screen, sendEventToBinding: tester.sendEventToBinding, pump: tester.pump)`.

## 2.0.0

ui_core_test 2.0 takes ui_core 2.0.0. Its checks test what is wrong in any design, and a look runs them on its own
defaults and presets; none is a limit on an app, and nothing in ui_core reads them. Contrast is measured, failing only
under the levels a test passes, and any check runs over named variants of a screen.

### Moving from 1.x

Each break, and what to write instead. `dart fix --apply` makes the ones marked "dart fix" (`lib/fix_data.yaml`;
`test_fixes/` holds each, before and after).

- **`DesignAlignmentReport` is `DesignReport`, `DesignAlignmentError` is `DesignCheckError` and
  `DesignAlignmentTheme` is `DesignThemeWrap`**: most checks report more than alignment. `DesignCheckError`'s
  message heads its lines with the look's name alone ("Mine: 2 problem(s)"). dart fix.
- **`DesignContrastCheck` holds no levels of its own.** `wordsFloor`, `iconsFloor`, `hintFloor`, `wordsBar`,
  `largeWordsBar` and `iconsBar` are removed (dart fix drops them). It measures: `advisories` lists every word and
  icon it reads, with its colours and ratio, and `verify` fails only under the levels a test passes as
  `failUnder: DesignContrastLevels(...)` (none by default), and on words drawn in the test's own font, whose ratio
  can't be read. A test that held a screen to 1.x's faults passes them:
  `failUnder: DesignContrastLevels(words: 2.6, largeWords: 2.6, icons: 1.9, hints: 1.7)`. Its lines no longer compare
  with Material's or Cupertino's colours.
- **`contrastFloorGuideline` is removed.** Flutter's `textContrastGuideline` holds text to WCAG's level as a
  guideline, or a test runs `DesignContrastCheck` with its own levels. dart fix can't remove a use of it.

### Added

- **`DesignSweep`**: any check over named variants of a screen (a look's style presets, palettes, densities, text
  scale 2, right to left). `show` puts the screen in each variant; `run(check)` returns one report, each line headed
  with its variant's name.
- **`DesignContrastLevels`** (words, large words, icons, hints): the levels a test passes to
  `DesignContrastCheck.failUnder`. Large words left unset are held to the words' level, a hint to the level of words
  its size, and icons to none.

## 1.0.1

- README: names every check that is not a guideline (ten of them), and leaves the release history to this file.

## 1.0.0

- **Needs ui_core 1.0.0.** The first stable release: from here a check that fails a design it passed before
  waits for 2.0.0 (the README's "Versions and what counts as breaking").
- **Added `loadFontManifest`**, which loads every font family in the package's FontManifest.json, for the checks that
  read pixels: `setUpAll(loadFontManifest)`.
- `DesignCursorCheck` names the region it read, not the field round it: a field's label, whose tap focuses the field,
  is "the label of the field "Due" (a tap on it focuses the field)", and another tap region in a field is "a tap region
  "…" in the field "…"". Only the words change.
- `DesignFieldWordsCheck` reads the words drawn anywhere under a `RawInputDecorator` as that field's. A date field's help
  and error, read with the field, were named as standing apart from the nearest text field, since a date field's
  control is no text field; words that do stand apart are named with the field they are drawn in.
- `DesignContrastCheck` skips words an overlay drawn after them covers (an open popover or menu over the page): they were
  read against the overlay's colours, and failed.
- `DesignRadioGroupCheck` says when `before` is a focus node no `Focus` holds: it failed with "a second Tab stays in
  the group", which sent the reader to the group. Its documentation shows how to find the previous control's node.
- README: what each check is made with and run with, the font loader, and samples that show their imports.

## 0.7.0

- **Breaking:** needs ui_core 0.9.0.
- **Breaking:** `DesignDocsCheck`, `DesignReadmeCheck` and `DesignExampleDepsCheck` are no longer in ui_core_test. They
  held a package to the release rules of the repository ui_core_test comes from (its docs' words, its README's install
  line and code, an example that resolves from pub.dev alone), not what is wrong in any design, so they moved to that
  repository's own tooling. `DesignToneCheck` and `DesignToneSet` stay. A test that ran one of the three can copy it
  from 0.6.3 (`lib/src/checks/package_check.dart`, under this package's BSD licence) into its own test support.
- The README now states what counts as breaking for a checks package. A check that fails a design it passed before
  is a breaking change: from 0.7.0 on, a new or stricter rule lands behind an opt-in that is off by default (or as an
  advisory, which `verify` does not fail) and becomes the default only in a major (before 1.0.0, a minor). A check that
  stops failing a design it failed wrongly is a patch.
- The docs' examples name no particular design (`look: 'Mine'`), and every reference in the docs resolves
  (`comment_references` is on).

## 0.6.3

- `DesignFaceInsetCheck` reads a round painted face to its box's edge where its rim blends into the page: initials well
  inside a ball lit only a little off its page were named as close to its top.

## 0.6.2

- `DesignFaceInsetCheck` skips a face read from its pixels that a scroll cuts (an avatar half past a list's foot), and
  reads it once it comes into view; its initials were named as close to an edge that is only the cut.

## 0.6.1

- `DesignControlNodesCheck` reads a control inside another's press, such as a share button inside a row's `RawButton`,
  and names the two as one node. A row with `RawButton(mergeSemantics: false)` (ui_core 0.8.1) passes.

## 0.6.0

- **Breaking:** needs ui_core 0.8.0.
- New checks: `DesignControlNodesCheck` (also `controlNodesGuideline`), `DesignNavigationCheck`, `DesignToneCheck`, and
  `DesignDocsCheck`, `DesignReadmeCheck` and `DesignExampleDepsCheck` (moved out in 0.7.0).
- `DesignFieldSemanticsCheck` names a field's one control, named as the field, beside the label's own words as reading
  the label twice.

## 0.5.3

- `DesignFaceInsetCheck` reads a face its own painter draws only a little off its page to the edges of its box, not to
  the stronger ink on it, and reads only a face the screen shows whole.
- A decoration of a design system's own that draws nothing (a clear press or focus surface) is no control's face.

## 0.5.2

- `DesignFaceInsetCheck` reads a painted face to its rim: a rim shaded toward the page was read short, so a label well
  inside the face was named as close to its edge.

## 0.5.1

- `DesignContrastCheck` reads the words and icons a screen draws on what is drawn under them: faults under what Material
  and Cupertino draw (words 2.6:1, icons 1.9:1, hints 1.7:1), and WCAG 2's levels as advisories.
- `DesignContrastCheck.sweep` reads a screen in five common palettes, by day and by night, and `contrastFloorGuideline`
  offers the faults as a guideline. 2.0.0 replaced the fixed levels with `failUnder`.

## 0.5.0

- **Breaking:** needs ui_core 0.7.0, and `DesignTapTargetCheck`'s touch floor where no `RawTapTargetScope` declares one
  is 40 by 40 (was 44).
- `DesignFaceInsetCheck`: a filled or outlined face keeps its label's ink at least 4 px inside its edges, the least
  Material's buttons, chips and segments keep.
- `DesignLabelCheck` names a one-line label drawn at the top of a box taller than its line, and
  `DesignDialogActionsCheck` reads the dialog's own actions over a page that says the same words.

## 0.4.0

- **Breaking:** needs ui_core 0.6.0. The messages and docs name ui_core 0.6.0's `Raw…` types; the checks keep their
  names.

## 0.3.0

- **Breaking:** needs ui_core 0.5.0.
- New checks: `DesignOverlayCheck` (an open overlay shows whole), `DesignOverflowCheck` (no row or column holds more
  than it has room for), `DesignDialogActionsCheck` and `DesignFieldWordsCheck`; `overlayGuideline` and
  `overflowGuideline` in `guidelines.dart`.
- False faults fixed: `DesignClipCheck` read the space a wrapped line broke at as cut, `DesignRadioGroupCheck` read a
  sheet's group as the page's, and `DesignListSideCheck` held every popover to 200 px below, not its own placement.

## 0.2.1

- New checks: `DesignTooltipNodeCheck` (a tooltip is on its control's node), `DesignListSideCheck` (an open list opens
  below its field while the room below holds it) and `DesignFieldNodesCheck` (a text field keeps its nodes as it is
  typed in); `tooltipNodeGuideline` and `listSideGuideline` in `guidelines.dart`.

## 0.2.0

- **Breaking:** needs ui_core 0.4.0. `DesignRadioGroupCheck` checks any group of radios,
  Flutter's `RadioGroup` with `RawRadio` and ui_core's `RadioGroupKeyboardFix` among them.
- **Breaking:** the layout review leaves this package, which keeps the checks of what is wrong in any design. The
  alignment matrix and its sheet (`DesignAlignmentMatrix`, `DesignAlignmentRow`, `DesignAlignmentEntry`,
  `DesignAlignmentBuilder`, `DesignInlineControl`, `DesignAlignmentSheet`), `DesignTextEntryCheck` and
  `DesignTextEntryBuilder`, `DesignKeylineCheck` and `DesignKeylineSheet`, `DesignRowCheck`, `DesignWidthCheck`,
  `DesignWidthLimit` and `DesignWidthKind`, `DesignSpacingCheck` and `DesignFieldPartsCheck` hold a look's own grid and
  taste; they are no longer published. A test that used one keeps it from the design systems repository.
- `DesignTextFieldNameCheck`: each text field on a screen says a name (a label, a hint or a tooltip) on its own node,
  so a screen reader does not read it as "text field" alone. It reads the semantics tree.
- `package:ui_core_test/guidelines.dart` offers the behaviour checks as Flutter accessibility guidelines, beside
  `androidTapTargetGuideline`: `await expectLater(tester, meetsGuideline(checkableRoleGuideline))`, with
  `fieldSemanticsGuideline`, `textFieldNameGuideline`, `tapTargetReachGuideline`, `cursorGuideline` and
  `labelPlacementGuideline`. The package now depends on flutter_test for them; its main library imports none of it.
- Each check's documentation says whether it reads layout boxes and the semantics tree, or the drawn pixels.

## 0.1.4

- `DesignRowCheck` reads the edge of a raised face that matches its background from its cast light and shadow.
- The package metadata links to the design systems documentation.

## 0.1.3

- `DesignRowCheck` gives an edge's offset "as laid out" from the faces' boxes, not their painted ink, and beside a
  bevelled face, whose painted edge it cannot read, holds the row as laid out only.
- `DesignFieldSemanticsCheck` reads a date or time field's segment, a node that steps and takes a tap, as one control:
  a typed date inside a `DesignField` no longer fails.
- `DesignFieldSemanticsCheck` takes a button's own name (a search field's Search) as the button's, not as a reading of
  the field's label. A node that merges several controls is still read line by line.
- `DesignRadioGroupCheck`: a group of radios is one tab stop that lands on the chosen radio, and its arrow keys move
  to the next radio that can be chosen, round the group, and choose it (Left and Right swapped right to left), as
  Flutter's `RadioGroup` does.
- `DesignCheckableCheck`: each checkbox, radio and switch on a screen says what it is: a node that says it is checked
  or toggled does not also say it is a button, and a radio says whether it is checked.

## 0.1.2

- `DesignFieldPartsCheck` holds a field's own parts: each segment of a date or time field keeps its text at least
  4 px from its frame on both sides, and a date field's segments or frame match the height of the button that opens
  its picker, as a stepper's buttons match its field's, within 1 px.
- `DesignFieldSemanticsCheck` holds each control inside a `DesignField` to a node of its own: two controls that a
  tap through the semantics tree reaches as one node fail, as do a stepper's button under a node that takes the tap in
  its place and a field label read more than once.
- List width checks now accept an equally wide field and menu when their painted edges fall between pixels.
- List width checks measure a menu by its painted surface when it draws a frame inside a fill that barely differs
  from the page, instead of by the frame.

## 0.1.1

- Selected-tab fills are measured against the visible tab face, including when a larger touch target surrounds it.
- List width checks follow transparent repaint layers to the page behind the field and its options.
- Row checks measure outlined and bevelled controls against their background and distinguish controls in separate windows.
- Rows on the same surface reuse the captured image and background measurements.

## 0.1.0

The checks a design system's tests run, moved out of ui_core 0.2.1's `package:ui_core/alignment.dart` into a package
of their own, which a design system takes as a dev dependency. Supports ui_core ^0.3.0.

### Moving from ui_core 0.2

- Add `ui_core_test: ^0.1.0` to `dev_dependencies` (and to a gallery example's `dependencies` when a page of it shows
  `DesignKeylineSheet` or `DesignAlignmentSheet`).
- Change `import 'package:ui_core/alignment.dart';` to `import 'package:ui_core_test/ui_core_test.dart';`. Every name
  is as it was: `DesignAlignmentMatrix`, `DesignAlignmentRow`, `DesignAlignmentEntry`, `DesignAlignmentBuilder`,
  `DesignAlignmentTheme`, `DesignInlineControl`, `DesignAlignmentSheet`, `DesignTextEntryCheck`,
  `DesignTextEntryBuilder`, `DesignKeylineCheck`, `DesignKeylineSheet`, `DesignLabelCheck`, `DesignRowCheck`,
  `DesignWidthCheck`, `DesignWidthLimit`, `DesignWidthKind`, `DesignWordBreakCheck`, `DesignClipCheck`,
  `DesignTapTargetCheck`, `DesignCursorCheck`, `DesignShadowClipCheck`, `DesignSpacingCheck`,
  `DesignAlignmentReport` and `DesignAlignmentError`.
- `package:ui_core/alignment.dart` also passed on `DesignSpacing`, `DesignSpacingScope`, `DesignInput`,
  `DesignTapTargets` and `DesignTapTargetScope`; this package does not. They are ui_core's, in
  `package:ui_core/ui_core.dart`, which a look's barrel passes on.

### Fixed since ui_core 0.2.1's checks

- `DesignRowCheck` leaves out a control another surface covers, wholly or in part: a window in front of it, a later
  layer of a `Stack` or an `Overlay`. Where a pointer at its middle, or at the middle of an edge, reaches something
  painted after it that fills there, what is drawn is that surface, not the control's outline. A row left with one
  control is not held. What takes the pointer in front and paints nothing (a barrier with no colour) is no cover.
- `DesignWidthCheck.checkList` reads a list's edges against the page under it. A list drawn in a repaint boundary of
  its own size (a `DesignAnchoredOverlay`'s surface) holds nothing of the page round it in its own pixels, so the
  check took the list's own colour for its ground and a frame line inside the list for its edge (a light list read
  5 px narrower than its field, 2.5 px in on each side).
- `DesignRowCheck` reads a face a look paints itself to every pixel a person tells from the ground, as its outline
  is read (`contrastFloor`). A raised face by night (Retro Platinum: a pale top and left rim, a black bottom and right
  one, on a dialog of #2e2f36) has bottom and right bands within 64 a channel of the dialog, so read by colour it
  stopped 1.3 px short there: its bottom read above its neighbour's, its capitals below the row's line.
- `DesignRowCheck` reads a row drawn in a layer of its own, clear where it stands (a section in a repaint boundary
  over the page), in the layer round it, where what lies under it is drawn too. Read against the clear pixels, taken
  as black, the same black edges were no edge (Retro Platinum's Buttons page by night).
- `DesignWidthCheck.checkList` reads a field drawn in a repaint boundary its own size (a padded `ListView`'s child)
  against the page round it. In its own image nothing of the page is round it, so a field whose rule is its edge had
  that rule read as ground: the field 2 px in on each side as drawn, and its list "2 px out past" it.
- `DesignWidthCheck` leaves out a modal barrier. A dialog's or a sheet's barrier that a tap dismisses is named for a
  screen reader ('Dismiss') and takes taps, so in an app drawn in a repaint boundary it was read as a button as wide as
  the barrier, with no content to need it.
- Every check runs from a navigator (or anything round an `Overlay`) with pages under the top one. A page under an
  opaque route is offstage: never laid out when it was built there, so `DesignCursorCheck` and the others asserted
  "RenderBox was not laid out" on its first transform. The checks read only what is painted: a box never laid out is
  passed by with what it holds, and an overlay's offstage entries too.
- `DesignLabelCheck` reads a label's capitals from the ground under its words, the row of its box nearest the face's
  colour. A chip lit a little on one side of its words (Frosted's chosen filter chip, a sheen 10 a channel lighter
  than its face) stood out by more than a sixteenth of its words' ink in every row, so the capitals read from the
  top of the line box: 30.1 device px high where `DesignCapCenter` gave 25.2, by where the chip stood.