---
look: appliance
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the appliance_ui package, the Appliance design system: moulded plastic
  keys, indicator lamps, knobs and recessed displays. Which part to use for what, its exact names and parameters, how a
  page is put together on a phone and a desktop, in light and dark, and a checklist to finish with. Use it whenever a
  Flutter app depends on appliance_ui or imports package:appliance_ui/appliance_ui.dart and any screen, form, list,
  settings page, dialog, menu, chart, dashboard, navigation or theme is to be made, changed or reviewed.
lists:
  ApplianceTextTheme: theme.textTheme.secondary
  ApplianceColors: theme.colors.textMuted
  ApplianceSpacing: ApplianceSpacing.regular
  ApplianceTagTone: ApplianceTagTone.ready
texts:
  class: ApplianceLocalizations
  change: chooseFileLabel
  to: Browse
---

## Intro

Appliance is a well-made household device: a housing of warm grained plastic, smooth plates let into it, keys that go
down under a press, small lamps, and displays behind glass. One orange key does what the page is for.

## Set up

```sh
flutter pub add appliance_ui lucide_icons_flutter
```

```dart
import 'package:appliance_ui/appliance_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

void main() => runApp(
  const ApplianceApp(
    title: 'Heating',
    debugShowCheckedModeBanner: false,
    home: HeatingPage(),
  ),
);
```

`ApplianceApp` is the whole app: light and dark after the device, the housing behind every page, page motion, toasts, the
words of every part. Put no other app widget around it. For a brand colour give it two themes:
`ApplianceThemeData.from(brightness: Brightness.light, signal: …)` as `theme:` and the same with `Brightness.dark`
as `darkTheme:`. The colour fills the main key and the lamps; the plastic stays.

`ApplianceStyle(depth: …)` is how high a part stands: 1 as Appliance is drawn, 0 level.

Icons are `Icon(LucideIcons.plus)`, from the import above.

## A page

```dart
class HeatingPage extends StatefulWidget {
  const HeatingPage({super.key});

  @override
  State<HeatingPage> createState() => _HeatingPageState();
}

class _HeatingPageState extends State<HeatingPage> {
  int place = 0;
  String program = 'comfort';
  double target = 21;
  final warm = <String>{'Living room', 'Bathroom'};

  Future<void> _airOut() async {
    final sure = await showApplianceDialog<bool>(
      context: context,
      builder: (context) => ApplianceDialog(
        title: const Text('Air the rooms?'),
        content: const Text('The heating rests for ten minutes.'),
        actions: [
          ApplianceButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Not now'),
          ),
          ApplianceButton.filled(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Air'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    showApplianceToast(context, 'The heating rests until 14:10');
  }

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final wide = width >= 1024;
    final phone = width < 600;
    final air = ApplianceButton.filled(
      icon: const Icon(LucideIcons.wind),
      onPressed: _airOut,
      child: const Text('Air the rooms'),
    );
    final now = AppliancePanel(
      child: Column(
        children: [
          const ApplianceGauge(
            value: 20.5,
            min: 10,
            max: 30,
            label: 'Living room, °C',
          ),
          ApplianceKnob<String>(
            semanticLabel: 'Program',
            value: program,
            onChanged: (next) => setState(() => program = next),
            options: const [
              ApplianceKnobOption(value: 'off', label: Text('Off')),
              ApplianceKnobOption(value: 'eco', label: Text('Eco')),
              ApplianceKnobOption(value: 'comfort', label: Text('Comfort')),
              ApplianceKnobOption(value: 'boost', label: Text('Boost')),
            ],
          ),
          ApplianceField(
            labelText: 'Target: ${target.round()} °C',
            child: ApplianceSlider(
              semanticLabel: 'Target',
              value: target,
              min: 15,
              max: 25,
              divisions: 10,
              onChanged: (next) => setState(() => target = next),
            ),
          ),
          if (!phone) ...[const SizedBox(height: ApplianceSpacing.large), air],
        ],
      ),
    );
    final rooms = ApplianceListGroup(
      header: const Text('Rooms'),
      children: [
        for (final (room, degrees) in const [
          ('Living room', '20.5 °C'),
          ('Bathroom', '22 °C'),
          ('Bedroom', '17 °C'),
          ('Hall', '16.5 °C'),
        ])
          ApplianceListTile(
            leading: ApplianceLamp(lit: warm.contains(room)),
            title: Text(room),
            subtitle: Text(degrees),
            trailing: ApplianceSwitch(
              semanticLabel: room,
              value: warm.contains(room),
              onChanged: (on) => setState(
                () => on ? warm.add(room) : warm.remove(room),
              ),
            ),
          ),
      ],
    );
    return ApplianceScaffold(
      selectedIndex: place,
      onSelected: (next) => setState(() => place = next),
      destinations: const [
        ApplianceDestination(
          icon: Icon(LucideIcons.thermometer),
          label: Text('Heating'),
        ),
        ApplianceDestination(
          icon: Icon(LucideIcons.lightbulb),
          label: Text('Lights'),
        ),
        ApplianceDestination(
          icon: Icon(LucideIcons.settings),
          label: Text('Settings'),
        ),
      ],
      body: ApplianceScreen(
        topBar: const ApplianceAppBar(title: Text('Heating')),
        footer: phone ? air : null,
        body: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: ApplianceSpacing.large,
                children: [
                  Expanded(child: now),
                  Expanded(child: rooms),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: ApplianceSpacing.extraLarge,
                children: [now, rooms],
              ),
      ),
    );
  }
}
```

