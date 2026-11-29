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
