# neumorphism_ui

Neumorphism is a design system for Flutter that moulds every part from one background colour, raised or pressed in by
paired light and shadow, with one accent colour for what is live, across a full set of navigation, forms, lists,
overlays, dials and charts, in light and dark mode in its own palette or yours.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/neumorphism_ui/screenshots/desktop_light.webp" width="72.7%" alt="Neumorphism on a 1024 × 768 desktop in light mode: a sidebar, the book list on a raised panel beside the open book's form, pressed-in fields, a blue Save.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/neumorphism_ui/screenshots/phone_light.webp" width="25.2%" alt="Neumorphism on a 375 × 812 phone in light mode: the book list with monograms and status pills, above a raised tab bar.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/neumorphism_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Neumorphism on a 1024 × 768 desktop in dark mode: the same list and form moulded from blue-slate, a cobalt Save.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/neumorphism_ui/screenshots/phone_dark.webp" width="25.2%" alt="Neumorphism on a 375 × 812 phone in dark mode: the book list and the tab bar moulded from blue-slate.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/neumorphism/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=neumorphism) · [API
reference](https://pub.dev/documentation/neumorphism_ui/latest/)

## Install

```sh
flutter pub add neumorphism_ui
```

## A first app

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

void main() => runApp(
  const NeumorphicApp(
    title: 'Books',
    home: NeumorphicScaffold(
      topBar: NeumorphicAppBar(title: Text('Books')),
      body: NeumorphicListTile(
        title: Text('Stoner'),
        subtitle: Text('John Williams'),
      ),
    ),
  ),
);
```

On Flutter 3.50 or later a new project's `main.dart` imports material_ui: replace it with this one.

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own page on a phone, a form that checks itself and takes a date, a
dialog answered, and settings with Neumorphism's palette and Shelf's own.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | host, app shell, brand row, scaffold, app bar, navigation bar, navigation rail, navigation drawer, sections, tab bar, breadcrumb, pagination, step progress, shell, rail set, rail link, toolbar and more |
| Forms | button, icon button, round button, button group, split button, link, form field, text field, text form field, text area, password field, search field, number field, input otp, select, select field, checkbox group, date-time picker, ruler picker and more |
| Lists and data | list section, list tile, description list, reorderable list view, tree view, table, data table, card, well, slab, avatar, avatar group, monogram, media, dial, knob, accordion, message bubble and more |
| Overlays | dialog, bottom sheet, action sheet, menu, popover, hover card, tooltip, context menu, sheet, menu bar, command, tour |
| Feedback | status, tag, badge, banner, empty state, error state, loading state, skeleton, linear progress indicator, circular progress indicator, meter, snack bar, toaster, status view, success state, nudge and more |
| Charts | line chart, area chart, bar chart, pie chart, sparkline, chart, legend, column bars, two way bars, step line, share bars, scatter chart, heatmap, gauge, stat, stat tile |
| Text and headings | text, page head, section header, sub head, eyebrow, label, wall set |
| Signature parts | span dial, mini dial, knob row, hero band, relief, day tray, month, push group, note, icon well, shape mark, brand mark |
| Surfaces and layout | surface, tap, animated neumorphic shape, row |
| Theme | theme data, theme, animated neumorphic theme, style, density, typeface, rounded border, glyphs |

## Colour

Neumorphism ships one palette, Porcelain, designed in light and dark mode: ultramarine on a cool porcelain wall, lit to a
clear cobalt on a blue-slate wall in dark mode.

```dart
NeumorphicApp(
  theme: NeumorphicThemeData.from(
    background: const Color(0xFFE3E9E3),
    pigment: const Color(0xFF14694F),
  ),
  darkTheme: NeumorphicThemeData.from(
    background: const Color(0xFFE3E9E3),
    pigment: const Color(0xFF14694F),
    brightness: Brightness.dark,
  ),
  home: const NeumorphicScaffold(
    topBar: NeumorphicAppBar(title: Text('Shelf')),
    body: NeumorphicListTile(title: Text('Middlemarch')),
  ),
)
```

## Make it yours

Every part is yours to restyle, the way Material's are: give the theme a style for a kind of part, or give one part
its own `style:`.

- **Presets.** Five presets show how far the look goes, each its own structure and its own colours in light and dark mode,
  as code to copy into your app from `example/lib/presets/neumorphic_presets.dart`.
- **A style for every part, on the theme.** `NeumorphicThemeData` has a style for every kind of part (`buttonStyle`,
  `textFieldStyle`, `checkboxStyle`, `switchStyle`, `chipStyle`, `appBarStyle`, `listTileStyle` and more, 54 in all).
- **One part's own style.** A widget's `style:` (`NeumorphicStyle`) wins over the theme's, property by property, each
  by state.
- **The relief.** `NeumorphicThemeData.relief` (`NeumorphicReliefStyle`) sets how every surface takes the light.
- **Light and dark.** `NeumorphicApp(brightness:)` (and `NeumorphicHost`'s) left null follows the platform;
  `Brightness.light` or `Brightness.dark` pins it.
- **Your settings over a theme.** `NeumorphicApp(density:, shapeScheme:)` (and `NeumorphicHost`'s) stand over its
  themes in light and dark mode, so an app's palette and a depth from its settings go together.
- **Type.** A theme's `typeface` (`NeumorphicTypeface`) sets other typefaces, `NeumorphicTypeface.app` uses fonts your
  app supplies, and its `fallback` typefaces reach every text style for a script Manrope lacks.
- **Density.** The platform's by default: compact with a pointer, standard on touch.
- **Corners and depth.** `shapeScheme` takes any corners and depth, drawn as given.
- **Text and icons.** A part's label, title and message are widgets.
- **Copying a part.** To change a part beyond its style, copy its file from `lib/src/neumorphism/`, rename it and
  import `package:neumorphism_ui/neumorphism_parts.dart` in place of its sibling imports.

## Surfaces

Every surface tells the parts inside it what it is: `NeumorphicHolder.maybeOf(context)` gives what it draws (`drawn`:
raised, sunken or flush, and how deep), its outline (`shape`), its inset (`padding`) and its rim. A part moulds
itself from what holds it: a part on a part is a step, a well in a well its floor, a card on a card a part with no
second shadow. That is a choice, `NeumorphicMerge`: `separate` moulds a surface on its own, as on the wall, so a well
in a well stays a second well. Choose it on a surface (`merge:` on `NeumorphicSlab`, `NeumorphicWell`,
`NeumorphicCard`, `NeumorphicSurface`), for a subtree or one part (`NeumorphicMergeScope`), or by level in the theme.
An app's own container wraps its content in a `NeumorphicHolder`, and the look's parts inside stand in it as in the
look's own:

```dart
NeumorphicThemeData.porcelain().copyWith(
  merges: const NeumorphicMerges(
    byLevel: {NeumorphicSurfaceLevel.well: NeumorphicMerge.separate},
  ),
);

NeumorphicHolder(
  drawn: NeumorphicDraw.well,
  shape: NeumorphicTheme.of(context).shapes.corner(18),
  padding: const EdgeInsets.all(14),
  child: content,
)
```

## Good to know

- **Imports.** `package:neumorphism_ui/neumorphism_ui.dart` holds every part and re-exports Flutter's widgets and the
  ui_core types the parts take, so a page needs no other import; name icons from
  `package:lucide_icons_flutter/lucide_icons.dart`. `package:neumorphism_ui/neumorphism_parts.dart` carries what a
  part is built from, for parts of your own.
- **The app.** `NeumorphicApp` is the app, as `CupertinoApp` is Cupertino's.
- **On another app widget.** An app on `MaterialApp`, `CupertinoApp` or `WidgetsApp` mounts the look in its `builder:`
  with `NeumorphicHost(child: child!)`.
- **The shell.** `NeumorphicAppShell` puts the app's destinations (`NeumorphicDestination`s: a label and an icon) in a
  raised tab bar at a phone's foot and in a sidebar down the start from 1024 wide, the current one pressed in.
- **Pages and rows.** A `NeumorphicScaffold` is a bar, a body and a `footer` for the page's actions, held to
  `maxWidth` (1264 by default) on a wide window.
- **Forms.** `NeumorphicTextFormField` is a Flutter `FormField`: in a `Form`, its `validator` and `onSaved` take part
  in `validate()`, `save()` and `reset()`, and its error shows under it in the danger colour with a warning glyph.
- **Dialogs and toasts.** `showNeumorphicDialog` completes with what its route pops, null when dismissed.
- **States, focus and hover.** States show as depth, not lines or fades: a surface swells under a pointer, sinks under
  a press and rises for keyboard focus, and a socket or a well deepens.
- **Touch and motion.** Every control takes at least 40 by 40 (ui_core's `RawTapTargets`; an app's `RawTapTargetScope`
  raises it).
- **Telling states apart.** In Porcelain, text reads clearly on every surface and well in light and dark mode.
- **Languages and right to left.** In a right-to-left locale every part mirrors and the light moves to the top right;
  figures, times and codes stay left to right.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core
^3.7.0 and lucide_icons_flutter. An app with Material or Cupertino widgets of its own gives their words itself,
as the 5.0.0 changelog shows.

## Licence and notices

The package uses the BSD 3-Clause License. Manrope uses the SIL Open Font License 1.1. Lucide icons use the ISC
license (with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are in `THIRD_PARTY_NOTICES/`.
