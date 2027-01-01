---
look: neumorphism
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the neumorphism_ui package, the Neumorphism design system: which part to use for
  what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a
  checklist to finish with. Use it whenever a Flutter app depends on neumorphism_ui or imports
  package:neumorphism_ui/neumorphism_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation
  or theme is to be made, changed or reviewed.
lists:
  NeumorphicTextTheme: theme.textTheme.body
  NeumorphicColors: theme.colors.pigment
  NeumorphicTone: NeumorphicTone.success
texts:
  class: NeumorphicLocalizations
  extended: NeumorphicLocalizationsEn
  change: nothingToShow
  to: No steps yet
---

## Intro

Neumorphism is one wall of one colour, and every part is moulded out of it: raised or pressed in, told by a light and a
shadow side alone. There are no lines and no panels of another colour; one accent shows what is live.

## Set up

```sh
flutter pub add neumorphism_ui lucide_icons_flutter
```

```dart
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:neumorphism_ui/neumorphism_ui.dart';

void main() => runApp(
  NeumorphicApp(
    title: 'Warmth',
    debugShowCheckedModeBanner: false,
    theme: NeumorphicThemeData.light(),
    darkTheme: NeumorphicThemeData.dark(),
    home: const WarmthPage(),
  ),
);
```

`NeumorphicApp` is the whole app: light and dark after the device, the wall, page motion, toasts, the words of every part.
Put no other app widget around it. For colours of your own build the two themes with
`NeumorphicThemeData.from(background: …, pigment: …)`, the dark one with `brightness: Brightness.dark`. The background is a pale, slightly coloured grey: on white or black no light side can be seen.

Icons are `Icon(LucideIcons.house)`, from the import above.

## A page

```dart
class WarmthPage extends StatefulWidget {
  const WarmthPage({super.key});

  @override
  State<WarmthPage> createState() => _WarmthPageState();
}

class _WarmthPageState extends State<WarmthPage> {
  static const rooms = [
    ('Living room', '19.5°, going up', LucideIcons.sofa),
    ('Bedroom', '17°, off since ten', LucideIcons.bed),
    ('Bath', '22°, until eight', LucideIcons.bath),
  ];

  double target = 21;
  final warm = <String>{'Living room', 'Bath'};

  Future<void> _leave() async {
    final sure = await showNeumorphicDialog<bool>(
      context,
      builder: (context) => NeumorphicDialog(
        title: const Text('Leaving the house?'),
        message: const Text('Every room goes down until you are back.'),
        actions: [
          NeumorphicButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Not yet'),
          ),
          NeumorphicButton.filled(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Leave'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(warm.clear);
    showNeumorphicSnackBar(context, message: 'The heating is down');
  }

  @override
  Widget build(BuildContext context) => NeumorphicScaffold(
    topBar: NeumorphicAppBar(
      title: const Text('Warmth'),
      actions: [
        NeumorphicButton.filled(
          onPressed: warm.isEmpty ? null : _leave,
          child: const Text('Leave home'),
        ),
      ],
    ),
    body: NeumorphicRow(
      spans: const [5, 7],
      children: [
        NeumorphicDial(
          value: target,
          min: 10,
          max: 30,
          now: 19.5,
          label: 'Living room',
          figure: '${target.toStringAsFixed(1)}°',
          sub: 'now 19.5°',
          onDecrease: () => setState(() => target -= .5),
          onIncrease: () => setState(() => target += .5),
        ),
        NeumorphicSections(
          children: [
            NeumorphicListSection(
              label: const Text('Rooms'),
              children: [
                for (final (room, state, icon) in rooms)
                  NeumorphicSwitchRow(
                    leading: NeumorphicIconWell(
                      Icon(icon),
                      live: warm.contains(room),
                    ),
                    label: Text(room),
                    subtitle: Text(state),
                    value: warm.contains(room),
                    onChanged: (on) =>
                        setState(() => on ? warm.add(room) : warm.remove(room)),
                  ),
              ],
            ),
            const NeumorphicCard(
              title: Text('Hours of heating'),
              children: [
                NeumorphicColumnBars(
                  semanticLabel: 'Hours of heating on each day of this week',
                  values: [6, 7, 5, 8, 4],
                  labels: ['Mon', 'Tue', 'Wed', 'Thu', 'Fri'],
                  now: 4,
                ),
              ],
            ),
          ],
        ),
      ],
    ),
  );
}
```

