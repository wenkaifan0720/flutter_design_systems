# studio_ui

Studio is a design system for Flutter that draws an app as audio hardware: brushed metal panels, keys that light,
glass readouts, faders, meters and transport keys, across a full set of navigation, forms, lists, overlays and charts,
in light and dark mode, in Studio's anodised finish or one of the app's own.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/studio_ui/screenshots/desktop_light.webp" width="72.7%" alt="Studio on a 1024 × 768 desktop in light mode: a podcast's episodes on a pane of glass beside the open episode's form, on brushed silver, an amber-lit Save.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/studio_ui/screenshots/phone_light.webp" width="25.2%" alt="Studio on a 375 × 812 phone in light mode: the episodes list with status tags on brushed silver, above a bank of keys for the destinations.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/studio_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Studio on a 1024 × 768 desktop in dark mode: the same episodes and form on graphite metal, amber lamps lit.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/studio_ui/screenshots/phone_dark.webp" width="25.2%" alt="Studio on a 375 × 812 phone in dark mode: the episodes list and the bank of keys on graphite metal.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=studio) · [API
reference](https://pub.dev/documentation/studio_ui/latest/)

## Install

```sh
flutter pub add studio_ui
```

## A first app

```dart
import 'package:studio_ui/studio_ui.dart';

void main() => runApp(
  const StudioApp(
    home: StudioScreen(
      topBar: StudioAppBar(title: Text('Episodes')),
      body: StudioListGroup(
        children: [StudioListTile(title: Text('Room tone'))],
      ),
    ),
  ),
);
```

`StudioApp` is the whole app: Studio's light and dark themes (the platform's choice, or `brightness:`), its toasts and
the metal under every page, Studio's page change for every route, its scroll bars, and the labels every part says, the
text selection menu's included.

`example/lib/main.dart` grows this into the app in the pictures, a podcast recorder.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | app, host, page route, scroll behavior, app shell, shell action, scaffold, screen, page, app bar, navigation bar, navigation rail, side navigation, tab bar, menu bar, breadcrumb, toolbar and more |
| Forms | button, icon button, transport key, split key, floating key, toggle bank, key row, link, form, form field, text field, text form field, password field, search field, code field, input group, checkbox group, date-time picker, ruler picker and more |
| Lists and data | list group, list tile, swipe row, reorderable list, description list, table, data table, tree, timeline, disclosure, scroll area, pull to refresh, display, readout, media, carousel, accordion, message bubble and more |
| Overlays | dialog, sheet, menu, popover, hover card, tooltip, tour |
| Feedback | toaster, tag, badge, banner, status view, error state, loading state, skeleton, progress bar, spinner, meter, lamp, lamp ring |
| Charts | line chart, area chart, bar chart, pie chart, sparkline, scatter chart, heatmap, gauge, stat |

## Colour

Studio's own finish is **anodised**: silver in light mode and graphite in dark mode under amber lamps (`StudioThemeData.light()`
and `.dark()`, what `StudioApp` wears when given no theme).

```dart
import 'package:studio_ui/studio_ui.dart';

const lamp = Color(0xFF2CD4C0);
const metal = Color(0xFF7FA8AC);

void main() => runApp(
  StudioApp(
    theme: StudioThemeData.from(indicator: lamp, finish: metal),
    darkTheme: StudioThemeData.from(
      indicator: lamp,
      finish: metal,
      brightness: Brightness.dark,
    ),
    home: const StudioScreen(
      topBar: StudioAppBar(title: Text('Episodes')),
      body: StudioListGroup(children: [StudioListTile(title: Text('Room tone'))]),
    ),
  ),
);
```

## Make it yours

Everything Studio draws is a setting with the look's own as its default: an app changes what it likes and keeps the
rest.

- **Light and dark.** `StudioApp(brightness:)` left null follows the platform; `Brightness.light` or `Brightness.dark`
  pins it.
- **Signature options.** On the theme, each a value with `copyWith` and `lerp`.
- **Corners.** The theme's `shapeScheme` sets every part's radius by step.
- **Texture.** `textureStrength` brushes the metal from 0 (smooth) through 1 (the default grain) and on; high-contrast
  mode takes the grain off.
- **Type and density.** A theme's `typeface` takes any `RawTypeface` (a family, its package, its cap height and
  fallbacks; `RawTypeface.fromAsset` reads the cap height from the font file) for a brand or a script.
