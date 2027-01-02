---
look: cyberdeck
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the cyberdeck_ui package, the Cyberpunk design system: flat boxes with
  cut corners, narrow capitals, one bright yellow, and numbers whose digits are equally wide. Which component to use for
  what, its exact names and parameters, how a page is made for a phone and a desktop, in light and dark mode, and a
  checklist to finish with. Use it whenever a Flutter app depends on cyberdeck_ui or imports package:cyberdeck_ui/cyberdeck_ui.dart and
  any screen, form, list, settings page, dashboard, dialog, menu, chart, navigation or theme is to be made, changed or
  reviewed.
lists:
  CyberdeckTextTheme: theme.textTheme.secondary
  CyberdeckColors: theme.colors.textMuted
  CyberdeckSpacing: CyberdeckSpacing.large
  CyberdeckTagTone: CyberdeckTagTone.success
width: >-
  On a wide window the content is at most 1200 wide and in the middle, a form at most 760. The page's grid fills both
  sides by itself.
---

## Intro

Cyberpunk makes an app look like the control panel of a machine: flat boxes with cut corners, thin cyan lines, and one
filled yellow button for what to do. It is made for dark mode first; light mode has the same shapes on a pale background.

## Set up

```sh
flutter pub add cyberdeck_ui lucide_icons_flutter
```

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() => runApp(
  const CyberdeckApp(
    title: 'Fleet',
    debugShowCheckedModeBanner: false,
    home: FleetPage(),
  ),
);
```

`CyberdeckApp` is the whole app: light and dark mode, page transitions, toasts and the texts of all components. Put no
other app widget around it. An app that is only dark gets `brightness: Brightness.dark`. For a brand give it
`CyberdeckThemeData.from(brightness: Brightness.light, fill: …, line: …)` as `theme:` and the same with
`Brightness.dark` as `darkTheme:`: the fill replaces the yellow, the line replaces the cyan.

`CyberdeckEffects` in the theme has the decorations of a page (grid, stripes, rulers): `CyberdeckEffects.full` has all of
them, `CyberdeckEffects.quiet` fewer, `CyberdeckEffects.plain` none.

Icons are `Icon(LucideIcons.plus)`, from the import above.

## A page

```dart
class FleetPage extends StatefulWidget {
  const FleetPage({super.key});

  @override
  State<FleetPage> createState() => _FleetPageState();
}

class _FleetPageState extends State<FleetPage> {
  static const drones = [
    ('Heron', 'Harbour round', 82, true),
    ('Kite', 'Dock 3, charging', 34, false),
    ('Swift', 'North gate', 57, true),
  ];
  int place = 0;
  String show = 'all';
  bool called = false;

