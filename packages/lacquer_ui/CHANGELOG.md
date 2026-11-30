## 0.3.0

- Requires ui_core 1.0.0 (ui_core_test 1.0.0 for the checks), the first stable ui_core, whose API is 0.9.0's. Its
  fixes come with it: a field's label shows the cursor its control shows (the text cursor over a text entry's label,
  as Material's does), and `RawDateField` and `RawTimeField` show the text cursor while they take input.
- `LacquerPaletteSwatch`: a lacquer as a settings choice shows it, a 40 by 16 cut plate of the palette's inks, ground
  first, strung apart in brass and rimmed in `lineStrong` (an empty control's rim, 3:1 or more on its lacquer) by night
  and by day. It goes in a `LacquerRadioGroup`'s `secondaryOf`, a menu row or a segment, and says nothing to a screen
  reader (the row names the lacquer). The example's settings use it in place of their own squares.
- **Breaking.** `LacquerSwitchListTile` and `LacquerCheckboxListTile` take `title: Widget` and `subtitle: Widget?`, as
  Material's `SwitchListTile` and `CheckboxListTile` do: a `Text` is set in the row's faces (the body's in ink, the
  secondary under it) and the row is heard by its words, so a row can carry a `Text.rich`, a glyph or a badge.
- **Breaking.** `LacquerFileDrop.chooseLabel` is required. Its default, `Choose a file`, was English in every
  language; what the app's picker does is the app's to say, as a button's words are.
- The census of choices: `LacquerToggleGroup`, `LacquerSegmentedButton` and `LacquerChip` read as ui_core's
  `RawSegmentedButton` does (one choice as radios in a group, many as toggle buttons), with a test each. Focus shows
  after a key only: a dialog answered with the mouse or a touch, and a swiped row's action, leave no focus behind
  (tests).
- The main library re-exports the text input types Material's and Cupertino's text fields carry (`TextInputType`,
  `TextInputAction`, `TextCapitalization`, `SmartDashesType`, `SmartQuotesType`), so a `LacquerTextField`'s
  `keyboardType` and `textCapitalization` need no import of `package:flutter/services.dart`.

- `LacquerApp`: a Lacquer app on Flutter's `WidgetsApp` (and `WidgetsApp.router` with `LacquerApp.router`), as
  `MaterialApp` is Material's: the theme by night and by day (`theme`, `darkTheme`, `brightness`, or a `palette`), the
  look's page transitions, its scroll bars on a desktop, the words' and the reading direction's delegates for every
  locale an app lists. An app imports `lacquer_ui` alone; no `MaterialApp` underneath. `LacquerPageRoute` is the
  look's page route for `Navigator.push`, the route `LacquerPage` builds.
- **Breaking.** One lacquer ships: Laque noire, by night and by day (`LacquerThemeData.defaultPalette`,
  `LacquerThemeData.of`). The five others (`LacquerThemeData.presets`, `palettes`, `preset` and
  `LacquerColors.preset`) leave the package; each is three colours an app passes to
  `LacquerThemeData.from(ground:, metal:, lacquer:)` or, as a palette, to `LacquerThemeData.fromPalette`, and the docs
  site keeps them as examples. `LacquerColors.from` builds a lacquer of an app's own from a ground, a brass and a
  lacquer, each optional: a ground carries the cards, the dialogs and the hairlines in its hue, the words and status
  inks step until they read 4.5:1, the brass until it reads 3:1 as a mark, and the lacquer until its words read
  (`base:` is gone). A palette's swatches are its ground, its brass and its lacquer, by day and by night.
- **Breaking.** Icons are Widgets: `icon` on `LacquerDestination`, `LacquerButtonGroupItem`, `LacquerToggle`,
  `LacquerSwipeAction`, `LacquerSheetAction`, `LacquerMenuItem`, `LacquerCommand`, `LacquerBanner`,
  `LacquerStatusView` and `LacquerFileDrop`, and `LacquerTree.iconOf`, take a `Widget` (an `Icon`, an `Image`, a
  glyph), drawn at the part's size in its ink through `IconTheme`.
- **Breaking.** `LacquerTone` (`neutral`, `info`, `success`, `warning`, `danger`) is the tone of a tag and of a
  banner, in place of `LacquerTagTone` and `LacquerBannerTone`.
- **Breaking.** Names as Material's: `LacquerSegmentedButton.value` (was `selected`), `LacquerRangeSlider.valueText`
  (was `semanticFormatterCallback`, as `LacquerSlider`'s), `LacquerOtpField.error` (was `isError`, as the checkbox's).
- **Breaking.** `LacquerPanel.crown` is gone (a panel's corner is the theme's), and so are `LacquerColors.isNight`
  (`brightness == Brightness.dark`) and `lacquerContrast` (ui_core's `RawPalette.contrastRatio`). `showLacquerSheet` is
  private: `showLacquerBottomSheet` and `showLacquerSideSheet` are the public ways in.
- **Breaking, `lacquer_parts.dart` only.** A helper a copied part draws with carries the look's prefix:
  `LacquerPlate`, `LacquerPlatePainter`, `LacquerTrimPainter`, `LacquerTrimShape`, `LacquerWashShape`,
  `LacquerButtonLook`, `lacquerPaintFrame`, `lacquerPaintBrass`, `lacquerSelectionPlate`, `lacquerPlateOverlay` and
  the rest of the `paint…` functions (`paintKnob` is `lacquerPaintKnob`), `lacquerStringingInset`; and
  `LacquerMonogram.faceOf` and `inkOf` are `lacquerMonogramFace` and `lacquerMonogramInk`. The faces and rows a part
  is built from (`LacquerLabel`, `LacquerCheckFace`, `LacquerRadioFace`, `LacquerSwitchFace`, `LacquerFieldLabel`,
  `LacquerWell`, `LacquerMenuRow`, `LacquerMenuPanel`, `LacquerMenuReveal`) leave the main library for
  `lacquer_parts.dart`.
- A part's look comes from, first to last: its own `style`, its kind's style on the theme, the theme, and the look.
  `style` is new on `LacquerSwitch` (the track's brass rim), `LacquerTag` (fill, ink, rim, words, and an `icon` in
  place of its pip), `LacquerSegmentedButton` and `LacquerTabBar` (the chosen lacquer, the words, the rule),
  `LacquerSlider` and `LacquerRangeSlider` (the polished bar, the line and its stops, the knob's metal) and
  `LacquerProgressBar` (the bar, the strings and caps); the theme's `tagStyle`, `tabStyle`, `sliderStyle`,
  `progressStyle` and `navigationStyle` (the bar's, the rail's and the side column's ground, rule and words), which no
  part read, now do. A `shape` in a style keeps its border side and a rounded rectangle's radius, held to Lacquer's
  medium corner; a pill, a circle or uneven corners keep the look's stepped outline.
- Four frames: `LacquerFrame.meander` (a Greek key), `rope` (a twisted cord), `stepped` (a ziggurat's steps) and
  `scallop` (a run of shells), each with its keystone at the top and its contrast beside words held in every lacquer.
- `LacquerTextTheme.copyWith` and `merge`; `LacquerTextTheme.from(displayFamily:)` and
  `LacquerThemeData.from(displayFontFamily:)` set the titles and the amounts in a face of their own.
- `LacquerAppBar.leading`: an app's mark or an avatar before the title, after the back button when there is one.
- A toast stays at least 4 seconds, 10 with an action, whatever `duration` `showLacquerToast` is given, so it can be
  read and its action reached. A press settles within about 150 ms: the release spring is stiffer (1500).
- `LacquerTree`: a leaf's row is a branch's row, its plate (the pointer's, the keys' and the chosen one's) the row's
  whole height at every depth: 40, growing with larger words (62 at twice their size) so they keep room around them.
- `LacquerHost` paints the theme's ground under the app, as `LacquerApp`'s pages do, so a page that paints none under
  a `MaterialApp` reads on Lacquer's ground, not on the window's black.
- `LacquerDialog`: its `content` takes the room the title and the actions leave in the window, so a long one in a
  `SingleChildScrollView` scrolls inside the panel instead of running past the window. A vertical
  `LacquerRadioGroup` and a `LacquerStepProgress` are as tall as their rows, so a dialog or a sheet holding one
  keeps to them instead of filling the window (a test holds nine such parts to it).

### Moving from 0.2

1. Raise the constraint to `lacquer_ui: ^0.3.0`.
2. Wrap a switch or checkbox row's words in a `Text`:

   ```dart
   // 0.2
   LacquerSwitchListTile(title: 'Remind me', subtitle: 'Each evening', value: on, onChanged: setOn)
   // 0.3
   LacquerSwitchListTile(title: const Text('Remind me'), subtitle: const Text('Each evening'), value: on, onChanged: setOn)
   ```

3. Give each `LacquerFileDrop` its `chooseLabel` (`'Choose a file'` was the default); `dart analyze` points at each.
4. An import of `package:flutter/services.dart` kept only for `TextInputType`, `TextInputAction` or
   `TextCapitalization` beside `lacquer_ui.dart` is now unnecessary (`unnecessary_import`): remove it.
5. An `IconData` passed as an `icon` becomes an `Icon`: `icon: Icons.home` is `icon: const Icon(Icons.home)`;
   `LacquerTree(iconOf: (n) => n.icon)` returns `Icon(n.icon)`.
6. `LacquerTagTone.x` and `LacquerBannerTone.x` are `LacquerTone.x`.
7. `LacquerSegmentedButton(selected: v)` is `value: v`; `LacquerRangeSlider(semanticFormatterCallback: f)` is
   `valueText: f`; `LacquerOtpField(isError: e)` is `error: e`; drop `LacquerPanel(crown:)`.
8. A lacquer other than Laque noire:

   ```dart
   // 0.2
   LacquerThemeData.preset('celadon', Brightness.light)
   // 0.3: the colours of your own lacquer (the docs site lists the five as palettes)
   LacquerThemeData.from(brightness: Brightness.light, ground: celadonGround, metal: celadonBrass, lacquer: celadonRed)
   ```

   `LacquerColors.from(base: 'x', metal: m)` is `LacquerColors.from(ground: …, metal: m)`; `LacquerThemeData.palettes`
   is the app's own list, `LacquerThemeData.defaultPalette` first.
9. A `MaterialApp` round `LacquerHost` can become `LacquerApp` (optional: `LacquerHost` still works under any app).
10. `isNight` is `brightness == Brightness.dark`; `lacquerContrast(a, b)` is `RawPalette.contrastRatio(a, b)`;
    `showLacquerSheet(...)` is `showLacquerBottomSheet(...)` (or `showLacquerSideSheet` for a sheet at the side).
11. In a part copied out of the package, add the look's prefix to the parts library's helpers (`Plate` is
    `LacquerPlate`, `paintBrass` is `lacquerPaintBrass`); `dart analyze` names each. A `switch` over `LacquerFrame`
    without a default takes the four new frames.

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