- The body scrolls by itself: put no `ListView` or `SingleChildScrollView` round it. For hundreds of rows set
  `scroll: false` on `NeumorphicScaffold` and give it a `ListView.builder`.
- `NeumorphicRow` sets parts beside each other on 12 columns and under each other on a phone; `NeumorphicSections` sets
  them under each other. Both leave the room a soft shadow needs.
- A page to look through has its act at the end of `NeumorphicAppBar`, in `actions:`. A form has it in the `footer:` of
  `NeumorphicScaffold`. There is no floating button: a raised part over raised parts is mud.
- Two to five main places: `NeumorphicAppShell` with a page for each in `branches:`. It is a raised bar on a phone and a
  column down the side from 1024.
- On a computer controls are 40 high; on a phone and a tablet they are 48 high. That comes by itself. Set `device: NeumorphicDevice.mobile` on `NeumorphicApp` only for a till
  or a screen on a wall.
- Another page: `Navigator.of(context).push(NeumorphicPageRoute<void>(builder: (context) => const WarmthPage()))`. The bar
  shows its way back by itself.
- A form is checked when it is sent: `RawForm` stands round the page, `NeumorphicTextFormField` takes a `validator:`,
  and the button, in a `Builder` of its own, calls `RawForm.of(context).submit()`. What is wrong then stands at its
  field, and the first one takes the focus.

## Choices

| A page of settings | `NeumorphicListSection` for each subject, with `NeumorphicSwitchRow` in it, and `NeumorphicListTile` with its answer as `trailing:` | `NeumorphicSwitch` set beside a text by hand |
| One value the page is about (a temperature, a timer, a volume) | `NeumorphicDial`, with its two keys; `NeumorphicSpanDial` for time that runs | `NeumorphicSlider` over the whole page |
| The same kind of value for several things | `NeumorphicMiniDial` for each | several `NeumorphicDial` |
| Fields of a form | `NeumorphicTextFormField` in a `RawForm`; any other control under a label in a `NeumorphicFormGroup` | a `Text` over a control |
| A few figures together | `NeumorphicStats`: each in a small well | a `NeumorphicCard` for each figure |
| The one figure of a card | `NeumorphicFigure` | a `Text` in a larger size |
| Something set apart in a card (a chart, a note, times) | `NeumorphicWell`: pressed in | a second `NeumorphicCard` in the card |
| Kinds of things (work, home, school) | `NeumorphicShapeMark`: told by shape | a colour for each |

## Rules

Each rule has a way to check it.

1. **One wall.** Every part has the wall's colour; only light and shadow set it off. *Check: no `ColoredBox`, no `Container`
   with a colour and no `BoxShadow` in the app.*
2. **Raised or pressed in, and it means something.** What holds or can be pressed is raised: a `NeumorphicCard`, a button.
   What takes something in or is chosen is pressed in: a field, a `NeumorphicWell`, a chart, the current place.
   *Check: nothing is raised or pressed in for its looks alone.*
3. **One step.** On a card things are pressed in; the only raised things there are what can be pressed. No
   `NeumorphicCard` or `NeumorphicSlab` stands in another. *Check: follow each card down.*
4. **Room for the light.** A shadow reaches further than a line. Parts of a page stand in `NeumorphicSections` and
   `NeumorphicRow`, which leave 28 and more. *Check: no two raised parts closer than their shadows, and nothing cut off at a
   scroll view's edge.*
5. **The accent means live.** It is on `NeumorphicButton.filled`, on a switch that is on, on the present bar of
   `NeumorphicColumnBars` and in a `NeumorphicLed`. *Check: no heading, icon or row is in the accent for its looks.*