  Future<void> _callBack() async {
    final sure = await showCyberdeckDialog<bool>(
      context: context,
      builder: (context) => CyberdeckDialog(
        title: const Text('Call Heron back?'),
        content: const Text('It lands at dock 2 in four minutes.'),
        actions: [
          CyberdeckButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Let it fly'),
          ),
          CyberdeckButton.primary(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Call back'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => called = true);
    showCyberdeckToast(context, const Text('Heron lands at 14:06'));
  }

  @override
  Widget build(BuildContext context) {
    final wide = MediaQuery.sizeOf(context).width >= 1024;
    final theme = CyberdeckTheme.of(context);
    final lead = CyberdeckCard(
      hero: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: CyberdeckSpacing.regular,
        children: [
          Row(
            children: [
              Expanded(child: Text('Heron', style: theme.textTheme.title)),
              CyberdeckTag(
                label: Text(called ? 'Landing' : 'In the air'),
                tone: CyberdeckTagTone.info,
              ),
            ],
          ),
          const Center(
            child: CyberdeckGauge(
              value: 82,
              max: 100,
              label: 'Battery',
              valueFormat: RawChartValueFormat(suffix: ' %'),
            ),
          ),
          Text(
            'Harbour round, lap 3 of 5',
            style: theme.textTheme.body,
          ),
          CyberdeckButton.primary(
            icon: const Icon(LucideIcons.undo2),
            onPressed: called ? null : _callBack,
            child: const Text('Call back'),
          ),
        ],
      ),
    );
    final fleet = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: CyberdeckSpacing.regular,
      children: [
        CyberdeckSegmentedButton<String>(
          value: show,
          onChanged: (next) => setState(() => show = next),
          segments: const [
            CyberdeckSegment(value: 'all', label: Text('All')),
            CyberdeckSegment(value: 'air', label: Text('In the air')),
            CyberdeckSegment(value: 'dock', label: Text('Docked')),
          ],
        ),
        CyberdeckDataFrame(
          children: [
            for (final (i, (name, where, charge, flies)) in drones.indexed)
              if (show == 'all' || flies == (show == 'air'))
                CyberdeckListTile(
                  index: Text('0${i + 1}'),
                  title: Text(name),
                  subtitle: Text(where),
                  trailing: Text('$charge %', style: theme.textTheme.mono),
                  onTap: () {},
                ),
          ],
        ),
      ],
    );
    return CyberdeckScaffold(
      header: const Text('Fleet'),
      selectedIndex: place,
      onDestinationSelected: (next) => setState(() => place = next),
      destinations: const [
        CyberdeckDestination(icon: Icon(LucideIcons.radar), label: Text('Now')),
        CyberdeckDestination(icon: Icon(LucideIcons.map), label: Text('Routes')),
        CyberdeckDestination(
          icon: Icon(LucideIcons.settings),
          label: Text('Setup'),
        ),
      ],
      body: CyberdeckScreen(
        maxWidth: 1200,
        topBar: const CyberdeckAppBar(title: Text('Now')),
        body: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: CyberdeckSpacing.large,
                children: [
                  Expanded(child: lead),
                  Expanded(child: fleet),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: CyberdeckSpacing.large,
                children: [lead, fleet],
              ),
      ),
    );
  }
}
```

- `CyberdeckScaffold` has the app's navigation: a bar at the bottom of a phone, a narrow column from 600 wide and a wide one
  from 1024. With `CyberdeckScaffold.branches` each destination keeps its own pages. A button that belongs to all of them is
  the `action:` of `CyberdeckScaffold`.
- `CyberdeckScreen` is every page. Its body scrolls by itself and has the page's margins: put no `ListView` and no
  `Expanded` around it. For cards beside each other set `maxWidth: 1200` on the `CyberdeckScreen`, for a form 760.
  For a long list set `scroll: false` on it and give it a `ListView.builder`.
- A page with a button of its own (Save) has it as `footer:` of its `CyberdeckScreen`. It is as wide as the page on a phone
  and as wide as its label from 600 wide: put no `SizedBox` around it.
- On a computer buttons are 40 high and fields 36; on a phone and a tablet both are 44 high. That comes by itself. Set `device: CyberdeckDevice.mobile` on `CyberdeckApp` only for a till
  or a screen on a wall.
- Another page: `Navigator.of(context).push(CyberdeckPageRoute<void>(builder: (context) => const FleetPage()))`. Its
  `CyberdeckAppBar` gets `onBack: () => Navigator.of(context).pop()`.

## Choices

| Items of one kind, below each other | `CyberdeckListTile` in a `CyberdeckDataFrame`; `index:` of the `CyberdeckListTile` where the order matters | a `CyberdeckCard` for each item |
| The main thing of a page | `CyberdeckCard(hero: true)`, one to a page | several of them |
| A value that somebody watches | `CyberdeckGauge` in the `CyberdeckCard` it belongs to; `CyberdeckMeter` in a row or a small space | large text in a `CyberdeckCard` |
| A few facts about the whole page (ready, last seen) | up to three `CyberdeckReadout`s in `readouts:` of the `CyberdeckAppBar` | a row of `CyberdeckTag`s |
| A state (paid, late) | `CyberdeckTag` with a `tone:`; each tone has its own mark | coloured text |
| A setting with a switch | `CyberdeckSwitchListTile` in a `CyberdeckDataFrame` | a `CyberdeckSwitch` beside a text |
| Fields of a form | Flutter's `Form` around a `Column` with `CyberdeckSpacing.regular` between them; `CyberdeckFormField` around a control without a label | labels of your own |
| A question that must be answered first (delete, discard) | `showCyberdeckDialog` with a `CyberdeckDialog`, `isDestructiveAction: true` on it where something is deleted | `showCyberdeckBottomSheet`, `showCyberdeckToast` |

## Rules

Each rule has a way to check it.

1. **One yellow button.** `CyberdeckButton.primary` is for the main action. Others use a plain `CyberdeckButton`, and the
   least important ones `CyberdeckButton.text`. An open dialog counts as a page.
   *Check: at most one `CyberdeckButton.primary` can be seen at a time.*
2. **What is chosen is filled.** A chosen tab, row or destination turns yellow with dark text by itself.
   *Check: nothing else is filled with yellow but the main button, and nothing chosen has only a slightly different colour.*
3. **Each colour has one meaning.** Yellow: the main button, and what is chosen. Cyan: outlines and links. Magenta: charts.
   Green, amber and red come only from `CyberdeckTagTone` or from a component itself. *Check: nothing has a colour only as
   decoration.*
4. **Capitals are for titles and labels.** The components write titles, buttons and labels in narrow capitals themselves:
   give them normal text. A sentence uses `theme.textTheme.body`. *Check: no text in the code is typed in capitals.*
5. **Digits of one width.** Times, counts and measures use `theme.textTheme.mono`, with their unit, at the end of a row.
   *Check: the numbers of a list are exactly below each other.*
6. **Cut corners.** Corners are cut at 45°, a little on small components and more on cards. A box of your own uses
   `CyberdeckCutBorder`. *Check: no `BorderRadius` in the code.*
7. **Decorations mean something.** Numbers before rows are for rows whose order matters, stripes for the main card and for a
   dialog that deletes something, readouts for values the app really has. *Check: you can say what each of them means.*
8. **Controls beside each other look the same.** They have the same height, one line of text and the same outline: only the
   yellow shows which one is the main one. *Check at 360: no button of a pair has two lines.*
9. **The same spaces everywhere.** `CyberdeckSpacing.large` between boxes, `CyberdeckSpacing.regular` inside a card,
   `CyberdeckSpacing.small` between an icon and its label. *Check: no other number in a `SizedBox`, a `Padding` or the
   `spacing:` of a `Row` or `Column`.*

## Never

- No round corners, no soft shadows, no gradients: the boxes are flat.
- No invented machine text ("SYS.OK // 0x3F"): every word and number on the page is true and useful.

## Check

- [ ] The nine rules above, each with its check.

## Theme

CyberdeckTheme.of(context)

## App in the test

## More parts

### Page
- CyberdeckApp: The whole app, with light and dark mode and toasts.
- CyberdeckScreen: A page with its bar, its scrolling content and its footer.
- CyberdeckPageRoute: Opens a page with the `Navigator`.
- CyberdeckReadout: A value with its label, in a CyberdeckAppBar.
- CyberdeckHazard: Warning stripes above something dangerous.

### Forms
- CyberdeckSwitchListTile: A switch with its label.
- CyberdeckCheckboxListTile: A checkbox with its label.
- CyberdeckHoldToConfirm: A button that is held, for a step that must not happen by accident.

### Over the page
- showCyberdeckDialog: Opens a dialog and returns what it was closed with.
