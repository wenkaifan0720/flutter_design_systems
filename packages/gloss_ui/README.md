# gloss_ui

Gloss is a skeuomorphic design system for Flutter: glossy buttons, recessed panels and sunken fields on glazed
off-white porcelain, across navigation, forms, lists, overlays and charts, in Gloss's own jade or your colour, by day
and by night.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/gloss_ui/screenshots/desktop_light.webp" width="72.7%" alt="Gloss on a 1024 × 768 desktop by day: the book list in a recessed panel beside the open book's form, and the sidebar with its glossy Add a book button.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/gloss_ui/screenshots/phone_light.webp" width="25.2%" alt="Gloss on a 375 × 812 phone by day: the book list in a recessed panel with status tags, above the bottom bar and its round add button.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/gloss_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Gloss on a 1024 × 768 desktop by night: the same list and form in the dark theme, designed rather than inverted.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/gloss_ui/screenshots/phone_dark.webp" width="25.2%" alt="Gloss on a 375 × 812 phone by night: the book list and the bottom bar in the dark theme.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=gloss) · [API
reference](https://pub.dev/documentation/gloss_ui/latest/)

## Install

```sh
flutter pub add gloss_ui lucide_icons_flutter
```

## A first app

```dart
import 'package:gloss_ui/gloss_ui.dart';

void main() => runApp(
  const GlossApp(
    home: GlossScreen(
      topBar: GlossTopBar(title: Text('Books'), large: true),
      body: GlossWell(children: [GlossListTile(title: Text('Middlemarch'))]),
    ),
  ),
);
```

In the example, `lib/main.dart` is Shelf, the reading list in the pictures, and `lib/gallery.dart` is Simmer, a week
of dinners with every part on its page.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | app, adaptive shell with a main action key, screen, top bar (large and sliver), tabs, navigation bar, rail and sidebar, breadcrumb, pagination, page dots, steps, menu bar, command palette |
| Forms | buttons, icon and split buttons, button groups, toggles, links, text, password, search and number fields, one-time code, tag input, selects, combobox, radios, checkboxes, switches, segmented buttons, chips, sliders, stepper, rating, colour picker, file drop, date, time and wheel pickers, calendar, checkbox group, date-time picker, ruler picker, dial picker |
| Lists and data | recessed wells, list tiles, section headers, swipe rows, reorderable lists, tree, description list, tables, disclosure, carousel, split view, cards, avatars, media, accordion, message bubble |
| Overlays | dialogs, bottom, side and action sheets, menus, popovers, hover cards, tooltips, tour |
| Feedback | toasts, tags, badges, banners, skeletons, spinners, progress bars, meters, timeline |
| Charts | line, area, bar and pie charts, sparklines, heatmap, gauge, stat |

## Colour

Jade is the default: a deep green gel on porcelain by day and the same objects in low light by night
(`GlossThemeData.light()`, `.dark()` or `.jade(brightness)`). `GlossThemeData.from(gel:, finish:, brightness:)`
builds a whole theme from your gel colour, which the middle of a filled key shows exactly; `finish` tints the
porcelain. Success stays green in every theme, so it never reads as the gel.

```dart
GlossApp(
  theme: GlossThemeData.from(gel: const Color(0xFF7A3E8E)),
  darkTheme: GlossThemeData.from(
    gel: const Color(0xFF7A3E8E),
    brightness: Brightness.dark,
  ),
  home: const GlossScreen(body: Text('Shelf')),
)
```

A palette picker is a `GlossRadioGroup<RawNamedPalette>` with `trailingOf: (palette) => GlossPaletteSwatch(palette)`,
as the example's settings do. The [docs site](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/gloss/)
has five more gels to copy: sapphire, amethyst, amber, rose and teal.

## Make it yours

Each of these is a theme value, set with `copyWith`.

- **The material.** `glaze` (`GlossGlaze.glossy`, `candy`, `satin` or `matte`), `pageTexture` (plain, brushed,
  linen, pinstripes, or an image through `GlossPageTexture.decoration`) and `wellDepth`.
- **Size and corners.** `controlHeight`, and `shapeScheme`'s corners (`corners.scaled(...)`).
- **Type and icons.** `typeface` takes a ui_core `RawTypeface` with its cap height; `glyphs` maps ui_core's
  `RawGlyph` roles to your own icons.
- **Motion.** `GlossMotion.none` settles every control at once; dialogs, sheets and toasts follow the platform's
  reduced motion.
- **One part.** Every part takes a `style` (`GlossButton.styleFrom(...)`, `GlossCheckbox.styleFrom(...)`), read
  before its part theme (`buttonStyle`, `checkboxStyle`, `textFieldStyle`) and then Gloss's default.
- **Editions.** `example/lib/presets/porcelain.dart` builds five from the public API: Parlour, Toybox, Instrument,
  Tidepool and Matte.
- **Copying a part.** Copy a component into your app, rename it and import `package:gloss_ui/gloss_parts.dart`: it
  exports the drawing helpers and the tables a component reads.

## Good to know

- **The app.** `GlossApp` (and `.router`) is a `WidgetsApp` with Gloss installed: its theme by day and by night,
  the porcelain page, toasts, page motion with iOS's swipe back, and ui_core's words. An app that keeps
  `MaterialApp` or `CupertinoApp` puts `GlossHost` in its `builder:`. Its typefaces come with the package and
  need no setup; a widget test that draws text in them (a golden, say) calls `setUpAll(glossLoadFonts)`. Name
  icons from `package:lucide_icons_flutter/lucide_icons.dart`.
- **Pointer and keyboard, said in light.** A pointer over a part lights its glaze a little from the foot and
  catches a soft reflection; while the keyboard holds it the light is stronger and climbs the face, and the
  reflection is sharp. A pale part lights in the focus colour and a gel in its own; a part with no face of its own
  (a plain icon, a place in the bar, a row's grip) lights the surface under it. Held down, a key travels and a flat
  part sinks into its surface. No ring stands round anything.
- **The shell.** `GlossAppShell` puts its destinations in a bottom bar on a phone, a rail from 600 wide and a sidebar
  from 1024; `branches` keeps a navigator for each, and `GlossAppShell.router` takes go_router's
  `StatefulShellRoute`. The main action is a `GlossActKey`.
- **Pages and rows.** A `GlossScreen` is a top bar, a body up to 1080 wide and a `footer`; rows stand in a
  `GlossWell`. `GlossListTile` shows a chevron when it has `onTap` and no `trailing`. Give a row's actions a
  trailing `GlossMenu` and, for touch, a `GlossSwipeRow` with the same actions: a pointer can't see that a row
  slides.
- **Forms.** `GlossTextFormField` is a Flutter `FormField` in a `Form` (`GlossForm`). Selects, date pickers,
  switches, checkboxes, radio groups, segmented buttons and sliders keep their own `value` and `onChanged`: check
  them on save. `GlossDatePicker` and `GlossFormat.mediumDate` write dates in the reader's language.
- **Dialogs and toasts.** `showGlossDialog` completes with what its `GlossDialogAction` pops;
  `showGlossToast(context, message, actionLabel:, onAction:)` offers an undo.
- **Accessibility.** Name a control that draws no words with `semanticLabel`, an icon button with `tooltip`.
  Tab and the arrow keys reach every control, F6 moves between the navigation and the page. Controls take at least
  40 by 40 for touch; `RawTapTargetScope` raises it. Gloss follows the text scale; for an in-app setting, put a
  `MediaQuery` text scaler in `GlossApp(builder:)`.
- **Languages.** Set `supportedLocales: RawWidgetsLocalizations.supportedLocales` for ui_core's 30 languages, Arabic
  and Hebrew right to left; the light and its shadows mirror too.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core ^3.5.0 and
lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Plus Jakarta Sans uses the SIL Open Font License 1.1. Lucide icons use the
ISC and MIT licenses. Full notices are in `THIRD_PARTY_NOTICES/`.