- **Sizes and shapes on every part.** Each part reads every style property it has a place for, from its `style:`, then
  its part theme, then the look's own.
- **One part, or one subtree.** Every part has a theme in `StudioThemeData.components` (`StudioComponentThemes`:
  `button`, `textField`, `knob`, `readout`, `lamp`, `menu`, `table` and the rest, set through `copyWith(buttonStyle:
  ...)` or `components:`) and a `style:` of its own, both a `StudioStyle`.
- **Glyphs.** The theme's `glyphs` draw each role the parts share (back, close, search, the sort arrows and the rest).
- **Motion.** The theme's `motion` (`StudioMotion`) holds the springs: a key's press, a toggle's throw, a knob's
  detent, a lit bar's move, a lamp and an overlay.
- **Tap areas and tokens of your own.** `tapTargets` (`RawTapTargets`) sets the least tap area for a finger and a
  pointer.
- **Your own text and glyphs.** A label, title, message or note is a widget.
- **Pages.** `StudioApp` opens its routes and named routes in Studio's way, the iOS back gesture included.

One style for every checkbox and button:

```dart
  final theme = StudioThemeData.anodised(Brightness.light).copyWith(
    checkboxStyle: StudioStyle.from(fixedSize: const Size.square(28)),
    buttonStyle: StudioStyle.from(
      minimumSize: const Size(0, 40),
      borderRadius: const BorderRadius.all(Radius.circular(12)),
      side: const BorderSide(width: 2),
    ),
  );
  ```

One part, over its part theme:

```dart
StudioKnob(
  value: 0.4,
  onChanged: (value) {},
  semanticLabel: 'Gain',
  style: StudioStyle.from(fixedSize: const Size.square(64)),
);
```

## Good to know

- **Imports.** `package:studio_ui/studio_ui.dart` holds every part and re-exports Flutter's widgets and the ui_core
  types the parts take, so a page needs no other import; name icons from
  `package:lucide_icons_flutter/lucide_icons.dart`. `package:studio_ui/studio_parts.dart` carries what a part is built
  from, for parts of your own.
- **On another app widget.** An app that keeps `MaterialApp`, `CupertinoApp` or `WidgetsApp` puts `StudioHost` in its
  `builder:` (`builder: (context, child) => StudioHost(child: child!)`).
- **The shell.** `StudioAppShell` puts its destinations (`StudioDestination`s) in a bank of keys at a phone's foot, in
  a rail from 600 wide and in a side panel from 1024, with the app's `brand`.
- **Pages and rows.** A `StudioScreen` is a bar, a body and a `footer` for the page's actions.
- **Row actions.** Wrap each row in a `StudioSwipeRow` inside the `StudioListGroup`.
- **Forms.** `StudioForm` is the form: `StudioForm.submit(context)` checks every `StudioTextFormField`'s `validator`,
  shows each error in its field's help line beside a lit lamp and moves focus to the first, or calls each field's
  `onSaved` and then `onSubmit`.
- **Dialogs and toasts.** `showStudioDialog` completes with what the dialog pops, null when dismissed.
- **Labels and focus.** Every part reads to a screen reader with its role and name; an icon key takes a `tooltip` for
  its name. The keyboard lights a part's own light, its edge or its legend; under a pointer the same light warms
  half-way, and an open list's row lights whole.
- **Touch and motion.** Every target is at least ui_core's minimum, `RawTapTargets.of(context).floorOn()`: 40 by 40
  for a finger, 24 by 24 for a pointer.
- **Languages and right to left.** `StudioApp` registers the labels the parts say themselves (Cancel, Search, a
  picker's months) in ui_core's 30 languages, Studio's own (English; extend `DefaultStudioLocalizations` for another
  language, and pass its delegate in `localizationsDelegates`) and the text selection menu's.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core
^3.5.0 and lucide_icons_flutter. An app with Material or Cupertino widgets of its own gives their words itself,
as the 5.0.0 changelog shows.

## Licence and notices

The package uses the BSD 3-Clause License. Barlow and Noto Sans Arabic (for chart labels in Arabic) use the SIL Open
Font License 1.1. Lucide icons use the ISC license (with Feather's MIT), and lucide_icons_flutter the MIT license.
Full notices are in `THIRD_PARTY_NOTICES/`.
