# polariscope_ui

Flutter controls moulded in clear plastic and seen between polarisers. Stress shows as interference colour: each
piece holds the bands it was moulded with, and a touch bends them and grows new orders that relax as it lifts. Night
is the dark field, day the light field. Labels stay solid on annealed plastic under any load and read at 4.5:1 over
every band.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/polariscope_ui/screenshots/desktop_light.webp" width="72.7%" alt="Polariscope on a 1024 × 768 desktop by day: Stint's Today beside its navigation sidebar: a running timer, a printed Stop button, the week's hours as bars and today's plan, each plate holding pale rainbow bands round a clear middle.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/polariscope_ui/screenshots/phone_light.webp" width="25.2%" alt="Polariscope on a 375 × 812 phone by day: the running timer and the week's bars above today's plan, the plates in pale rainbow bands, with a navigation bar at the foot.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/polariscope_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Polariscope on a 1024 × 768 desktop by night: the same Today in the dark field, each plate banded in deep blue, violet and green round a black middle.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/polariscope_ui/screenshots/phone_dark.webp" width="25.2%" alt="Polariscope on a 375 × 812 phone by night: the timer and the week's bars in the dark field, the plates banded in deep colour.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=polariscope) · [API
reference](https://pub.dev/documentation/polariscope_ui/latest/)

## Install

```sh
flutter pub add polariscope_ui
```

The material's shader, its typeface (Archivo) and its icons come with the package.

## A first app

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

void main() => runApp(
  PolariscopeApp(
    title: 'Hello',
    theme: PolariscopeThemeData.day(),
    darkTheme: PolariscopeThemeData.night(),
    home: Builder(
      builder: (context) => Center(
        child: PolariscopeButton.primary(
          onPressed: () => showPolariscopeToast(context, const Text('Saved')),
          child: const Text('Save'),
        ),
      ),
    ),
  ),
);
```

The pictures are Stint's Today screen in the example, `example/lib/stint/today.dart`.

## The material

Every part is one draw of one fragment program: the plastic's stress field, read through a Michel-Lévy table of
interference colours. Each piece holds the stress it was moulded with: bands that run in from where the melt came in
and crowd toward its edges, its middle left clear for the words. A mouse resting on the plastic loads it softly where
it is; a press raises that same load, so the bands already there bend, crowd and part round it and new orders grow out
of them; a drag carries it, and a release eases it back; a popup opens unloaded. A keyboard focus calms the bands under
a tint plate into its colour; an error cuts a notch into the part's starting edge, where the stress gathers. A primary
action and a selection are printed in ink on the plastic, inside a clear margin: the ink carries the bands in its own
shades and keeps to its words' side of the light, and a destructive action's red ink filters them, so it shows bands
of deeper red and stays red under a press. Corners inside corners share their centres: the ink in its part, a
selected row in its card, a segment in its track.

A piece (a card, a dialog, a sheet, a menu, a bar) is one cast sheet: the keys, fields and chips inside it show its
bands at their place, running on across their outlines, through their own dye if they have one, and a press on one
bends the piece's bands round it. A `PolariscopeMergeScope` round a part, or round a whole subtree, makes the parts in
it pieces of their own (`PolariscopeMerge.separate`), and the theme chooses for every part of a kind:

```dart
PolariscopeThemeData.day().copyWith(
  merges: const PolariscopeMerges(
    byKind: {PolariscopeCard: PolariscopeMerge.separate},
  ),
)
```

On the web the first frame waits, up to three seconds, until the program is compiled and drawn once, so a first touch
never stalls on a compile.

`PolariscopeEffects` sets how much colour the plastic shows: `vivid`, `standard` (the default), `quiet` and `plain`,
or your own `orders`, `press`, `silhouette` and `bands`. `PolariscopeBands` tunes the bands at rest: their `strength`,
how much of a piece they `cover`, their `width`, how many `colors` they run through, how far they `shift` as the
pointer moves or the page scrolls, and how fast they `drift` by themselves (Vivid's wander; the others are still). A
card takes its own:

```dart
PolariscopeThemeData.day(
  effects: PolariscopeEffects.standard.copyWith(
    bands: const PolariscopeBands(strength: 0.4, cover: 0.4),
  ),
)

PolariscopeCard(bands: PolariscopeBands.rich, child: hero)
```

Text stays solid in every one, and Reduce Motion lands every load at once and keeps the bands still.

## An accent dye

The plastic is clear by default. A dye moulds the parts that carry meaning in tinted resin: the ink of primary actions
and selections, a switch that is on, a chosen radio, a link's underline, the focus glow and a chart's first series. All
light through dyed resin passes the dye, so a press on it shows fringes in the dye's own colours. Plates, plain keys and
danger's red stay as they are, and the words on the dyed ink read at 4.5:1 by night and by day.

```dart
PolariscopeApp(
  theme: PolariscopeThemeData.day(dye: PolariscopeDye.amber),
  darkTheme: PolariscopeThemeData.night(dye: PolariscopeDye.amber),
  home: const Home(),
)
```

`PolariscopeDye.amber` and `PolariscopeDye.blue` are ready; `PolariscopeDye(color)` dyes with any colour.

## Your own palette

Polariscope ships one palette by day and by night. Build your own from a few colours; the rest follow:

```dart
PolariscopeApp(
  theme: PolariscopeThemeData.from(
    brightness: Brightness.light,
    key: const Color(0xFF1F4E79),
  ),
  darkTheme: PolariscopeThemeData.from(
    brightness: Brightness.dark,
    key: const Color(0xFF9CC3E6),
  ),
  home: const Home(),
)
```

## Tap targets

A finger's tap reaches 32 by 32 at the least, the height of Polariscope's small button and its chips, and a pointer's 24
by 24 (`PolariscopeTheme.tapTargets`). A control drawn smaller (a field's key, a page dot, a link) takes a tap over that
much round its face; the rest keep their drawn size and spacing. For a platform's guideline put ui_core's
`RawTapTargetScope` round the app, and Polariscope keeps it:

```dart
RawTapTargetScope(
  targets: RawTapTargets.material, // 48 for a finger; RawTapTargets.cupertino is 44
  child: PolariscopeApp(theme: PolariscopeThemeData.day(), home: const Today()),
)
```

## What's inside

| Group | Parts |
|---|---|
| App and navigation | app, scaffold, app bar, navigation bar, navigation rail, tab bar, breadcrumb, pagination, page dots, menu bar, toolbar, split view, page route |
| Actions | button, icon button, floating action button, button group, split button, toggle group, segmented control, link, chip, keyboard key |
| Text and value input | text field, password field, search field, number field, one-time code field, tag input, combobox, select, slider, range slider, rating, colour picker, file upload |
| Choices | checkbox, checkbox group, radio group, switch |
| Dates and times | calendar, date field, date picker, date range picker, date and time picker, time field, dial picker, wheel picker, ruler picker |
| Lists and data | list tile, list group, section header, reorderable list, swipe actions, table, data table, tree, timeline, description list, accordion, disclosure |
| Containers | card, media, carousel, scroll area, divider, avatar, avatar group, badge, tag, stat |
| Overlays | dialog, sheet, side sheet, action sheet, menu, context menu, popover, hover card, tooltip, command palette, tour, text selection menu |
| Feedback | toast, banner, progress bar, step progress, spinner, skeleton, meter, gauge, refresh indicator, status view, chat bubble |
| Charts | line, area, bar, scatter and donut charts, heatmap, sparkline |

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core ^3.7.0.

## Licence

BSD 3-Clause. The typeface (SIL Open Font License 1.1) carries its own licence; see
[THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).
