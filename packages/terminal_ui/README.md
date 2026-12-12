# terminal_ui

Terminal is a design system for Flutter drawn the way a well-made terminal program draws itself, on a character grid:
box-drawn panes with their titles cut into the top line, bracketed buttons, the chosen row in inverse video, the
cursor as the keyboard's focus and the key beside every action, across navigation, forms, lists, overlays and charts,
in light and dark mode.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/terminal_ui/screenshots/desktop_light.webp" width="72.7%" alt="Terminal on a 1024 × 768 desktop in light mode: numbered places down the left, the book list in a box-drawn pane beside the open book's form, bracketed buttons.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/terminal_ui/screenshots/phone_light.webp" width="25.2%" alt="Terminal on a 375 × 812 phone in light mode: the book list in a box-drawn pane on paper, above a window list.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/terminal_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Terminal on a 1024 × 768 desktop in dark mode: the same panes, list and form in light text on a dark screen.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/terminal_ui/screenshots/phone_dark.webp" width="25.2%" alt="Terminal on a 375 × 812 phone in dark mode: the book list and the window list on a dark screen.">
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
      title: Text('books'),
      body: TermListTile(title: Text('stoner')),
    ),
  ),
);
```

`TermApp` is the whole app: Terminal's light and dark themes, its screen change, its labels and each language's
reading direction, with no other import.

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own screen on a phone, a form that checks its answers and takes a
date, a y/N question answered, and settings with Terminal's palette and Shelf's own.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | app, host, scaffold, screen, top bar, status line, navigation bar, navigation rail, side bar, tab bar, menu bar, page route, breadcrumb, pagination, page dots, steps, toolbar |
| Forms | button, icon button, button group, split button, link, key, text field, lines:, password field, otp field, number field, select, combobox, tag input, file field, color picker, checkbox group, date-time picker, ruler picker, dial picker and more |
| Lists and data | pane, list tile, section header, description list, disclosure, tree, reorderable list, pull to refresh, divider, split view, pane scope, whole lines, scroll area, table, data table, timeline, accordion, message bubble and more |
| Overlays | dialog, confirm dialog, sheet, side sheet, action sheet, command palette, popover, hover card, menu, context menu, tooltip, tour |
| Feedback | toaster, toast, banner, empty state, status view, tag, badge, spinner, skeleton, caret, meter, progress bar |
| Charts | line chart, area chart, bar chart, sparkline, scatter chart, heatmap, gauge, stat |

## Colour

Terminal ships one palette, its own: `TermThemeData.dark()`, the night screen with a cyan accent, and
`TermThemeData.light()`, paper.

- **Your own palette.** Give `TermApp(palette:)` a `RawNamedPalette` of your own, such as `const RawNamedPalette(id:
  'forest', label: 'forest', swatches: [Color(0xFF1F6B3A), Color(0xFFF6F3EB)], darkSwatches: [Color(0xFF8BD6A4),
  Color(0xFF0E1013)])`, and its first swatch is the accent on Terminal's screens in light and dark mode
  (`TermThemeData.fromPalette`), as given.
- **A picker.** `TermPaletteSwatch(palette: palette)` draws a palette as a settings choice shows it.

## Make it yours

- **Light and dark.** `TermApp(brightness:)` (or `TermHost`'s) left null follows the device; `Brightness.light`
  (paper) or `Brightness.dark` (night) pins it.
- **Your own colours.** `TermThemeData.dark(accent:)` or `.light(accent:)` takes your brand's colour, drawn as given.
- **The grid.** Every width is whole cells and every height whole lines: a 15 px font on a 9 by 24 cell.
- **Frames and corners.** A frame's corners are box-drawing cells, so there is no radius to set (ui_core's
  `cornerFreedom: fixed`).
- **The look's signature.** On `TermThemeData`: `brackets` (`TermBracketSet`: square, round, angle or none, for
  buttons and toggle bands, checks, radios, chips, switches and a control's cells), `cursor` (`TermCursor`: a block, a
  bar, an underline or an outline, blinking or steady), `spinner` (`TermSpinnerFrames.braille`, `.dots`, `.line` or
  `.pulse`), `bars` (`TermBarGlyphs.blocks`, `.shades`, `.ascii`, `.braille`, `.dots` or your own full and empty
  cells) and `crt` (`TermCrt`: a tube's glow, scanlines, tint and shaded corners; `.off` is Terminal's own, `.subtle`
  keeps the app's colours, `.phosphor` and `.amber` tint the screen).
- **One part, or every part.** Every part takes a `style:` (a `TermStyle`) over its part theme in `TermThemeData`, one
  a part and one a kind of button (`filledButtonStyle`), over Terminal's own drawing.
- **Parts of your own.** The painters the parts are drawn with (`TermFramePainter`, `TermBracketFace`, `TermCellFace`,
  `TermMenuRow`, `TermSpring` and more) are public, for a part of your own in the look.
- **Presets.** Five in the example (`example/lib/presets/`), each a style with no colours of its own over a theme in
  any palette, and its own colours in light and dark mode.

## Good to know

- **Imports.** `package:terminal_ui/terminal_ui.dart` holds every part and re-exports Flutter's widgets and the
  ui_core types the parts take, so a page needs no other import. `package:terminal_ui/terminal_parts.dart` carries
  what a part is built from, for parts of your own.
- **Glyphs and text are characters.** Terminal draws its glyphs in its own font (`✓`, `›`, `←`), so no icon package
  is needed, and a part's glyph (`TermIconButton.glyph`, `TermNavigationDestination.glyph`, `TermEmptyState.glyph`) is
  a `String`.
- **The app.** `TermApp` mounts Terminal over the app, as `CupertinoApp` mounts Cupertino.
- **Under another app.** An app that keeps its `MaterialApp`, `CupertinoApp` or `WidgetsApp` mounts `TermHost` in its
  `builder`, above the navigator.
- **The shell.** `TermScaffold` puts its destinations (`TermNavigationDestination`s, a label and a glyph) in a window
  list along a phone's foot, a rail from 600 wide and the side pane from 1100, with an optional `TermStatusLine` along
  the foot.
- **Screens and rows.** A `TermScreen` is a title line (a `TermTopBar`, with a back key where its route can go back),
  then its body, scrolling, at most `maxCols` cells wide.
- **Forms.** Terminal's fields don't join a Flutter `Form`: there is no `validator`, no `reset()` and no
  `autovalidateMode`.
- **Questions and toasts.** `showTermConfirmDialog` asks a y/N question and completes with true for yes, false for no,
  null when dismissed (Escape, the scrim, system back).
- **Never by colour alone.** Every tone has a glyph (`✓ ✗ ! i`), so a palette of one colour still reads.
- **Keyboard and focus.** The keyboard's focus is the cursor: an accent block over the part, its text and brackets
  cut out of it, hollow on a part already chosen, so chosen, pressed and focused read apart by shape in one colour
  too. The pointer's mark is the accent on a part's brackets or words, never on its ground; a press is inverse
  video, and a choice switches to it in one frame.
- **Touch and text size.** A control's target is one line under a pointer and two under a finger.
- **Languages and right to left.** `TermApp` brings ui_core's labels, dates and digits in 30 languages
  (`RawWidgetsLocalizations`), Terminal's own in English, Arabic and German (`TermLocalizations`) and each language's
  reading direction, with no `flutter_localizations`; give it the languages the app speaks, `supportedLocales:
  TermLocalizations.supportedLocales` for Terminal's three.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core
^3.5.0. An app with Material or Cupertino widgets of its own gives their words itself, as the 5.0.0 changelog
shows.

## Licence and notices

The package uses the BSD 3-Clause License. JetBrains Mono (the text) and Liberation Mono (Hebrew, on the same
advance) use the SIL Open Font License 1.1. Full notices are in `THIRD_PARTY_NOTICES/`, and the fonts' licences in
`assets/fonts/LICENSES/`.
