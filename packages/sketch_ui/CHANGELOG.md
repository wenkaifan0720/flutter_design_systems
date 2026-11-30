## 0.3.0

- **Requires ui_core 1.0.0** (and ui_core_test 1.0.0 in tests).
- **`SketchApp`: the app, on Flutter's widgets layer, as `CupertinoApp` is.** It lays everything an app needs from
  the look, so an app depends on sketch_ui alone: Sketch's theme by day and by night (`theme`, `darkTheme`,
  `brightness`, `effects`), its page change for `home`, `routes` and named routes, its scroll behaviour, the toasts,
  ui_core's words in the app's language, the reading direction (right to left in Arabic, Hebrew, Persian and Urdu)
  and the words of a text field's selection menu. It takes `CupertinoApp`'s parameters, and `SketchApp.router` takes
  a `RouterConfig` or a router's delegates. `SketchPageRoute` is the page an app pushes (Sketch's page change, iOS's
  edge swipe, a fade under Reduce Motion), and `SketchScrollBehavior` the scroll behaviour: on a desktop a pencil
  thumb laid by hand at a scroll view's edge (never Material's bar), on Android the page stretching at its end. The
  README's first app, the example and the gallery are `SketchApp` apps and import no material_ui.
  `MaterialApp(builder: (context, child) => SketchHost(child: child!))` works as before, and there too the host
  gives every scroll view Sketch's thumb (one bar a scroll view: never Material's beside it).
