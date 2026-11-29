## 0.2.0

- Requires ui_core 0.9.0 (ui_core_test 0.7.0 for the checks), the API ui_core 1.0 keeps. **Breaking**, through the main library, which re-exports ui_core: its behaviours are named for what they do (`RawRadioGroupTraversal`, which goes round a `LacquerRadioGroup`'s rows, was `RadioGroupKeyboardFix`; `RawTooltipFocusTrigger`, `RawTapTargetPadding`, `RawRoutePresentation` and `RawRoutePresentationScope` the same), and the rest of ui_core 0.9.0's list (its CHANGELOG, "Moving from 0.8"). `LacquerOtpField`'s default name is ui_core's `RawWidgetsLocalizations.oneTimeCodeLabel`, "One-time code" in English, in the app's language.
- The main library exports Flutter's widgets (`package:flutter/widgets.dart`), as material_ui and cupertino_ui do: an app's `Widget`, `Text` and `Column` come with `import 'package:lacquer_ui/lacquer_ui.dart';`.
- `lacquer_parts.dart` (for a component copied out of the package) and `lacquer_host.dart` follow semantic versioning with the main library, as ui_core's `host.dart` and `inventory.dart` do from 0.9.0. They export what they exported in 0.1.0 but `LacquerRowToggle`, which no part has ever used: it stays in the package, in no library. Every other helper in `lacquer_parts.dart` is one a copied component needs.
- `LacquerTooltip` hides when its control takes a press (a click, or Enter or Space on the focused control) and stays hidden until the pointer or the focus leaves it, as Material's does; and it never stands over the surface its control opened: `LacquerMenu` and `LacquerPopover` keep a tip round their key hidden while they are open. A row's ⋯ tip stood over the menu it opened and covered Delete.
- `LacquerCommandPalette` lights one row, the keys': the row the pointer rests on takes the lit row's faint polish alone, without its brass end lines (`LacquerMenuRow.hovered`), where it drew the two alike.
- `LacquerSkeleton` is a block in the hairline's tone that breathes between its full and half strength, never louder than a row's own line, by night or by day. It breathed toward the rim's brass, as loud as a control's edge (about 4:1 on the ground by night), louder than the rows it stood for.
- `LacquerDialog`'s actions follow its words from 600 wide: centred under a `crown`ed dialog's centred title and words, at the row's end when `crown` is false (as on a desk's bottom sheet, which stands as an uncrowned dialog). They stood centred either way, where the doc said the end. Below 600 they share the row, as before.
- `LacquerSwitchListTile` and `LacquerCheckboxListTile` take `contentPadding`, as Material's list tiles do; null keeps a list row's inset, 14 in from both ends. Among a form's fields, `contentPadding: EdgeInsets.zero` stands the row's words on the labels' edge and its switch on the fields' end, where they stood 14 px in. The docs, the README's form and the gallery's Add a book say so.
- `LacquerRadioGroup` takes `secondaryOf`, as Material's `RadioListTile.secondary`: something of a choice's own at its row's end, such as a palette's swatches. The row stays one radio to a screen reader, named by its words.
- `LacquerDescriptionList` on a wide screen stands each term's small capitals on the baseline of the words beside it; the term stood about 5 px high.
- `LacquerScaffold`'s and `LacquerNavigationDrawer`'s `header` stands in the title's face (`LacquerTextTheme.title`, in ink) unless its words say otherwise, its first baseline on the app bar title's beside it, so `Text('Shelf')` is enough. The app bar's band keeps to the page: the side column is its own lacquer, closed by its brass string.
- `LacquerScreen`'s body starts 24 px under the app bar's band, as other looks' screens do and as it starts on a screen with no bar; it stood 8 px under the brass. An app that added its own 24 px at the top of a body can drop it.
- The example is a small app to copy (`example/lib/main.dart`): three places, a book's page, a form with a date and a switch row, and settings with the lacquers and their swatches. The gallery of every part runs with `flutter run -t lib/gallery.dart`.
- Docs: `LacquerSpacing`'s constants show their values; `LacquerScreen` names a form's measure on a desk (`maxWidth: 640`); `LacquerDatePicker` names `RawWidgetsLocalizations.formatMediumDate` for a day written elsewhere. The README imports `lucide_icons_flutter` where it names it and shows a form's submit: `RawForm(onSubmitted:)`, a key or `RawForm.of` under a `Builder`, and `submit()`.

### Moving from 0.1.0

1. Raise the constraint to `lacquer_ui: ^0.2.0` and run `dart fix --apply`: it renames ui_core's behaviours in every file that imports `lacquer_ui.dart`, `lacquer_parts.dart` or `lacquer_host.dart`.
2. By hand, where `dart analyze` points: ui_core 0.9.0's CHANGELOG lists the rest (a split button's or a scroll area's builder, `RawForm.onSubmit` now `onSubmitted`, `RawTreeController.expand`, `RawChartTable.xHeader`, dates without `DisplayFormat`).
3. An import of `package:flutter/widgets.dart` beside `lacquer_ui.dart` is now unnecessary (`unnecessary_import`): remove it, and `material_ui`'s too where a file uses none of Material's own names.
4. `LacquerRowToggle` is gone from `lacquer_parts.dart`. No part read it; a copied part that does can keep its own (an `InheritedWidget` carrying a row's switch value).
5. `LacquerScreen`'s body starts 24 px under the app bar's band: drop a 24 px top inset of your own.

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
