# appliance_ui

Appliance is a design system for Flutter that looks like a household appliance: moulded plastic keys, indicator lamps
and recessed displays, across a full set of navigation, forms, lists, overlays and charts, by day and by night, in its
own warm plastic or moulded round your brand's colour.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/appliance_ui/screenshots/desktop_light.webp" width="72.7%" alt="Appliance on a 1024 × 768 desktop by day: the book list on a raised plate beside the open book's form, and the side panel with its places.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/appliance_ui/screenshots/phone_light.webp" width="25.2%" alt="Appliance on a 375 × 812 phone by day: the book list with status tags on a raised plate, above the bottom bar of moulded keys.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/appliance_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Appliance on a 1024 × 768 desktop by night: the same list and form in the dark plastic, designed rather than inverted.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/appliance_ui/screenshots/phone_dark.webp" width="25.2%" alt="Appliance on a 375 × 812 phone by night: the book list and the bottom bar in the dark plastic.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=appliance) · [API
reference](https://pub.dev/documentation/appliance_ui/latest/)

## Install

```sh
flutter pub add appliance_ui
```

## A first app

```dart
import 'package:appliance_ui/appliance_ui.dart';

void main() => runApp(
  const ApplianceApp(
    home: ApplianceScreen(
      topBar: ApplianceAppBar(title: Text('Books')),
      body: ApplianceListGroup(children: [ApplianceListTile(title: Text('Stoner'))]),
    ),
  ),
);
```

`ApplianceApp` takes `WidgetsApp`'s parameters (`home`, `routes`, `ApplianceApp.router` for a router, `locale`,
`builder` and the rest, as `CupertinoApp` does) and Appliance's own: `theme`, `darkTheme`, `palette`, `brightness`
(null follows the device) and `density`.

`example/lib/main.dart` grows this into Shelf, the app in the pictures: three destinations, a book list that opens
each book beside it on a wide window and on its own page on a phone, a form that checks itself and takes a date, a
dialog answered, and settings with Appliance's palette and two of the app's own.

## What's inside

| Group | Parts |
|---|---|
| Shell and navigation | host, scaffold, screen, page, sheet page, app bar, tab bar, navigation bar, navigation rail, side navigation, toolbar, breadcrumb, pagination, page dots, step progress, menu bar |
| Forms | button, icon button, toggle group, split button, link, kbd, form, field, text field, text form field, password field, search field, input group, otp field, tag input, select, checkbox group, date-time picker, ruler picker, dial picker and more |
| Lists and data | panel, list group, list tile, section header, swipe actions, reorderable list, tree, description list, table, disclosure, carousel, split view, scroll area, refresh, avatar, avatar group, accordion, message bubble and more |
| Overlays | dialog, sheet, menu, context menu, popover, hover card, tooltip, tour |
| Feedback | tag, badge, banner, lamp, status view, skeleton, progress bar, progress ring, meter, timeline |
| Charts | line chart, area chart, bar chart, donut chart, sparkline, heatmap, gauge, stat |

## Colour

Appliance ships one palette, its own, by day and by night: warm-white plastic with an orange signal, the colour of the
main button, the lamps and the focus (`ApplianceColors.light`, `ApplianceColors.dark`).

- **Your brand's colour.** `ApplianceThemeData.from(brightness:, signal:, finish:)` fills the signal key with the
  brand's colour as given, its legend the print or white, whichever reads better on it.
- **Every colour your own.** Start from `ApplianceColors.light` or `ApplianceColors.dark` and `copyWith` the housing,
  the faceplate, the well, the keys, the print, the lamps and the signal (`housingTop`, `face`, `keyTop`, `print`,
  `signal`, …).
- **A palette menu.** `ApplianceThemeData.defaultPalette` is Appliance's own as a `RawNamedPalette` (an `id` to store,
  a `label` to show, `swatchesFor(brightness)`, the signal first and the plastic second).

```dart
final app = ApplianceApp(
  theme: ApplianceThemeData.from(
    brightness: Brightness.light,
    signal: const Color(0xFF1F6FA8),
  ),
  darkTheme: ApplianceThemeData.from(
    brightness: Brightness.dark,
    signal: const Color(0xFF1F6FA8),
  ),
  home: const ApplianceScreen(body: Text('Shelf')),
);
```

## Make it yours

Every value Appliance draws is open.

- **Light and dark.** `ApplianceApp(brightness:)` or `ApplianceHost(brightness:)` left null follows the platform;
  `Brightness.light` or `Brightness.dark` pins it.
- **Density.** `ApplianceApp(density:)` or `ApplianceHost(density:)` sets how tight the controls stand at every window
  width (`RawDensity.compact`, for one).
- **Corners.** `ApplianceThemeData.shapeScheme` is the one source of Appliance's corners, drawn as given.
- **Each part's style.** Every part reads its `style:`, then its part theme (`buttonStyle`, `toggleStyle`, `chipStyle`
  and the rest), then Appliance's own, for everything it draws.
- **Texture.** `texture: ApplianceTexture(kind:, strength:, scale:)`: the housing's plastic, `grain` (Appliance's
  own), `smooth`, `stipple`, `satin`, `ribbed` or `perforated` (a grille), or `ApplianceTexture.decoration(...)` for
  any `Decoration`.
