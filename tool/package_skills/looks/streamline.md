---
look: streamline
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the streamline_ui package, the Streamline design system: which part to use for
  what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a
  checklist to finish with. Use it whenever a Flutter app depends on streamline_ui or imports
  package:streamline_ui/streamline_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation
  or theme is to be made, changed or reviewed.
lists:
  StreamlineTextTheme: theme.textTheme.body
  StreamlineColors: theme.colors.inkSoft
  StreamlineTone: StreamlineTone.success
  StreamlineIcons: StreamlineIcon(StreamlineIcons.plus)
---

## Intro

Streamline is a machine of the thirties: cream enamel, polished chrome round it, keys of cast resin that sink when they are
pressed, and one warm lamp behind the glass. In dark mode the enamel is navy and the lamps are brass.

## Set up

```sh
flutter pub add streamline_ui
```

```dart
import 'dart:math' as math;

import 'package:streamline_ui/streamline_ui.dart';

void main() => runApp(
  StreamlineApp(
    title: 'Kitchen',
    debugShowCheckedModeBanner: false,
    theme: StreamlineThemeData.light(),
    darkTheme: StreamlineThemeData.dark(),
    home: const KitchenPage(),
  ),
);
```

`StreamlineApp` is the whole app: light and dark after the device, the enamel under every page, page motion, toasts, the
words of every part. Put no other app widget around it. A brand's colour is cast into the main key:
`StreamlineThemeData.from(accent: …, brightness: Brightness.light)` as `theme:` and the dark one as `darkTheme:`. How much the chrome
shines is `effects:` on both themes: `StreamlineEffects.standard` by itself, `StreamlineEffects.vivid` for more,
`StreamlineEffects.quiet` for less.

Icons are `StreamlineIcon(StreamlineIcons.timer)`.

## A page

```dart
/// A page of the app: its bar and its scrolling body on one margin.
class AppPage extends StatelessWidget {
  const AppPage({
    super.key,
    required this.title,
    required this.body,
    this.actions = const [],
    this.maxWidth = 1200,
  });

  final String title;
  final Widget body;
  final List<Widget> actions;

  /// 1200 for a page of several parts, 760 for a form, settings or one list.
  final double maxWidth;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final side = math.max(20.0, (box.maxWidth - maxWidth) / 2);
      final back = ModalRoute.canPopOf(context) ?? false;
      return Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          StreamlineAppBar(
            titleSpacing: side,
            // The band runs across the window, its name and keys keep to the
            // page: the bar begins 10 in and ends 12 in, after a gap of 6.
            leading: back
                ? Padding(
                    padding: EdgeInsetsDirectional.only(start: side - 10),
                    child: StreamlineIconButton(
                      icon: const StreamlineIcon(StreamlineIcons.back),
                      semanticLabel: 'Back',
                      onPressed: () => Navigator.of(context).pop(),
                    ),
                  )
                : null,
            title: Text(title),
            actions: [
              ...actions,
              if (actions.isNotEmpty && side > 20) SizedBox(width: side - 18),
            ],
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: EdgeInsets.symmetric(horizontal: side, vertical: 20),
              child: body,
            ),
          ),
        ],
      );
    },
  );
}

class KitchenPage extends StatefulWidget {
  const KitchenPage({super.key});

  @override
  State<KitchenPage> createState() => _KitchenPageState();
}

class _KitchenPageState extends State<KitchenPage> {
  static const timers = [
    ('Bread', 'Upper oven, 220 degrees', '24:00'),
    ('Eggs', 'Six minutes for soft', '6:00'),
    ('Tea', 'The green one', '3:00'),
  ];

  bool running = true;
  String now = 'Bread';
  double heat = 220;

  Future<void> _stop() async {
    final sure = await showStreamlineDialog<bool>(
      context: context,
      builder: (context) => StreamlineDialog(
        title: Text('Stop “$now”?'),
        content: const Text('It begins again with its full time.'),
        actions: [
          StreamlineButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Go on'),
          ),
          StreamlineButton.primary(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Stop'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => running = false);
    showStreamlineToast(
      context,
      Text('“$now” has stopped'),
      actionLabel: const Text('Undo'),
      onAction: () => setState(() => running = true),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = StreamlineTheme.of(context);
    final clock = StreamlineCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text(now, style: theme.textTheme.heading),
          StreamlineReadout(lit: running, child: const Text('18:42')),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: StreamlineButton.primary(
                  onPressed: () => setState(() => running = !running),
                  child: Text(running ? 'Pause' : 'Go on'),
                ),
              ),
              Expanded(
                child: StreamlineButton(
                  onPressed: running ? _stop : null,
                  child: const Text('Stop'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    final oven = StreamlineCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text('Oven', style: theme.textTheme.heading),
          StreamlineSlider(
            semanticLabel: 'Heat',
            min: 50,
            max: 250,
            value: heat,
            onChanged: (next) => setState(() => heat = next),
          ),
          Text(
            '${heat.round()} degrees, warm in nine minutes',
            style: theme.textTheme.small.copyWith(color: theme.colors.inkSoft),
          ),
        ],
      ),
    );
    final list = StreamlineListGroup(
      header: const Text('Timers'),
      children: [
        for (final (name, note, time) in timers)
          StreamlineListTile(
            title: Text(name),
            subtitle: Text(note),
            trailing: Text(time),
            selected: name == now,
            onTap: () => setState(() => now = name),
          ),
      ],
    );
    return AppPage(
      title: 'Kitchen',
      body: MediaQuery.sizeOf(context).width >= 1024
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 24,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 20,
                    children: [clock, oven],
                  ),
                ),
                Expanded(child: list),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 20,
              children: [clock, list, oven],
            ),
    );
  }
}
```

