---
look: hologram
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the hologram_ui package, the Hologram design system: panes of projected
  light that rise from their lower edge, in one hue. Which part to use for what, its exact names and parameters, how a page
  is put together on a phone and a desktop, in dark and light, and a checklist to finish with. Use it whenever a Flutter
  app depends on hologram_ui or imports package:hologram_ui/hologram_ui.dart and any screen, form, list, settings page,
  dashboard, dialog, menu, chart, navigation or theme is to be made, changed or reviewed.
lists:
  HologramTextTheme: theme.textTheme.secondary
  HologramColors: theme.colors.inkMuted
  HologramTone: HologramTone.success
fontLoader: hologramLoadFonts
texts:
  class: HologramLocalizations
  change: playLabel
  to: Start
---

## Intro

Hologram is light in a dark room: panes that rise from a bright lower edge and thin out upwards, all in one hue, with words
that stand sharp on top. In light mode the same panes stand in a lit studio.

## Set up

```sh
flutter pub add hologram_ui lucide_icons_flutter
```

```dart
import 'dart:math' as math;

import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() => runApp(
  const HologramApp(
    title: 'Night Sky',
    debugShowCheckedModeBanner: false,
    home: TonightPage(),
  ),
);
```

`HologramApp` is the whole app: light and dark after the device, the room behind every page, page motion, toasts, the words
of every part. Put no other app widget around it. An app that is dark only gets `brightness: Brightness.dark`. For a light
of your own give `HologramThemeData.light(hue: …)` as `theme:` and the same with `HologramThemeData.dark` as
`darkTheme:`: the hue is an angle, 0 to 360, and all colours follow from it.

`HologramEffects` has a dial for each side of the light, among them `bloom:` for the glow round an edge and `rise:` for the
light over it: 1 as Hologram is drawn.

Icons are `Icon(LucideIcons.plus)`, from the import above.

## A page

```dart
class TonightPage extends StatefulWidget {
  const TonightPage({super.key});

  @override
  State<TonightPage> createState() => _TonightPageState();
}

class _TonightPageState extends State<TonightPage> {
  int place = 0;
  bool awake = false;

  void _wake() {
    setState(() => awake = !awake);
    showHologramToast(
      context,
      Text(awake ? 'We wake you at 22:30' : 'You sleep on'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    final text = HologramTheme.of(context).textTheme;
    final next = HologramCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text('Jupiter', style: text.headline),
          const Center(
            child: HologramGauge(
              value: 64,
              max: 90,
              label: 'Over the roofs',
              valueFormat: HologramChartValueFormat(suffix: '°'),
            ),
          ),
          Text(
            'Highest at 22:40, clear until two',
            textAlign: TextAlign.center,
            style: text.body,
          ),
          HologramButton.primary(
            icon: Icon(awake ? LucideIcons.bellOff : LucideIcons.bell),
            onPressed: _wake,
            child: Text(awake ? 'Let me sleep' : 'Wake me for it'),
          ),
        ],
      ),
    );
    final later = HologramListGroup(
      children: [
        for (final (name, where, time) in const [
          ('Moon', 'Low in the west', '19:12'),
          ('Saturn', 'Beside the tower', '20:05'),
          ('Space station', 'Four minutes, north to east', '21:48'),
          ('Mars', 'Rises over the bay', '23:31'),
        ])
          HologramListRow(
            title: Text(name),
            subtitle: Text(where),
            trailing: Text(time, style: text.figure),
          ),
      ],
    );
    return HologramScaffold(
      header: const Text('Night Sky'),
      selectedIndex: place,
      onDestinationSelected: (next) => setState(() => place = next),
      destinations: const [
        HologramDestination(icon: Icon(LucideIcons.telescope), label: 'Tonight'),
        HologramDestination(icon: Icon(LucideIcons.calendar), label: 'Month'),
        HologramDestination(icon: Icon(LucideIcons.settings), label: 'Settings'),
      ],
      body: SkyPage(
        title: 'Tonight',
        child: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 24,
                children: [
                  Expanded(child: next),
                  Expanded(child: later),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 24,
                children: [next, later],
              ),
      ),
    );
  }
}

/// A page: its bar, and under it a column at most 1200 wide that scrolls.
class SkyPage extends StatelessWidget {
  const SkyPage({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final margin =
          math.max(0.0, (box.maxWidth - 1200) / 2) +
          (box.maxWidth < 600 ? 16 : 24);
      return Column(
        children: [
          // The bar runs from edge to edge, its words begin where the column
          // does: 16 are the bar's own.
          HologramAppBar(
            title: Padding(
              padding: EdgeInsetsDirectional.only(start: margin - 16),
              child: Text(title),
            ),
          ),
          Expanded(
            child: ListView(
              padding: EdgeInsets.symmetric(
                horizontal: margin,
                vertical: 24,
              ),
              children: [child],
            ),
          ),
        ],
      );
    },
  );
}
```

