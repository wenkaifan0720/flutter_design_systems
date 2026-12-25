# civic_ui

Civic is a design system for Flutter in the manner of public services: one thing per page, large type, a heavy yellow
focus, errors said in words and answers checked before they are sent, across a full set of navigation, questions,
lists, messages and charts, by day and by night, in Civic's blue or the app's own colour.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/civic_ui/screenshots/desktop_light.webp" width="72.7%" alt="Civic on a 1024 × 768 desktop by day: side navigation, the book list with each status tag at the end of its row, beside the open book's form in large type.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/civic_ui/screenshots/phone_light.webp" width="25.2%" alt="Civic on a 375 × 812 phone by day: the book list in large type, each status tag under its title, above the bar of destinations.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/civic_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Civic on a 1024 × 768 desktop by night: the same list and form on a dark page, the fields' edges drawn light.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/civic_ui/screenshots/phone_dark.webp" width="25.2%" alt="Civic on a 375 × 812 phone by night: the book list and the bar of destinations on a dark page.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=civic) · [API
reference](https://pub.dev/documentation/civic_ui/latest/)

## Install

```sh
flutter pub add civic_ui
```

## A first app

```dart
import 'package:civic_ui/civic_ui.dart';

void main() => runApp(
  const CivicApp(
    home: CivicScreen(
      topBar: CivicTopBar(title: Text('Books')),
      body: CivicListGroup(children: [CivicListRow(title: Text('Stoner'))]),
    ),
  ),
);
```

`CivicApp` takes `WidgetsApp`'s parameters (`home`, `routes`, `CivicApp.router` for a router, `locale`, `builder` and
the rest, as `CupertinoApp` does) and Civic's own: `theme`, `darkTheme`, `palette` and `brightness` (null follows the
device).

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own page on a phone, a form that checks its answers on save and takes
a date, a dialog answered, and settings with Civic's palette and two of the app's own.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | app, host, app shell, screen, top bar, page heading, navigation bar, side navigation, scaffold, page body, page route, tab bar, breadcrumbs, back link, pagination, step indicator, toolbar and more |
| Forms | button, icon button, button group, split button, link, action bar, text field, text area, number field, password field, search field, code field, amount, select, combobox, multi select, checkbox group, date-time picker, ruler picker, dial picker and more |
| Lists and data | list group, list row, swipe actions, reorderable list, summary list, summary card, table, tree, timeline, key figure, card, grid, accordion, details, section break, scroll area, message bubble and more |
| Overlays | dialog, menu, popover, tooltip, tour |
| Feedback | error summary, notification banner, confirmation panel, inset, warning, toast, empty state, tag, badge, meter, progress bar, spinner, skeleton |
| Charts | bar chart, line chart, area chart, pie chart, sparkline, heatmap, gauge |

## Colour

Civic ships one palette, its own, by day and by night: a deep public-service blue for action on white cards over a
cool blue-grey page (`CivicThemeData.light()` and `.dark()`).

- **Your service's colour.** `CivicThemeData.from(action:, brightness:)` builds Civic round your action colour
  (buttons, links, marks), with `danger:`, `success:` and `focus:` for the colours that carry a meaning.
- **A palette menu.** `CivicThemeData.defaultPalette` is Civic's own as a `RawNamedPalette` (an `id` to store, a
  `label` to show, `swatchesFor(brightness)`).

```dart
final app = CivicApp(
  theme: CivicThemeData.from(
    action: const Color(0xFF00586A),
    brightness: Brightness.light,
  ),
  darkTheme: CivicThemeData.from(
    action: const Color(0xFF66C8DA),
    brightness: Brightness.dark,
  ),
  home: const CivicScreen(body: Text('Permits')),
);
```

## Make it yours

- **Light and dark.** `CivicApp(brightness:)` left null follows the device; `Brightness.light` or `Brightness.dark`
  pins it.