- `ApplianceScaffold` is the app's frame: its places are a strip of keys on a phone, a rail from 600 wide and a side
  panel from 1024. `ApplianceScaffold.branches` keeps each place's own pages. One act that belongs to every place (add,
  write) is its `action:`, an `ApplianceShellAction`.
- `ApplianceScreen` is every page. Its body scrolls by itself, in the page's margins and at most 1200 wide: put no
  `ListView` and no `Expanded` round it. For a list of hundreds of rows set `scroll: false` on `ApplianceScreen` and give it a
  `ListView.builder`. A page that is one form takes `maxWidth: 760`.
- The page's main key stands on the panel it works for, as its last control. On a phone alone it stands in the `footer:`
  of `ApplianceScreen`, under the thumb. In a form it stands under the last field. A page that is only looked through has
  none.
- `ApplianceKnob` keeps room for its words all round it: put no gap between it and what stands over or under it.
- On a computer controls are 40 high and rows of a menu 36; on a phone and a tablet controls are 48 high and rows of a menu 44. That comes by itself. Set `device: ApplianceDevice.mobile` on `ApplianceApp` only for a till
  or a screen on a wall.
- Another page: `Navigator.of(context).push(AppliancePageRoute<void>(builder: (context) => const HeatingPage()))`. Its
  `ApplianceAppBar` takes `leading: ApplianceAppBar.autoLeading(context)` for the way back.

## Choices

| One of 3 to 6 fixed settings that a device would have a dial for (a program, a mode, a speed) | `ApplianceKnob`, one to a page | `ApplianceSelect`: it hides them |
| One of 2 to 5 short values that change what is shown (week, month, year) | `ApplianceSegmentedButton` | `ApplianceKnob` |
| A small whole number (guests, copies, minutes) | `ApplianceStepper`: two keys and a window between them | `ApplianceSlider` |
| An amount that is felt more than typed (volume, warmth) | `ApplianceSlider` in an `ApplianceField` | `ApplianceTextField` |
| Whether something is on or at work, only shown | `ApplianceLamp` before the words that say it | a coloured dot, or a lamp without words |
| How something stands (paid, late, ready) | `ApplianceTag` with a `tone:` | coloured text |
| A setting with its switch | `ApplianceListTile` with an `ApplianceSwitch` as `trailing:`, in an `ApplianceListGroup` | `ApplianceSwitch` set beside a text by hand |
| A setting that opens a page | `ApplianceListTile` with its answer as a `Text` in `trailing:` and `showChevron: true` | the answer joined to the title |
| Fields of a form | `ApplianceForm` round a `Column` with `ApplianceSpacing.regular` between them; `ApplianceTextFormField` for text that is checked, `ApplianceField` round a control without a name | labels written by hand |
| A day in a form | `ApplianceDateField` among text fields | `ApplianceCalendar`: it is the open month |
| Two or more tools side by side | `ApplianceToolbar`: one recess for all | keys in a `Row` |
| An answer that is needed before going on (delete, discard) | `showApplianceDialog` with an `ApplianceDialog`; `isDestructiveAction: true` on its `ApplianceButton.filled` where something is lost | `showApplianceBottomSheet`, `showApplianceToast` |