- `HologramScaffold` is the app's frame: its places stand in a bar at a phone's foot, in a rail from 600 wide and in a
  sidebar from 1024. `HologramScaffold.branches` keeps each place's own pages. One act that belongs to every place is a
  `HologramFloatingButton` as its `action:`, with the same act in words as `wideAction:` of `HologramScaffold`.
- Hologram has no part for a whole page: `SkyPage` above is one. Copy it, and use it for every page. A page that is one form
  takes 760 in place of 1200 in it.
- Another page: `Navigator.of(context).push(HologramPageRoute<void>(builder: (context) => const TonightPage()))`. Its
  `HologramAppBar` shows the way back by itself.

## Choices

| Items of one kind, one under the other | `HologramListRow`s in a `HologramListGroup` | a `HologramCard` for each item |
| The one subject of the page | one `HologramCard` with `HologramTextTheme.headline` for its name | two cards of one weight |
| A headline figure | `HologramStat`, with `history:` where its way counts; two to four in a `Row`, all with the same parts | large text in a `HologramCard` |
| Shares of one whole (what fills a disk) | `HologramMeter.parts` | `HologramDonutChart` in a small space |
| How something stands (paid, late) | `HologramChip` with a `tone:` and no `onSelected:` | coloured text |
| A setting with its switch | `HologramListRow` with a `HologramSwitch` as `trailing:`, in a `HologramListGroup` | `HologramSwitch` set beside a text by hand |
| Fields of a form | Flutter's `Form` round a `Column` with 16 between them; `HologramField` round a control without a name | labels written by hand |
| An answer that is needed before going on (delete, discard) | `showHologramDialog` with a `HologramDialog` | `showHologramBottomSheet`, `showHologramToast` |

## Rules

Each rule has a way to check it.

1. **One bright button.** `HologramButton.primary` is the one thing to press. Other acts are the plain `HologramButton`, the
   least of them `HologramButton.text`. An open dialog counts as a page.
   *Check: at most one bright button can be seen at a time.*
2. **Side by side alike.** Buttons side by side have one height and one line of words: only the colour says which is the main
   one. *Check at 360: no button of a pair breaks into two lines.*
3. **One hue.** All is one light: cyan, or the hue you gave. Amber, red and green come only through `HologramTone`.
   *Check: no `Color` in the page's code.*
4. **Light comes from below.** A pane is bright at its lower edge and thin at the top, by the part. Things stand one over the
   other, not one on top of the other: no `HologramCard` in a `HologramCard`. *Check: follow each pane down.*
5. **Words are solid.** Nothing that is read glows or is half clear: `theme.textTheme.body` in `theme.colors.ink`, a second
   line `theme.textTheme.secondary`. *Check in light and dark: no `Opacity` and no `Shadow` on a word.*
6. **Dark room, lit studio.** Look at the page in both; dark is Hologram's home. *Check: no background of your own behind the
   panes, or the light has nothing to stand in.*
7. **Figures carry the page.** Readings, times and counts are `theme.textTheme.figure`, with their unit, at the end of a row
   or in a `HologramGauge`. *Check: the figures of a list stand exactly under each other.*
8. **Still at rest.** Light moves when something is pressed, opens or comes. *Check: no animation of your own that repeats.*
9. **Its own distances.** 24 between panes, 16 inside one, 8 between an icon and its word. *Check: no other number in a
   `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.*

## Never

- No grid, no crosshair, no made up readings: the light is enough, and every word on the page is true.
- No second glow behind a part and no blur over the page.
- No flicker at rest: `instability:` of `HologramEffects` is for an error.

## Check

- [ ] The nine rules above, each by its own check.

## Theme

HologramTheme.of(context)

## App in the test

## More parts

### Page
- HologramApp: The app itself: theme, dark theme, the room, toasts, page motion.
- HologramPageRoute: Pushes a page.
- HologramFloatingButton: The one act of an app on a phone, in its HologramScaffold.
- HologramEffects: How much of the light shows, for the app, for one kind of part or for one part.

### Forms
- HologramHoldToConfirm: A button that has to be held, for a step that should never happen by accident.

### Over the page
- showHologramDialog: Shows a dialog and gives back its answer.
- HologramDialog: The question, its words and its buttons.
