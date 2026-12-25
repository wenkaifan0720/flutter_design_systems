# streamline_ui

Flutter controls in 1930s-50s streamline chrome: polished bezels and trim, vitreous enamel panels and cast catalin keys
that travel into their bezels when pressed, lit from behind by one warm lamp. Day is cream enamel and silver chrome; the
Space night is navy enamel, with chrome that reflects a dark sky and brass lamps.

<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/streamline_ui/screenshots/desktop_light.webp" width="72.7%" alt="Streamline on a 1024 × 768 desktop by day: Stint's Today on cream enamel, the timer in a black window, a red Stop key, a chrome Switch task key, glass bars.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/streamline_ui/screenshots/phone_light.webp" width="25.2%" alt="Streamline on a 375 × 812 phone by day: the running timer, the Stop and Switch task keys and the week's bars above today's plan.">
</p>
<p>
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/streamline_ui/screenshots/desktop_dark.webp" width="72.7%" alt="Streamline on a 1024 × 768 desktop by the Space night: the same Today on navy enamel, chrome reflecting a dark sky, an orange Stop key and brass lamps.">
<img src="https://raw.githubusercontent.com/wenkaifan0720/flutter_design_systems/main/packages/streamline_ui/screenshots/phone_dark.webp" width="25.2%" alt="Streamline on a 375 × 812 phone by the Space night: the timer, the keys and the week's bars on navy enamel.">
</p>

[Docs and demo](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline/) · [Try it in
Stint](https://wenkaifan0720.github.io/flutter_design_systems/docs/stint/?look=streamline) · [API
reference](https://pub.dev/documentation/streamline_ui/latest/)

## Install

```sh
flutter pub add streamline_ui
```

The typefaces (Jost, and Noto Kufi Arabic for Arabic, Persian and Urdu) and the icons come with the package.

## A first app

```dart
import 'package:streamline_ui/streamline_ui.dart';

void main() => runApp(
  StreamlineApp(
    title: 'Hello',
    theme: StreamlineThemeData.day(),
    darkTheme: StreamlineThemeData.night(),
    home: Builder(
      builder: (context) => Center(
        child: StreamlineButton.primary(
          onPressed: () => showStreamlineToast(context, const Text('Saved')),
          child: const Text('Save'),
        ),
      ),
    ),
  ),
);
```

## The material

Every state is something the object itself does. A key is cast catalin seated in a chrome bezel: a press drives it into
the bezel and a release lets it spring back, with no lift and no shadow change. Chrome and enamel are hard, so a mouse
over a part shows only the lamp's reflection: one soft light under the pointer, there only while it hovers. Keyboard focus
lights the gap round the part with the one warm lamp. A switch is a rocker, the side that is down is the state, and the
O and I engraved on it say so without colour. Every state reads in greyscale, and colour changes ease.

Parts are painted on the canvas, with no image assets. At rest nothing animates, and a hover repaints only the part under
the pointer. On the web one small shader paints them all, so a first visit has little to compile. Light falls from the
top start corner, so in a right-to-left app the highlights and shadows mirror.

`StreamlineEffects` sets how much the chrome shines: `vivid`, `standard` (the default), `quiet` (satin chrome) and
`plain` (brushed chrome, no reflection, no ornament), or your own `finish`, `reflection`, `glossReflection`, `ornament`
and `lampGlow`. Focus shows in every one.

```dart
StreamlineApp(
  theme: StreamlineThemeData.day(effects: StreamlineEffects.quiet),
  darkTheme: StreamlineThemeData.night(effects: StreamlineEffects.quiet),
  home: const Home(),
)
```

## Surfaces

On the page a part stands in a chrome bezel of its own; on a card, a dialog or a bar it sits in a seat cut in the
enamel. The surface tells its parts: `StreamlineSeat.maybeOf(context)` gives whether they stand in seats (`seated`),
null on the page. Sitting in the seat is a choice, `StreamlineMerge`: `separate` keeps a part's own bezel on any
surface. Choose it for a subtree or one part (`StreamlineMergeScope`), or by kind of part in the theme. An app's own
enamel container wraps its content in a `StreamlineSeat`, and the parts inside sit in seats as on a card:

```dart
StreamlineThemeData.day().copyWith(
  merges: const StreamlineMerges(byKind: {StreamlineButton: StreamlineMerge.separate}),
);

StreamlineSeat(child: StreamlineSlider(value: 0.4, onChanged: (v) {}))
```

## Your own palette

Streamline ships one palette by day and one by night. Build your own from a few colours; the rest follow:

```dart
StreamlineApp(
  theme: StreamlineThemeData.from(
    brightness: Brightness.light,
    accent: const Color(0xFF1F5E7A),
  ),
  darkTheme: StreamlineThemeData.from(
    brightness: Brightness.dark,
    accent: const Color(0xFFE0A84A),
  ),
  home: const Home(),
)
```

`enamel`, `page` and `ink` can be given too. The words on the accent take the darker or the lighter of `ink` and
`page`, whichever reads better.

## Tap targets

A finger's tap reaches 36 by 36 at the least, the height of Streamline's small button and its chips, and a pointer's 24
by 24 (`StreamlineTheme.tapTargets`). A control drawn smaller (a chip's or a tag's delete key, a carousel's lamp) takes
a tap over that much round its face; the rest keep their drawn size and spacing. For a platform's guideline put
ui_core's `RawTapTargetScope` round the app, and Streamline keeps it:

```dart
RawTapTargetScope(
  targets: RawTapTargets.material, // 48 for a finger; RawTapTargets.cupertino is 44
  child: StreamlineApp(theme: StreamlineThemeData.day(), home: const Today()),
)
```

## What's inside

| Group | Parts |
|---|---|
| App and navigation | app, scaffold, app bar, navigation bar, navigation rail, tab bar, breadcrumb, pagination, page dots, menu bar, toolbar, split view, page route, step progress |
| Actions | button, icon button, floating action button, button group, split button, toggle group, segmented control, link, chip, keyboard key |
| Text and value input | text field, password field, search field, number field, one-time code field, input group, tag input, combobox, select, multi-select, slider, range slider, dial picker, ruler picker, wheel picker, colour picker, rating, file upload |
| Choices | checkbox, checkbox group, radio, radio group, switch |
| Dates and times | calendar, date picker, date range picker, time picker, date and time picker, date field, time field |
| Lists and data | list tile, list group, section header, reorderable list, swipe actions, table, data table, timeline, tree, description list, accordion, disclosure |
| Containers | card, media, carousel, scroll area, divider, avatar, avatar group, badge, tag, stat, readout |
| Overlays | dialog, sheet, side sheet, action sheet, menu, context menu, popover, hover card, tooltip, command palette, tour |
| Feedback | chat bubble, toast, banner, progress bar, spinner, skeleton, meter, refresh indicator, status view |
| Charts | line, area, bar, scatter and donut charts, heatmap, gauge, sparkline |

## Platforms and requirements

Flutter 3.47.0 or later (Dart 3.13), on Android, iOS, web, macOS, Windows and Linux. It depends on ui_core ^3.12.0.

## Licence

BSD 3-Clause. The typefaces (SIL Open Font License 1.1) carry their own licence; see
[THIRD_PARTY_NOTICES](THIRD_PARTY_NOTICES).
