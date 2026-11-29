## 0.1.0

First release of Lacquer: Flutter controls in black and red lacquer, eggshell and shagreen, strung with brass, on
ui_core 0.8.8.

- Every component the looks share but the floating action button (a screen's one main action stays on the page):
  - Actions: buttons (lacquer, primary, text, destructive), icon buttons, button groups, toggle groups, split buttons,
    links and key caps.
  - Fields: text field, text area, search, password, input group, one-time code, number, select, combobox, tag input,
    file drop, and `LacquerField` round any control.
  - Choices: checkbox, radio group, switch on ebony and shagreen, chips, segments, slider, range slider, rating.
  - Dates and pickers: date and date range fields, time field, calendar, wheel, time wheels, colour picker.
  - Navigation: app bar, adaptive scaffold, navigation bar, rail and drawer, tabs, breadcrumb, pagination, steps, page
    dots, menu bar and command palette.
  - Containers: Deco card, rows and grouped lists, section header with speed lines, disclosure, table, data table,
    divider, scroll area, split view, carousel, reorderable list, swipe row, pull to refresh, tree, timeline, avatars,
    badge, tags, picture with a fallback, description list.
  - Overlays: dialog; bottom sheet (on `RawBottomSheetRoute`, standing on the scaffold's bar of places on a phone and covering a screen's footer, the dialog from
    1024); side sheet; action sheet; popover, hover card, tooltip, menu and context menu; toast; banner.
  - Feedback: progress bar, spinner, skeleton, status view, meter.
  - Charts: line, area, bar, donut and sparkline, picked by hover, touch or the arrow keys and read to a screen reader.
- `LacquerInventory.registry` (`package:lacquer_ui/lacquer_parts.dart`): every shared component with a live specimen,
  checked by `RawInventory.verify`.
- Six lacquers (Laque noire, Laque rouge, Coquille, Galuchat, Macassar, Lapis), each by night and by day.
- A brand's Lacquer: `LacquerThemeData.from(metal:)` takes a brand's colour as its brass, toned only where it must be
  to hold 3:1 on the lacquer and 4.5:1 under its words.
- `LacquerOrnament` tunes the effects: presets `full` (the default), `quiet` and `plain`, and one knob per layer
  (`frame`, `trim`, `sectionRules`, `polish`, `grain`). The brass line, the lacquer fill, the turned hardware and
  inlaid focus stay in every setting.
- Corners on ui_core's `RawStyle.corners`: one step on all four, square to medium. Buttons, icon buttons, chips,
  toggles, fields and selects round by it; a card's stepped cut takes its size from it.
- A date field writes the day in the app's locale ("Nov 23, 2026" in English).
- Keyboard focus is inlaid: slim brass lines inside the part, shown under the keyboard alone.
- Text scaled up to 200%: a button's words wrap to a second line, the button growing round them with room above and
  below, rather than end cut short; a chart's axis words grow with the text, and the room for them; segments that
  don't fit side by side wrap onto balanced rows (two and two, not three and one), each row the whole width; a
  chart's x labels thin at a regular step (Mon, Wed, Fri, Sun).
- Right to left, words are set without tracking, so Arabic's letters stay joined; Amiri stands in for Arabic under
  Marcellus and Jost; the app bar's back and close buttons are named in the app's language (`RawWidgetsLocalizations`).
  The example, Folio, speaks Arabic (`?lang=ar`, or `?dir=rtl`).
- Works under `MaterialApp`, `CupertinoApp` and `WidgetsApp`, in the app's `builder:` through `LacquerHost`.