- **Breaking: one palette.** Sketch ships its own, blue, as `SketchColors.light` and `SketchColors.dark` (new), worn
  by `SketchThemeData.light()` and `.dark()`; an app builds its own with `copyWith` (the README's Colour). The other
  five (graphite, indigo ink, sepia, forest and plum) left the package for the docs site, which has each as code to
  copy, and with them `SketchThemeData.presets`, `SketchThemeData.palettes`, `SketchThemeData.preset`,
  `SketchColors.preset` and `SketchHost.palette`. `SketchPaletteSwatch` stays and draws any `RawNamedPalette`. The
  example's Settings offers Sketch's blue and a teal of its own; the gallery wears Sketch's own.
- **Breaking: a smaller main library.** `sketchContrast` (a copy of ui_core's `RawPalette.contrastRatio`) is gone.
  `showSketchSheet` folded into `showSketchBottomSheet`, which takes `dialogOnDesk: false` to stay a sheet on a desk.
  `SketchOtpField` says what is wrong with `errorText`, as every Sketch field does (it took `isError`).
  `SketchDatePicker` and `SketchDateRangePicker` report a cleared day through `onChanged` (null), with
  `clearable: true` in place of `onCleared`, as `SketchTimeField` does. The building blocks `SketchRadioFace`,
  `SketchSwitchFace`, `sketchMenuEntryRow` and `sketchSeriesColor`, and the faces' family names and metrics, moved to
  `sketch_parts.dart`, beside the pieces it carried (the field box, the hand washes, the menu's panel and rows, the
  springs, the group radios, the page column); `SketchHandClip` (a child cut to a box drawn by hand) and the choice
  faces' wash and tick join them. Every piece a part is built from is there, so a part copied out of the package
  builds on the public libraries alone. Moving from 0.2 lists each.
- **Breaking: the labels keep their hand.** `SketchThemeData.from(fontFamily:)` (and `SketchTextTheme.from`) sets
  the words to read and keeps Caveat on the labels; `handFontFamily:` sets the labels. It set both before.
  `fontFamilyFallback:` (new) follows both hands for the scripts they don't draw.
- **Corners in pairs.** A style's corners (`RawStyle.corners`) keep the two top corners alike and the two bottom ones
  alike, Sketch's law: a style that gives one corner of a pair, or the two differently, gives both the rounder step.
- A toast with an action stays at least 10 s (`showSketchToast`), long enough to reach its key; a plain one 4 s as
  before. A key coming back and a state changing settle in about 150 ms (they took about 200).
- **Drawn by hand all the way through.** Every line Sketch draws is a hand's stroke: a long one wanders along its
  length (a slow sway and a finer waver, its ends tilted a little), so list and table rules, the app bar's and the
  side column's rules, section underlines, chart axes, gridlines and bars, progress, slider and step tracks, segment
  dividers and the tab bar's rule drift as the frames do; a long thin part's long sides (a progress bar, a pill)
  wander up to an eighth of its short side. Every round mark is a circle drawn in one stroke carried a little past
  where it began, its fill laid a little off it: the calendar's chosen day and today, radios, avatars (a picture is
  cut to the hand's circle), the switch thumb, the spinner's ring, badges, chart dots, tone pips and the state wash
  round a small control. Paper with no line of its own (a meter's ink, a legend key, a skeleton) is laid by hand
  too. Text stays crisp.
- **`SketchIcon` and `SketchIcons`.** `SketchIcon` is an `Icon` that draws Lucide's icons by hand from their
  strokes (the look's own parts draw theirs with it); `SketchIcons` names 105 of them (navigation, actions, status),
  Lucide's own `IconData`, so an app needs no icon package for them, and Lucide's `...Dir` names draw by hand too,
  mirrored right to left. Any other `IconData` is drawn as given. It is an `Icon`, so a test's `find.byIcon` still
  finds a part's icon.
- **A tree's rows line up at every depth**: one row height (growing with the text) and one wash inset at every
  depth; the indent moves only where a row starts; each guide stands under its parent's chevron, clear of the row's
  wash, so a child's words start right of its parent's.
- Row washes (a table's, a tree's, a disclosure's), a segment's tint and a tab's hover are laid by hand, and a link's
  underline is a pencil stroke. A box's sides lean into it, so a clip at its edge never cuts its line; a rule's ends
  stand on the ruler's line, so rules side by side meet; a second pass follows the first line's drift.
- A dialog's content longer than the screen scrolls between its title and its actions (it overflowed before).
- A calendar's day figures grow with the text up to 1.3 times, as material_ui's calendar caps them, so two figures
  fit their circle at 200% text; a step's name breaks between words only, set smaller when its longest word can't fit.
- **Steady.** A line is drawn from its part's seed and its size: the same part draws the same lines on a rebuild, a
  hover, a press or through an animation, and the pencil keeps the paths it has drawn (by seed and size) rather
  than working them out on every frame.
- **`SketchEffects.plain` is a ruler.** At `wobble: 0` lines are straight, circles true and icons Lucide's exact
  outline; the knob runs 0 to 1 (it stopped at 0.3).
- `SketchPencil.circle` and `SketchPencil.disc` draw a hand circle and its fill; `SketchDivider.seed` gives each
  divider in a list its own line; `SketchTickPainter.roughness` follows the effects.
- `SketchPaletteSwatch`: a palette as a settings choice shows it, three pencil circles (its accent, pencil and paper)
  by day or by night, each edged in the theme's pencil so the paper's circle shows on the paper too. It goes in a
  `SketchRadioGroup`'s `secondaryOf`, a menu row or a segment (56 by 16), and says nothing to a screen reader (the
  row names the palette). The example's Settings and the gallery's use it in place of their own circles.
- `SketchScaffold`'s and `SketchSideNavigation`'s `header` stands in a band as tall as a desk's app bar, its
  capitals on the band's middle as the bar title's are, so the app's name sits on the page title's baseline beside it.
  It stood about 8 px lower. The places under it start where they did.
- **Breaking.** `SketchFileUpload.buttonLabel` is required, and `message` null shows no line. Their defaults,
  `Choose a file` and `Attach a file to this entry`, were English in every language; what the app's chooser takes
  and does is the app's to say.
- Docs, from an adopter's first app:
  - The install line is sketch_ui alone (for the rest of Lucide, lucide_icons_flutter and its import line), with a
    note for a project made from Flutter 3.50's template, whose `lib/main.dart` imports material_ui.
  - The API reference groups the parts as the README's table does (dartdoc categories: Shell and navigation, Forms,
    Lists and data, Overlays, Feedback, Charts, Theme).
  - `SketchSpacing`'s page gives each step's value and where Sketch's own pages use it.
  - `SketchScreen.footer` shows a footer of two keys.
  - The README says once that page motion needs nothing set, under `SketchApp` and, through the theme under
    `SketchHost`, under `MaterialApp`.
- The census of choices: `SketchSegmentedButton` (one choice, one or none, many) and `SketchChip` read as ui_core's
  `RawSegmentedButton` does, with a test each. Focus shows after a key only: a dialog answered with the mouse or a
  touch, and a swiped row's action, leave no focus behind (tests).
- The main library re-exports the text input types Material's and Cupertino's text fields carry (`TextInputType`,
  `TextInputAction`, `TextCapitalization`, `SmartDashesType`, `SmartQuotesType`), so a `SketchTextField`'s
  `keyboardType`, `textInputAction` and `textCapitalization` need no import of `package:flutter/services.dart`.

### Moving from 0.2

1. Raise the constraint to `sketch_ui: ^0.3.0` and `ui_core` (where the app names it) to `^1.0.0`.
2. Give each `SketchFileUpload` its `buttonLabel` (`'Choose a file'` was the default); `dart analyze` points at
   each. Give it `message` too where the box should say what to attach (`'Attach a file to this entry'` showed
   when it was null).
3. An import of `package:flutter/services.dart` kept only for `TextInputType`, `TextInputAction` or
   `TextCapitalization` beside `sketch_ui.dart` is now unnecessary (`unnecessary_import`): remove it.
4. A `pageTransitionsTheme` of `sketchPageTransitions` given to `MaterialApp` only for Sketch's page motion can go:
   the host's theme carries it.
5. `SketchEffects.plain` now draws with a ruler, and a `wobble` under 0.3 is no longer held at 0.3. An app that
   wants 0.2's plain sets `SketchEffects.plain.copyWith(wobble: 0.3)`. `SketchEffects.leastWobble` is deprecated (it
   is 0 now); a slider over the knob starts at `0`.
6. `SketchPencil.ring` is deprecated: a round part is drawn by hand now, its line
   `SketchPencil.circle(seed, oval, wobble:)` stroked and its fill `SketchPencil.disc`.
7. Goldens of Sketch's parts change: every line and circle moves a little. Record them again.
8. Optionally, `Icon(LucideIcons.x)` in an app becomes `SketchIcon(SketchIcons.x)` to draw it by hand as Sketch's
   parts do; lucide_icons_flutter can go if nothing else names it.
9. Sketch's five other palettes left the package. Where the app named one, copy its code from Sketch's docs
   page (https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch/): each is
   `SketchColors.light.copyWith(...)` by day and `SketchColors.dark.copyWith(...)` by night, given to
   `SketchThemeData(colors:)`. Then:
   - `SketchThemeData.preset('blue', b)` → `SketchThemeData.light()` or `SketchThemeData.dark()` (or
     `SketchThemeData.of(b)`); `SketchColors.preset('blue', b)` → `SketchColors.light` or `SketchColors.dark`.
   - `SketchThemeData.preset(id, b)` and `SketchColors.preset(id, b)` for another → the copied palette's theme or
     colours.
   - `SketchHost(palette: p)` → `SketchHost(theme: day, darkTheme: night)` (or `SketchApp(theme:, darkTheme:)`)
     with the palette's two themes.
   - `SketchThemeData.palettes` in a picker → the app's own list of `RawNamedPalette`s (an `id`, a `label`, its
     swatches by day and by night: accent, pencil, paper), `SketchPaletteSwatch` as before.
10. Optional: move to `SketchApp`. Replace `MaterialApp(builder: (context, child) => SketchHost(...))` with
    `SketchApp(...)`, giving it the host's `theme`, `darkTheme`, `brightness` and `effects`, and the routes, locales
    and title the `MaterialApp` had; push `SketchPageRoute` where the app pushed `MaterialPageRoute`; drop the
    material_ui import, and its dependency when nothing else uses it. An app that keeps `MaterialApp` changes nothing.
11. Names that left the main library or changed shape; `dart analyze` points at each:
    - `sketchContrast(a, b)` → `RawPalette.contrastRatio(a, b)` (ui_core's, which `sketch_ui.dart` carries).
    - `showSketchSheet(context: c, builder: (_) => SketchSheet(title: t, footer: f, child: x))` →
      `showSketchBottomSheet(context: c, title: t, footer: f, builder: (_) => x)`; add `dialogOnDesk: false` where the
      sheet should stay a sheet on a desk.
    - `SketchOtpField(isError: true)` → `SketchOtpField(errorText: 'What is wrong')`, whose words stand under the boxes.
    - `SketchDatePicker` and `SketchDateRangePicker`: `onCleared: () => set(null)` → `clearable: true`, and
      `onChanged` takes the null (`ValueChanged<DateTime?>`, `ValueChanged<SketchDateRange?>`).
    - `SketchRadioFace`, `SketchSwitchFace`, `sketchMenuEntryRow`, `sketchSeriesColor` and the faces' names
      (`sketchFontPackage`, `sketchRegisteredFamily`, `sketchHandFamily`, `sketchTextFamily`, `sketchArabicFamily`,
      `sketchHandCapHeightFactor`, `sketchTextCapHeightFactor`, `sketchHandSizeAdjust`) → import
      `package:sketch_ui/sketch_parts.dart`, where a part built from Sketch's pieces finds them. `sketchLoadFonts` stays.
12. An app that gave `SketchThemeData.from(fontFamily: f)` and wants its face on the labels too adds
    `handFontFamily: f`.
13. A style giving one corner of a pair (`RawCorners(topEnd: ...)`), or the two differently, now rounds both: give
    the pair one step.

## 0.2.0

- **Requires ui_core 0.9.0** (and ui_core_test 0.7.0 in tests), the release that fixes ui_core's API for 1.0. The
  ui_core names this library passes on follow it: `RawRadioGroupTraversal` (was `RadioGroupKeyboardFix`),
  `RawTooltipFocusTrigger` (was `RawTooltipFocusFix`), `RawTapTargetPadding` (was `TapTargetPadding`),
  `RawRoutePresentation` and `RawRoutePresentationScope` (were `RoutePresentation` and `RoutePresentationScope`),
  `RawForm(onSubmitted:)` (was `onSubmit:`) and `RawFocusShown.onFocusChange` (was `focused`); a split button's and
  a scroll area's builders take ui_core's details. ui_core's CHANGELOG lists the rest.
- **One import draws an app**: `package:sketch_ui/sketch_ui.dart` carries Flutter's widgets library
  (`package:flutter/widgets.dart`), as material_ui and cupertino_ui do, so a page needs no import of its own for
  `Widget`, `StatelessWidget` or `Text`.
- **`sketch_parts.dart` and `sketch_host.dart` follow semantic versioning** with the main library, as ui_core 0.9.0's
  `host.dart` and `inventory.dart` do: they no longer say they may change in any version. Until 1.0.0 a minor
  release may break any of the three, and says how to move. Nothing moved out of them.
- `SketchTickPainter`, the tick a chosen menu row carries, comes with the main library (it was in the parts library
  only), so an app draws the same tick for a selection of its own, a row whose whole width is the target.
- `SketchOtpField` with no `semanticLabel` is named by the app's localizations (ui_core's `oneTimeCodeLabel`): "One-time
  code" in English, as before, and in the app's language elsewhere.
- `SketchSideNavigation`, the scaffold's side column from 1024 wide, takes any footer: a `SketchListTile` there, or
  any footer that lays out on a `LayoutBuilder`, had thrown ("LayoutBuilder does not support returning intrinsic
  dimensions") and then failed the semantics tree's checks. The column still scrolls when its places don't fit, the
  footer last, and stands the footer at its foot when they do.
- A `SketchTooltip` round a `SketchMenu`'s or a `SketchPopover`'s key stays hidden while the menu or the popover is
  open, and, as Material's tooltip, hides when its control is pressed (a click, or Enter or Space) until the pointer
  or the focus leaves it. A row's "More" note had stood over the menu it opened and covered Delete.
- `SketchCommandPalette` tells the highlighted command from the hovered one: the row Enter runs keeps the press wash,
  with the zigzag under its words once a key has moved through the palette, as Sketch shows focus; a row under the
  pointer alone takes the lighter hover wash. Both had worn one wash, so with the pointer resting on one row and the
  arrows on another, two rows looked chosen.
- `SketchChip` keeps its label on one line and fades it at the line's end, as material_ui's chip does, when it is
  wider than the line; a screen reader hears it whole. An Arabic label at twice the text size on a phone had run
  34 px past the chip.
- `SketchDatePicker.onCleared` and `SketchDateRangePicker.onCleared` (new): given one, a field holding a day shows a
  Clear key under its calendar, at its end, and choosing it closes the calendar and takes the day back. A field with
  no day, or with no `onCleared`, shows none, as before. A date field could not be emptied once a day was chosen.
- `SketchRadioGroup.secondaryOf` (new) puts a swatch or a glyph after a choice's words, decoration a screen reader
  does not hear; a tap on it chooses. The README's ink picker and the example's Settings choose the ink with it, one
  choice of six, each by its name and its swatches.
- A `SketchListGroup` of `SketchSwipeRow`s keeps its frame whole: its line is drawn over the rows and a swiped row,
  with its actions, is clipped inside it, held mid-swipe, settling and open, either way, left to right and right to
  left. The rows' paper had covered the line's inner half, so a side was one stub per row, and a swiped row's words
  and its Remove panel ran over the frame.
- Day to night and back turns on one frame, the page and every part together, and no frame on the way stands ink
  on paper under 4.5:1. The page had turned on the host's spring while each part's frame followed on its own timing,
  so mid-turn frames stood a night card on day paper. A new ink keeps its calm spring, the parts' frames on its
  timing; Reduce Motion turns both on one frame.
- A labelled `SketchCheckbox`'s box and each `SketchRadioGroup` circle stand on the fields' edge, where a text
  field's box and its label start; the row stays the target, its wash reaching past the edge outward. They had stood
  10 px in. The words stand where they stood from the box.
- `SketchAppBar` on a `SketchScreen` keeps its title and its keys to the page's column (`maxWidth`), so at 1440 its
  keys end where the body ends, left to right and right to left; its paper and its line still run the page's width.
  At 1440 its Edit key had ended 334 px past a 640 body. From 600 wide, a scrolling `SketchScreen`'s `footer` keeps
  its keys at the column's end, as Material's persistent footer buttons do, and now follows the body: right under a
  body shorter than the window, at the window's foot under a taller one. At 1440 a short form's Save had stood 668 px
  under its last field. On a phone, and with `scroll: false`, it stays at the window's foot.
- `SketchField` follows the focus of the control inside it: the focus from a key in a control with no focus node of
  the app's (a segmented button) draws the zigzag under the field's label, and a pointer's draws none.
  Sketch's own fields round it, whose box is drawn twice after a key, draw none under its label, as before. `focused`
  still draws it at any time. The zigzag had needed the app to feed `focused`.
- The example, `example/lib/main.dart`, is a small app to copy: a scaffold of three places, a list of swipe rows
  pushing a book's page with `MaterialPageRoute`, a removal asked in a dialog with Undo in a toast, a form in a
  `RawForm`, and Settings with the ink as a radio group. The gallery is its own entry point, `example/lib/gallery.dart`
  (`flutter run -t lib/gallery.dart`). The Example tab had shown the gallery's router.
- README: a new project on Flutter 3.50 already depends on `material_ui`; pages (`MaterialPageRoute` or `SketchPage`)
  and the footer; forms (`RawForm`, its key and `submit()`, which fields validate themselves), and writing a day with
  `RawWidgetsLocalizations.formatMediumDate`; the ink picker.

### Moving from 0.1

1. Raise the constraint to `sketch_ui: ^0.2.0` and run `dart fix --apply`: it renames ui_core's five classes,
   `RawForm(onSubmit:)` and `RawFocusShown.focused` where a file imports `sketch_ui.dart`, `sketch_parts.dart` or
   `sketch_host.dart`. ui_core's "Moving from 0.8" lists what it leaves to you (a name in a `show` list, a `const`
   creation, a builder of your own on `RawSplitButton` or `RawScrollArea`).
2. A file that imports `package:flutter/widgets.dart` beside `sketch_ui.dart` may drop it: the analyzer calls it
   unnecessary (`unnecessary_import`), and `dart fix --apply` drops it.
3. `SketchOtpField(semanticLabel: null)` is named "One-time code" in the app's language; pass `''` for no name.

## 0.1.0

First release of Sketch: Flutter controls drawn in pencil on calm paper, hand-lettered, on ui_core 0.8.8.

- Every component the looks share but the floating action button (a screen's one main action stays on the page):
  - Actions: buttons (pencil, primary in the accent, text, destructive), icon buttons, button groups, split buttons,
    links and keys.
  - Fields: text field, text area, search, password, input group, one-time code, number, select, combobox, tag input,
    file drop, and `SketchField` round any control.
  - Choices: checkbox, radio group, switch with a hatched track, chips, segments (one choice or many), slider, range
    slider, rating.
  - Dates and pickers: date and date range fields, time field, calendar, wheel, colour picker.
  - Navigation: app bar, adaptive scaffold (bar, rail from 600, side column from 1024), tabs, breadcrumb, pagination,
    steps, page dots, menu bar and command palette.
  - Containers: card, rows and grouped lists, section header, disclosure, table, data table (sort, select, pages),
    divider, scroll area, split view, carousel, reorderable list, swipe row, pull to refresh, tree, timeline, avatars,
    badge, tags, picture with a drawn fallback, description list.
  - Overlays: dialog; bottom sheet (on `RawBottomSheetRoute`, standing on the bottom bar on a phone, the dialog from
    1024); side sheet; action sheet; popover, hover card, tooltip, menu and context menu; toast; banner.
  - Feedback: progress bar, spinner, skeleton, status view, meter.
  - Charts: line, area, bar, pie and sparkline, each series hatched at its own angle, picked by hover, touch or the
    arrow keys and read to a screen reader.
- `SketchInventory.registry` (`package:sketch_ui/sketch_parts.dart`): every shared component with a live specimen,
  checked by `RawInventory.verify`; COMPLETENESS.md lists them.
- The pencil: `SketchFrame` and `SketchInk` draw any widget's frame (paper, line, a second pass, a wash, hatching);
  `SketchRule` draws a line along one side. Lines are seeded, so a part draws the same line every frame.
- Six inks (Blue, Graphite, Indigo ink, Sepia, Forest, Plum), each by day and by night, and
  `SketchThemeData.from` for a brand's colour and faces. Caveat for titles and labels, Shantell Sans for reading.
- `SketchEffects` tunes the decorative layers: presets `full` (the default), `quiet` and `plain`, and one knob per
  layer (`wobble`, `overshoot`, `secondPass`, `hatch`, `drawOn`, `pageTravel`, `tilt`). A steady line on a regular
  shape and every law stay in each setting.
- Corners on ui_core's `RawStyle.corners`: Sketch is square by default and opens its scale inside bands (0 to 16),
  one step for each corner (`perCorner`), mirrored right to left.
- A date field writes the day in the app's locale ("Nov 23, 2026" in English).
- Keyboard focus is drawn in the part, shown under the keyboard alone: a zigzag under the words, a field's box drawn
  twice, or a light hatch in a small control's face.
- Works under `MaterialApp`, `CupertinoApp` and `WidgetsApp`, in the app's `builder:` through `SketchHost`.
