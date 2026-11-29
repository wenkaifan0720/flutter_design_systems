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