- **Moulding.** `moulding: ApplianceMoulding(travel:, seamWidth:, focusWidth:, light:)`: how far a pressed key travels
  (1.5), how wide the parting lines (2) and the focus light (1.5) stand, and how strong the light and shade are (1).
- **Lamps.** `lamp: ApplianceLampStyle(form:, size:, glow:)`: a `dot` (Appliance's own), `pill`, `ring`, `square` or
  `bar`, its size (8) and how far it glows when lit (1).
- **Readouts.** `display: ApplianceDisplayKind.lcd` (Appliance's own), `.vfd` (figures that glow: give it dark glass,
  `colors.copyWith(display:, onDisplay:)`) or `.eInk` (flat figures, a window nearly flush).
- **Typeface.** `typeface:` on `ApplianceThemeData` (and `ApplianceThemeData.from`) takes ui_core's
  `RawTypeface(family:, package:, fallback:, capHeight:)`; `ApplianceThemeData.barlow` is the look's own.
- **Motion.** `motion: ApplianceMotion(press:, release:, snap:, lamp:, lid:, slide:)`: how a key goes down and comes
  back, how a selector snaps, how a lamp lights, how a lid opens and a panel slides, each a `RawMotion`
  (`RawMotion.spring`, `.timed` or `.none`).
- **Presets.** `example/lib/presets/appliance_presets.dart` builds four from the public API, as code to copy: Lab
  bench, Toy radio, Mixing desk and Pocket calculator.

## Surfaces

A part is moulded from its host. `ApplianceGroundScope.maybeOf(context)` gives what it stands on (a panel, a card or a
lid is `ApplianceGround.panel`, a sunken surface `ApplianceGround.well`), null on the housing;
`ApplianceNest.maybeOf(context, fills)` gives the group a row, a menu row or a toolbar key stands in, with its outer
corners. On a panel a key sits in a recess moulded into it, with no shade of its own, and a fill in a group keeps its
corners concentric with the group's. That is a choice, `ApplianceMerge`: `separate` stands a part as on the housing.
Choose it on a surface (`merge:` on `ApplianceSurface` and `AnimatedApplianceSurface`), for a subtree or one part
(`ApplianceMergeScope`), or by kind in the theme (`ApplianceSurface` for every key on a panel). An app's own host
wraps its content in an `ApplianceGroundScope` (and its rows in an `ApplianceNest`), and the parts inside are moulded
from it as from the look's own:

```dart
ApplianceThemeData.light().copyWith(
  merges: const ApplianceMerges(byKind: {ApplianceSurface: ApplianceMerge.separate}),
);

ApplianceGroundScope(
  ground: ApplianceGround.panel,
  child: ApplianceButton(onPressed: () {}, child: const Text('Start')),
)
```

## Good to know

- **Imports.** `package:appliance_ui/appliance_ui.dart` holds every part and re-exports Flutter's widgets and the
  ui_core types the parts take, so a page needs no other import; name icons from
  `package:lucide_icons_flutter/lucide_icons.dart`. `package:appliance_ui/appliance_parts.dart` carries what a part is
  built from, for parts of your own.
- **The app and the host.** `ApplianceApp` is the one mount: `ApplianceHost` (the theme for the brightness in force and
  the layer toasts show in), Appliance's page change, Appliance's thin scroll bar on a desktop
  (`ApplianceScrollBehavior`), ui_core's words and Flutter's widget words in the reader's language. Material or
  Cupertino widgets of your own under it read their own words: give `ApplianceApp` their localization delegates.
- **The shell.** `ApplianceScaffold` puts its destinations in a bottom bar below 600 wide (a second row when their
  names need it), in a rail from 600 and in a side panel from 1024.
- **Pages and rows.** An `ApplianceScreen` is a top bar, a body that scrolls unless `scroll: false` and a `footer` for
  its main button.
- **Forms.** `ApplianceTextFormField` is the form field: in an `ApplianceForm`, `ApplianceForm.submit(context)` checks
  every field, shows each error under its field and moves focus to the first, or saves each field and calls
  `onSubmitted`.
- **Dialogs and toasts.** `showApplianceDialog` completes with the answer the dialog pops with.
- **Keyboard and focus.** Tab reaches each control, the arrow keys move between tabs, rail destinations and a slider's
  steps, and Escape closes menus and dialogs.
- **Pointer.** Appliance's keys have no hover. A real key doesn't answer a finger held over it, so a pointer resting on
  a key, a switch, a tab or a chip changes nothing a person would notice (its lamp or its rim warms by a trace): the
  hand cursor is what says the part can be pressed. An open list is the exception: a menu's commands and a select's
  options light the row the pointer or the arrow keys are on.
- **Touch.** Controls stand at the theme's tap targets (`ApplianceThemeData.tapTargets`, ui_core's 40 by 40 for a
  finger unless given), or at an app's `RawTapTargetScope`.
- **Languages and right to left.** Under a right-to-left `Directionality` the navigation, rows, sliders, steppers and
  arrows mirror.

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core ^3.7.0 and
lucide_icons_flutter.

## Licence and notices

The package uses the BSD 3-Clause License. Barlow uses the SIL Open Font License 1.1. Lucide icons use the ISC
license (with Feather's MIT), and lucide_icons_flutter the MIT license. Full notices are in `THIRD_PARTY_NOTICES/`.