## Rules

Each rule has a way to check it.

1. **One orange key.** `ApplianceButton.filled` is what the page is for. Other acts are the plain `ApplianceButton`, the
   least of them `ApplianceButton.text`. An open dialog or sheet counts as a page.
   *Check: at most one `ApplianceButton.filled` can be seen at a time.*
2. **Side by side alike.** Keys side by side have one height and one line of words: only the colour says which is the main
   one. *Check at 360: no key of a pair breaks into two lines.*
3. **Read it on glass, press it as a key, find it on a plate.** A figure or a chart shows in its own display
   (`ApplianceStat`, `ApplianceGauge`, `ApplianceLineChart`), rows lie on an `ApplianceListGroup`, loose controls and
   words on an `AppliancePanel`. *Check: no large figure is a `Text`, and no words but a page's or a group's title lie on
   the bare housing.*
4. **One plate deep.** `ApplianceListGroup`, `ApplianceStat` and `ApplianceAccordion` are plates already: none stands on an
   `AppliancePanel`, and no panel on a panel. Charts and gauges have a window, no plate: they may stand on one.
   *Check: follow each `AppliancePanel` down.*
5. **Keys do not light up under a mouse.** A real key doesn't answer a hand held over it; the hand cursor says that it can
   be pressed. *Check: no `MouseRegion` that changes a colour.*
6. **A lamp says one thing.** Lit is on or at work, dark is off. Its colour is the signal, `theme.colors.ready` for done
   and `theme.colors.danger` for wrong. *Check: no `ApplianceLamp` is there for its looks, and each has words beside it.*
7. **Print by role.** `theme.textTheme.heading` for a plate's title, `theme.textTheme.body` to read,
   `theme.textTheme.secondary` for a note, `theme.textTheme.figure` for figures that line up. Capitals are for the legend
   over a group: `header:` of `ApplianceListGroup` sets them, you write normal words. *Check: no `TextStyle`, no words typed in capitals.*
8. **Its own distances.** `ApplianceSpacing.regular` inside a plate and between fields, `ApplianceSpacing.large` between
   plates side by side, `ApplianceSpacing.extraLarge` between those one under the other, `ApplianceSpacing.medium` between keys, `ApplianceSpacing.small` between a line and its note.
   *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.*
9. **Plates side by side.** From 1024 wide the plates stand in two columns that start at one height; a phone has them one
   under the other, what is read before what is set. *Check at 1440: no list and no slider is as wide as the page.*

## Never

- No flat coloured box, no outline round a group and no shadow of your own: every surface is moulded by its part.
- No picture of a screw, a grille or a cable drawn for decoration.
- No second bright colour beside the signal.

## Check

- [ ] The nine rules above, each by its own check.

## Theme

context.applianceTheme

## App in the test

## More parts

### Page
- ApplianceApp: The app itself: theme, dark theme, housing, toasts, page motion.
- ApplianceScreen: Every page: its bar, its scrolling body, its footer with the main key.
- AppliancePageRoute: Pushes a page.
- ApplianceHost: Round every page of an app that stands on another app widget.

### Forms
- ApplianceForm: The fields of a form, checked together.
- ApplianceTextFormField: A text field that is checked in a form.
- ApplianceRadioGroup: One of a few options, each with its words.
- ApplianceHoldToConfirm: A key that has to be held, for a step that should not happen by accident.

### Marks and menus
- ApplianceLamp: A small lamp, lit or out, before the words it belongs to.
- ApplianceContextMenu: Commands on a right click or a long press.

### Over the page
- showApplianceDialog: Shows a dialog and gives back its answer.
- showApplianceSheet: Shows a sheet of its own making from the foot.
- ApplianceSheet: The sheet itself: a title, its content, keys at its foot.
