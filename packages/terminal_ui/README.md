# terminal_ui

Terminal is a design system for Flutter drawn the way a well-made terminal program draws itself, on a character grid:
box-drawn panes with their titles cut into the top line, bracketed buttons, the chosen row in inverse video, the
cursor as the keyboard's focus and the key beside every action, across navigation, forms, lists, overlays and charts,
by day and by night.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/terminal_ui/screenshots/desktop_light.webp" width="72.7%" alt="Terminal on a 1024 × 768 desktop by day: numbered places down the left, the book list in a box-drawn pane beside the open book's form, bracketed buttons.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/terminal_ui/screenshots/phone_light.webp" width="25.2%" alt="Terminal on a 375 × 812 phone by day: the book list in a box-drawn pane on paper, above a window list.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/terminal_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Terminal on a 1024 × 768 desktop by night: the same panes, list and form in light ink on a dark screen.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/terminal_ui/screenshots/phone_dark.webp" width="25.2%" alt="Terminal on a 375 × 812 phone by night: the book list and the window list on a dark screen.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=terminal) · [API
reference](https://pub.dev/documentation/terminal_ui/latest/)

## Install

```sh
flutter pub add terminal_ui
```

## A first app

```dart
import 'package:terminal_ui/terminal_ui.dart';

void main() => runApp(
  const TermApp(
    home: TermScreen(
      title: 'books',
      body: TermListTile(title: Text('stoner')),
    ),
  ),
);
```

`TermApp` is the whole app: Terminal's theme by day and by night, its screen change, its words and each language's
reading direction, with no other import. On Flutter 3.50 or later a new project's `lib/main.dart` imports material_ui
and builds a `MaterialApp`; replace it with this.

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own screen on a phone, a form that checks its answers and takes a
date, a y/N question answered, and settings with Terminal's palette and Shelf's own. `example/lib/gallery.dart` (`flutter run -t
lib/gallery.dart`) opens slipway, a made-up deploy console built only from these widgets, and every part on a page of
its own.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | `TermApp` (`.router`), `TermHost`, `TermScaffold` (`.branches`), `TermScreen`, `TermTopBar`, `TermStatusLine`, `TermNavigationBar`, `TermNavigationRail`, `TermSideBar`, `TermTabBar`, `TermMenuBar`, `TermPageRoute`, `TermBreadcrumb`, `TermPagination`, `TermPageDots`, `TermSteps` |
| Forms | `TermButton` (`.filled`), `TermIconButton`, `TermButtonGroup`, `TermSplitButton`, `TermLink`, `TermKey`, `TermTextField` (`lines:` for a text area), `TermPasswordField`, `TermOtpField`, `TermNumberField`, `TermSelect`, `TermCombobox`, `TermTagInput`, `TermFileField`, `TermColorPicker`, `TermCheckbox`, `TermRadio`, `TermSwitch`, `TermToggleGroup`, `TermChip`, `TermSlider`, `TermRangeSlider`, `TermRating`, `TermDatePicker`, `TermDateRangePicker`, `TermCalendar`, `TermTimeField` |
| Lists and data | `TermPane` (`.list`), `TermListTile`, `TermSectionHeader`, `TermDescriptionList`, `TermDisclosure`, `TermTree`, `TermReorderableList`, `TermPullToRefresh`, `TermDivider`, `TermSplitView`, `TermPaneScope`, `TermWholeLines`, `TermScrollArea`, `TermTable`, `TermDataTable`, `TermTimeline`, `TermAvatar`, `TermAvatarGroup`, `TermMedia`, `TermGrid` |
| Overlays | `TermDialog` (`showTermDialog`), `TermConfirmDialog` (`showTermConfirmDialog`), `TermSheet` (`showTermSheet`), `TermSideSheet` (`showTermSideSheet`), `TermActionSheet` (`showTermActionSheet`), `TermCommandPalette` (`showTermCommandPalette`), `TermPopover`, `TermHoverCard`, `TermMenu`, `TermContextMenu`, `TermTooltip` |
| Feedback | `TermToaster`, `TermToast` (`showTermToast`), `TermBanner`, `TermEmptyState`, `TermStatusView`, `TermTag`, `TermBadge`, `TermSpinner`, `TermSkeleton`, `TermCaret`, `TermMeter`, `TermProgressBar` |
| Charts | `TermLineChart`, `TermAreaChart`, `TermBarChart`, `TermSparkline` |

The painters, faces and springs the parts are drawn with (box frames, brackets, the block cursor) are in
`package:terminal_ui/terminal_parts.dart`, for a part of your own or one copied out and changed.

## Colour

Terminal ships one palette, its own: `TermThemeData.dark()`, the night screen with a cyan accent, and
`TermThemeData.light()`, paper. They are what `TermApp` and `TermHost` show by night and by day, and
`TermThemeData.defaultPalette` names them for a picker as a `RawNamedPalette` (an `id` to store, a `label` to show
and `swatchesFor(brightness)`, its accent and its screen).

- **Your own palette.** Give `TermApp(palette:)` a `RawNamedPalette` of your own, such as `const RawNamedPalette(id:
  'forest', label: 'forest', swatches: [Color(0xFF1F6B3A), Color(0xFFF6F3EB)], darkSwatches: [Color(0xFF8BD6A4),
  Color(0xFF0E1013)])`, and its first swatch is the accent on Terminal's screens by day and by night
  (`TermThemeData.fromPalette`), stepped until it reads at 4.5:1. For a screen of your own, `TermThemeData.from` takes
  a `TermPalette` (the sixteen colours, which `TermAnsi` names) and an accent, and `TermApp(theme:, darkTheme:)` takes
  the two themes.
- **A picker.** `TermPaletteSwatch(palette: palette)` draws a palette as a settings choice shows it: a three-cell
  screen in the palette's ground, its accent as the cursor's block, edged in the row's ink so it stands apart by day
  and by night. The example's settings offer Terminal's palette and Shelf's own, the swatch after each name as a
  `TermRadio`'s `trailing`.
- **Checking it.** ui_core_test checks a palette as the package's tests check the default: `DesignContrastCheck` reads
  a screen's drawn words against their ground (4.5:1 for words, 3:1 for icons and edges), and `DesignToneCheck` holds
  the status tones apart by day and by night.
- **Ready-made palettes.** The [docs](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal/)
  show more palettes (a navy harbor, a plum dusk, one-ink mono, phosphor and amber) as code to copy.

## Make it yours

- **Light and dark.** `TermApp(brightness:)` (or `TermHost`'s) left null follows the device; `Brightness.light` (paper) or
  `Brightness.dark` (night) pins it. A change of brightness or palette blends across in 200 ms, a cut under Reduce
  Motion.
- **Your own colours.** `TermThemeData.dark(accent:)` or `.light(accent:)` takes your brand's colour; one that reads
  under 4.5:1 on the background or a surface is stepped lighter (or darker, on paper) in its own hue until it does.
  `TermPalette` holds the sixteen colours, `TermAnsi` names them.
- **The grid.** Every width is whole cells and every height whole lines: a 15 px face on a 9 by 24 cell. The text
  scale grows the grid, so at 200% a cell is twice the size and the lattice still holds. `TermThemeData` takes a
  `face` (a `TermFace`: a monospace face and its advance together) and a `stroke` (box drawing's light or heavy line).
- **Corners.** A frame's corners are box-drawing cells, so there is no radius to set (ui_core's `cornerFreedom:
  fixed`). `TermThemeData(corners:)` picks which cells: `TermCorners.square` (`┌ ┐ └ ┘`, Terminal's own) or
  `TermCorners.rounded` (`╭ ╮ ╰ ╯`, arcs half a cell across); either turns on a cell's middle, so every frame keeps
  its cells.
- **One part, or one subtree.** Every part takes a `style:` (a `TermStyle`) over its slot in `TermThemeData`, one slot
  a part and one a kind of button (`filledButtonStyle`). A style sets colours, and a weight on parts with words of
  their own; sizes stay whole cells and lines, so a style can't take the look off its grid. `TermTheme` gives a
  subtree the theme alone (no toasts, no screen, no blend), and `AnimatedTermTheme` animates a change. A `TermTheme`
  of the other brightness from the one around it (a night pane on a paper page) paints its own background under its
  subtree, so its words read; that ground is a box, so put such a `TermTheme` inside an `Expanded`, not around one.
- **Hover.** The pointer over a part changes nothing by default: a terminal has no hover, and the cursor already says
  what presses; only the lit row of an open menu or select follows it. Every style still sees `WidgetState.hovered`,
  so a style's `fill` gives a hover where an app wants one.
- **Parts of your own.** The painters and faces the parts are drawn with (`TermFramePainter`, `TermBracketFace`,
  `TermCellFace`, `TermMenuRow`, `TermSpring` and more) are public, for a part of your own in the look.

## Good to know

- **Imports.** `package:terminal_ui/terminal_ui.dart` holds every part and re-exports ui_core (`RawNamedPalette`,
  `RawPalette`, `RawWidgetsLocalizations`, the `Raw*` parts), Flutter's widgets (`package:flutter/widgets.dart`) and
  the text input types Material's text field carries (`TextInputType`, `TextInputAction`, `TextCapitalization`,
  `SmartDashesType`, `SmartQuotesType`), so a file of Terminal's parts needs no other import. terminal_ui depends on material_ui and cupertino_ui for
  its text field's copy and paste menu and re-exports neither, so an app on `TermApp` imports neither.
- **Glyphs and words are characters.** Terminal draws its glyphs in its own face (`✓`, `›`, `←`), so no icon
  package is needed, and a part's glyph (`TermIconButton.glyph`, `TermNavigationDestination.glyph`,
  `TermEmptyState.glyph`) is a `String`: any character of the face, or one an app adds with its own face (a
  `TermFace` with a `fallback`), set on whole cells. A frame's title, a button's label and a heading are `String`s
  too, since they are cells cut into a frame's line or set in brackets; where a part holds content rather than
  lettering (a list tile's title and subtitle, a dialog's content, a table's cells, a banner's action) it takes a
  `Widget`, as Material's parts do.
- **The app.** `TermApp` mounts Terminal over the app, as `CupertinoApp` mounts Cupertino: `theme` and `darkTheme`
  (or a `palette`'s by day and by night) in the `brightness` asked for (null follows the device), Terminal's page
  motion for `home`, `routes` and every page pushed by name (screens open with a brief fade and pop with a cut; the
  iOS one keeps the swipe from the leading edge), the toaster `showTermToast` needs, the grid's words as the
  default text style and a scroll that stretches at its end on Android. `TermApp.router` takes a `routerConfig`
  instead. Call `await termLoadFonts()` after `WidgetsFlutterBinding.ensureInitialized()` and before `runApp`, so
  nothing is measured in a fallback face.
- **Under another app.** An app that keeps its `MaterialApp`, `CupertinoApp` or `WidgetsApp` mounts `TermHost` in its
  `builder`, above the navigator: the theme for the brightness in force, the screen behind the app, the toaster, and
  Terminal's page motion for every route a `MaterialApp` pushes. A `WidgetsApp` also takes Terminal's route,
  `pageRouteBuilder: <T>(settings, builder) => TermPageRoute<T>(settings: settings, builder: builder)`.
- **The shell.** `TermScaffold` puts its destinations (`TermNavigationDestination`s, a label and a glyph) in a window
  list along a phone's foot, a rail from 600 wide and the side pane from 1100, with an optional `TermStatusLine` along
  the foot; pass the current one in `selectedIndex` and change it in `onDestinationSelected`. `TermScaffold.branches`
  keeps each destination's screens: a pushed screen stands beside the rail or the side pane while a phone's window
  list steps away, back pops it, and choosing the destination again returns to its first screen; places and side panes
  switch in place, and toasts keep clear of the window list. Arrow keys move between destinations and F6 moves focus
  between them and the screen. `TermScaffold` without `.branches` frames one `body` of your own (an `IndexedStack`, or
  a router's). On Android, Back first dismisses an open menu, list or popover.
- **Screens and rows.** A `TermScreen` is a title line (a `TermTopBar`, with a back key where its route can go back),
  then its body, scrolling, at most `maxCols` cells wide; on a line too short for the title and its path (`subtitle`),
  the title stays and the path gives way. A `TermPane.list` of `TermListTile`s pushes each tile's screen with
  Flutter's own route; `selected` draws the row whose book is open beside the list in inverse video. A row is one line
  from `TermListTile.besideCols` (56) cells wide, its subtitle a column beside the title, and two lines narrower; the
  words at the end take at most half the row, or a line of their own where they and the subtitle don't both fit.
- **Row actions.** A row's `action` (a delete key, a menu) is a control of its own beside it, there on a desktop and a
  phone alike; confirm a delete with a question.
- **Forms.** Terminal's fields don't join a Flutter `Form`: there is no `validator`, no `reset()` and no
  `autovalidateMode`. `TermTextField`, `TermSelect`, `TermDatePicker`, `TermToggleGroup`, `TermSwitch`,
  `TermCheckbox`, `TermRadio` and `TermSlider` each keep their own value from the app's state. Check the answers on
  save, give each problem to its field's `errorText` in words (the frame and the words under it turn the danger ink,
  with a `✗`), move the focus to the first, and after a save clear the controller and put the other answers back
  yourself; to check as the reader types, set `errorText` in `onChanged`. Stand the fields in a `Column` a line apart
  (`spacing: context.termGrid.lineHeight`); every field takes the column's width, so give a desktop's form a column of
  its own (`TermScreen(maxCols: TermScreen.formCols)`, 72 cells). A choice without words of its own (a toggle group, a
  slider) stands in a `TermPane` whose `title` names it, with a `semanticLabel` a screen reader hears.
- **Dates.** A `TermDatePicker` with a null `value` is an optional date; it writes a chosen day `2026-11-14`
  (`termDate`), and its calendar opens under it, the page scrolling the field up first where the month wouldn't fit
  below.
- **Questions and toasts.** `showTermConfirmDialog` asks a y/N question and completes with true for yes, false for no,
  null when dismissed (Escape, the scrim, system back); under 600 wide it stands as a sheet at the foot, where a thumb
  reaches. `showTermToast` says what happened.
- **Never by colour alone.** Every tone has a glyph (`✓ ✗ ! i`), so a palette of one ink still reads. A destructive
  action (a button, a menu's or a sheet's entry, a confirm's yes, `isDestructiveAction`) carries the danger's `✗`
  before its words, since in a palette of one ink the danger's ink is the words'; a screen reader hears the words
  alone.
- **Screen readers.** Box-drawing, braille and block glyphs are painted, not typed, and a screen reader hears what
  they mean (a status's word, a spinner's "loading", a bar's percentage). Inverse selection is announced as selected,
  and shortcuts such as `^K` as "Ctrl+K". The spinners and the caret hold still under Reduce Motion.
- **Keyboard and focus.** The keyboard's focus is the cursor: an accent block over the part, its words and brackets
  cut out of it, hollow on a part already chosen, so chosen, pressed and focused read apart by shape in one ink too. A
  text field shows the caret, its frame's line heavy in the accent; a doubled line is the pane the keys are in. Focus
  shows for the keyboard only, at 3:1 or more over at least a 2 px outline's area on every theme. Tab visits a tab
  bar, a navigation group, a set of radios (Flutter's `RadioGroup`, with ui_core's `RawRadioGroupTraversal` round them)
  and a segmented control once; the arrows move and choose. Dialogs and sheets keep focus inside and return it to the
  opener. The arrows inspect a line or area chart's points, and a rating takes arrow and number keys.
- **Touch and text size.** A control's target is one line under a pointer and two under a finger. The navigation bar
  wraps its labelled destinations where space is tight, and a chosen date range takes extra lines at large text so
  both dates stay visible.
- **Languages and right to left.** `TermApp` brings ui_core's words, dates and digits in 30 languages
  (`RawWidgetsLocalizations`), Terminal's own in English, Arabic and German (`TermLocalizations`) and each language's
  reading direction, with no `flutter_localizations`; give it the languages the app speaks, `supportedLocales:
  TermLocalizations.supportedLocales` for Terminal's three. A text field's copy and paste menu says its words in
  English; for the app's language, add material_ui's `GlobalMaterialLocalizations.delegates` to its
  `localizationsDelegates`. Under a `MaterialApp`, give it
  `localizationsDelegates: [...GlobalMaterialLocalizations.delegates, RawWidgetsLocalizations.delegate,
  TermLocalizations.delegate]`. Terminal's own words (a pager's "next page", a confirmation's `proceed? [y/N]`, a file
  field's `browse`, the palette names) follow the locale even without its delegate; for another language, extend `DefaultTermLocalizations` and list a delegate for it instead. Words an app
  passes are its own. In a right-to-left locale panes, keys, menus and charts read from the right, and Hebrew draws in
  Liberation Mono on the same grid. Figures write the reader's digits and separators: Arabic-Indic in Arabic, `2,5` in
  German.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. terminal_ui depends on ui_core
^1.0.0 and re-exports it with Flutter's widgets, so `RawWidgetsLocalizations`, `RawNamedPalette` and the `Raw*` parts
come with the one import. It depends on material_ui and cupertino_ui for its text field's menu and re-exports
neither.

## Licence and notices

The package uses the BSD 3-Clause License. JetBrains Mono (the words) and Liberation Mono (Hebrew, on the same
advance) use the SIL Open Font License 1.1. Full notices are in `THIRD_PARTY_NOTICES/`, and the faces' licences in
`assets/fonts/LICENSES/`.