- Keep `AppPage` for every page of the app: the bar's name and keys and the body stand on one margin at every width. A page
  without `StreamlineScaffold` round it ends in a `SafeArea` with `top: false`, clear of the home bar.
- Because the body scrolls, its height has no end: a `Row` in it keeps `crossAxisAlignment: CrossAxisAlignment.start`.
- The act stands by what it acts on, as in the card above, or at the end of `StreamlineAppBar`, in `actions:`. A form has
  its Save under the last field.
- Two to five main places: `StreamlineScaffold` with the chosen page as `body:`. It is a bar on a phone, a rail from 600 and
  a sidebar from 1024.
- `device: StreamlineDevice.adaptive(context)` on `StreamlineApp` makes buttons 40 high and fields 42 on a computer; without it
  they are 48 and 50 high on every device. `StreamlineDevice.mobile` is for a till or a screen on a wall.
- Another page: `Navigator.of(context).push(StreamlinePageRoute<void>(builder: (context) => const KitchenPage()))`.
- A form is checked when it is sent, not while someone types: the button looks at the answers and gives
  `StreamlineTextField` its `errorText:`; the next edit takes it away.

## Choices

| A page of settings | `StreamlineListGroup` for each subject, a `StreamlineListTile` for each setting with a `StreamlineSwitch` as `trailing:` | a `StreamlineCard` for each setting |
| Fields of a form | `StreamlineTextField` with its `label:`; any other control under a label in a `StreamlineField` | a `Text` over a control |
| The one value a page is about | `StreamlineReadout`: lit while it runs | large plain text |
| A figure among others | `StreamlineStat` | several `StreamlineReadout` side by side |
| A key that opens or shows something | `StreamlineButton`, or `StreamlineButton.chrome` for one tool beside a readout | `StreamlineButton.primary` |
| An icon before each row | `StreamlineSocket` as `leading:` of `StreamlineListTile` | a coloured square |

## Rules

Each rule has a way to check it.

1. **Everything is a thing.** A key sinks, a rocker tips, a lamp lights; nothing lifts, grows or slides under a finger.
   *Check: no `AnimatedScale`, no shadow that grows, no ripple.*
2. **One key in the accent.** `StreamlineButton.primary` is the page's act, cast in colour. Every other is
   `StreamlineButton`, or `StreamlineButton.text` for the least. Keys side by side have one height and their words on one
   line. *Check: at most one can be seen; an open dialog counts as a page of its own.*
3. **One lamp.** Warm light stands behind what runs, what is on and what has the keyboard. *Check: turn everything off; the
   page has no light left.*
4. **Chrome is an edge, not a surface.** It runs round enamel as the parts draw it. *Check: no panel, card or bar of your own
   in chrome, and no `Gradient`.*
5. **One readout.** `StreamlineReadout` holds what its page is about. *Check: at most one can be seen.*
6. **No panel in a panel.** A `StreamlineListGroup` is one already, and no `StreamlineCard` stands in another. *Check:
   follow each one down.*
7. **Text styles by role.** `theme.textTheme.heading` for a panel's name, `theme.textTheme.body` to read,
   `theme.textTheme.small` for a note. The capitals of the bar come by themselves: write “Kitchen”, not “KITCHEN”. Quieter
   words take `theme.colors.inkSoft`. *Check: no `TextStyle(`, no text typed in capitals.*
8. **Its own distances.** 20 between panels and round the page, 24 between two columns, 16 in a panel, 12 between keys side by
   side. *Check: outside `AppPage` no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or
   `Column`.*
9. **A width for reading.** `AppPage` holds a page of several parts to 1200, and with 760 a form, settings or one list.
   *Check at 1440: no field is wider than 760, and no page of several parts is one narrow column beside an empty half.*

## Never

- No rivets, no wings, no speed lines of your own: the bar has them.
- No sepia, no worn paper, no old photographs as decoration: it is new, only from then.
- No second colour for keys.

## Check

- [ ] The nine rules above, each by its own check.

## Theme

StreamlineTheme.of(context)

## App in the test

## More parts

### Page
- StreamlineApp: The app itself: the look in light and dark mode, page motion, toasts.
- StreamlinePageRoute: Pushes a page.
- StreamlineDestination: One place of the app shell.
- StreamlineEffects: How much the chrome shines, for the whole app.
- StreamlineSeat: Tells the parts on a panel of your own that they sit in the enamel.

### Instruments
- StreamlineReadout: A value behind glass, its figures lit from behind: a time, a count.
- StreamlineSocket: A small seat holding an icon, before a row.
- StreamlineIcon: An icon in even strokes with round ends.

### Rows and forms
- StreamlineField: Any control with its label over it and its help or error under it.
- StreamlineDateField: A day typed in a form.
- StreamlineTimeField: A time typed in its parts.
- StreamlineTagInput: A field that gathers words as tags.
- StreamlineHoldToConfirm: A key held down until it is lit through, for what can't be undone.

### Over the page
- showStreamlineDialog: Opens a dialog and waits for its answer.
- StreamlineSheet: The plate of a bottom sheet: a grip, a title, its content.
- StreamlineSideSheet: The plate of a side sheet.
- StreamlineContextMenu: Commands on a right click or a long press.