- **Density.** `CivicThemeData.density` (a ui_core `RawDensity`).
- **Corners.** `CivicThemeData.shapeScheme` sets the corner steps, each drawn as given: start from
  `CivicThemeData.defaultShapeScheme`, Civic's own (2, 4, 8, 12 and 16). Fields and checkboxes are square on Civic's own
  corners; past a small step of 4 they round too, from 8 as much as a button.
- **The look's signature.** On `CivicThemeData`: `edge` (`CivicEdge`: how deep a button's solid edge stands, in which
  colour and whether a press sinks onto it; `CivicEdge.flat` for none), `fieldSide` (a field's edge, Civic's 2 wide:
  its width draws every field's, select's and date well's edge), `noticeRule` (the rule a hint, a warning, an inset
  and a field in error stand on, Civic's 4), `underline` (`CivicUnderline`: a link's line at rest and under a pointer,
  its style, and whether it shows always or under a pointer alone), `tabForm` (`CivicTabForm.underlined` or `.boxed`)
  and `tagForm` (`CivicTagForm.tinted` or `.solid`).
- **Typeface.** Civic sets everything in Atkinson Hyperlegible Next (`CivicTextTheme.atkinson`).
- **Glyphs, tap targets, motion, your own tokens.** `CivicThemeData.glyphs` draws the close key, the chevrons, checks,
  sort marks and the tones' marks by role (`RawGlyphs({RawGlyph.close: (context) => ...})` over `CivicGlyphs.roles`,
  Lucide's).
- **One part, or one subtree.** Every part takes a `CivicStyle`, each property resolved per `WidgetState`.
- **Your own content.** Titles, labels, captions, messages and a tab's label are widgets.
- **Presets.** Five from the example, each a style with no colours of its own over a theme in any palette, and its own
  colours by day and by night.

## Good to know

- **Imports.** `package:civic_ui/civic_ui.dart` holds every part and re-exports Flutter's widgets and the ui_core
  types the parts take, so a page needs no other import; name icons from
  `package:lucide_icons_flutter/lucide_icons.dart`. `package:civic_ui/civic_parts.dart` carries what a part is built
  from, for parts of your own.
- **The app and the host.** `CivicApp` is the one mount: `CivicHost` (the theme for the brightness in force, the
  palette, the page, words, the toaster `CivicToast.show` needs), Civic's page change, Civic's square scroll bar on a
  desktop (`CivicScrollBehavior`), ui_core's words and Flutter's widget words in the reader's language. Material or
  Cupertino widgets of your own under it read their own words: give `CivicApp` their localization delegates.
- **The shell.** `CivicAppShell` puts its destinations (`CivicNavigationDestination`s, each an `icon` widget and a
  `label`) along a phone's foot, in a rail from 600 wide and in a side navigation from 1024, with the app's `brand`.
- **Pages and rows.** A pushed page's `CivicTopBar.autoLeading` is its way back (from 1024 wide it hangs in the
  gutter, so the title keeps the column's line).
- **Forms.** Civic's fields are not `FormField`s, and no `Form` reaches them.
- **Keyboard and focus.** The focus is yellow over a dark bar, by day and by night.
- **Touch and motion.** Targets are at least 40 for a finger and 24 for a pointer (ui_core's minimums).
- **Languages and right to left.** Give `CivicApp` `supportedLocales: RawWidgetsLocalizations.supportedLocales`: it
  brings Civic's own words (Back, Close) and its dates' order, month words and digits in ui_core's 30 languages, the
  direction of each, and the words a field's menu reads, so no `flutter_localizations` is needed.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core ^3.7.0,
lucide_icons_flutter and url_launcher.

## Licence and notices

The package uses the BSD 3-Clause License. Atkinson Hyperlegible Next and Mono (Braille Institute of America) and Noto
Sans Arabic (the Noto Project Authors) use the SIL Open Font License 1.1. Lucide icons use the ISC license (with
Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are in `THIRD_PARTY_NOTICES/`. The patterns of
public-service design Civic follows are widely shared; no code, tokens or assets of any design system were taken.