6. **One filled button.** `NeumorphicButton.filled` is the page's one act. Every other is `NeumorphicButton`, or
   `NeumorphicButton.text` for the least. Buttons side by side have one height and their words on one line. *Check: at most
   one can be seen; an open dialog counts as a page of its own.*
7. **One large dial.** `NeumorphicDial` is what its page is about. *Check: at most one, and none on a page that sets nothing.*
8. **No lines.** Rows are parted by the crease a list brings, groups by room. *Check: no `Border`, no `Divider`, no
   outline round a card.*
9. **Text styles by role.** `theme.textTheme.title` for a part's name, `theme.textTheme.body` to read,
   `theme.textTheme.caption` for a note, `theme.textTheme.value` for a number in a card. Quieter words take
   `theme.colors.textSecondary`. *Check: no `TextStyle(`, and no words embossed out of the wall: they can't be read.*
10. **A width for reading.** `NeumorphicScaffold` holds a page of several parts to 1200 by itself; a form, settings or one
    list takes `maxWidth: 760`. *Check at 1440: no field is wider than 760, and no page of several parts is one narrow column
    beside an empty half.*

## Never

- No pure white and no black as the wall: one side of the light is lost.
- No sharp corners, no gradients of two colours, no glass, no coloured shadows.
- No long page of nothing but raised cards: rows belong in one `NeumorphicListSection`.

## Check

- [ ] The ten rules above, each by its own check.

## Theme

context.neumorphicTheme

## App in the test

## More parts

### Page
- NeumorphicApp: The app itself: the look in light and dark mode, page motion, toasts.
- NeumorphicScaffold: Every page: its bar, its scrolling body, its footer with the main act.
- NeumorphicPageRoute: Pushes a page.
- NeumorphicDestination: One place of the app shell.
- NeumorphicSections: The parts of a page under each other, at the distance their shadows need.
- NeumorphicRow: Parts beside each other on 12 columns; under each other on a phone.
- NeumorphicPageHead: A page's title with a small line over and under it.
- NeumorphicWallSet: A heading and its parts set straight on the wall, with no slab behind them.

### Surfaces
- NeumorphicSlab: A slab raised out of the wall, for whatever you give it.
- NeumorphicWell: A well pressed in: a chart's bed, a list of times.
- NeumorphicIconWell: An icon in a small pressed round.

### Rows and forms
- NeumorphicTextFormField: A text field that is checked in a form.
- NeumorphicFormGroup: Any control with its label over it and its help under it.
- NeumorphicFieldset: Controls that answer one question together.
- NeumorphicSwitchRow: A setting with its switch.
- NeumorphicDateField: A day in a form.
- NeumorphicChoices: One of a few options as tiles.
- NeumorphicList: Rows with a crease between them, on a slab or a card.
- NeumorphicKvRow: A label and its value on one line.
- NeumorphicTotalRow: A list's last line: what it adds up to.
- NeumorphicTodoRow: A thing to do: a round check and its text.
- NeumorphicStepRow: One timed step of a list.
- NeumorphicHoldToConfirm: A key that goes in and fills while it is held, for what can't be undone.

### Figures and dials
- NeumorphicFigure: The one large number of a card.
- NeumorphicStats: A few small figures, each in a well.
- NeumorphicDial: The knob a page is about: something is set on it.
- NeumorphicSpanDial: The same dial, counting time.
- NeumorphicMiniDial: The small dial, to show or set one value beside others.
- NeumorphicColumnBars: A few periods as bars in a well, the current one in the accent.
- NeumorphicShareBars: How a total splits, a bar for each part.
- NeumorphicShapeMark: Three shapes that tell kinds apart without a colour.
- NeumorphicMonogram: Initials on a raised cap: a person.
- NeumorphicLed: A small lit point: this is on.

### Over the page
- showNeumorphicDialog: Opens a dialog and waits for its answer.
- NeumorphicActionSheet: What can be done to one thing, from the foot of a phone.
- NeumorphicSheet: A panel at one side of the page.
- NeumorphicContextMenu: Commands on a right click or a long press.
