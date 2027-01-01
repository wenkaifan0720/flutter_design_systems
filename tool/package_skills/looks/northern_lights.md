---
look: northern_lights
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the northern_lights_ui package, the Northern Lights design system: which component to
  use for what, its exact names and parameters, how a page is put together on a phone and a desktop, in light and dark, and a
  checklist to finish with. Use it whenever a Flutter app depends on northern_lights_ui or imports
  package:northern_lights_ui/northern_lights_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard,
  navigation or theme is to be made, changed or reviewed.
fontLoader: auroraLoadFonts
lists:
  AuroraTextTheme: theme.textTheme.body
  AuroraColors: theme.colors.inkMuted
  AuroraTone: AuroraTone.success
  AuroraIcons: AuroraIcon(AuroraIcons.add)
---

## Intro

Northern Lights is neutral grey with coloured light at the edges: under the mouse, where something is pressed, and at the
lower edge of what is chosen, running or in use. The rest of the page is grey.

## Set up

```sh
flutter pub add northern_lights_ui
```

```dart
import 'dart:math' as math;

import 'package:northern_lights_ui/northern_lights_ui.dart';

void main() => runApp(
  AuroraApp(
    title: 'Renders',
    debugShowCheckedModeBanner: false,
    theme: AuroraThemeData.light(),
    darkTheme: AuroraThemeData.dark(),
    home: const RendersPage(),
  ),
);
```

`AuroraApp` is the whole app: light and dark mode, page transitions, toasts and the texts of all components. Put no
other app widget around it. The colours of the light are `lights:` on `AuroraThemeData.light` and
`AuroraThemeData.dark`: `AuroraLights.boreal` by default, `AuroraLights.dusk`, `AuroraLights.fjord` and three more, or
an `AuroraLights` of your own. How much light there is, is `effects:` on both: `AuroraEffects.full` by default,
`AuroraEffects.quiet` for less.

Icons are `AuroraIcon(AuroraIcons.play)`.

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
      return Column(
        children: [
          Padding(
            // The bar has 20 of its own.
            padding: EdgeInsets.symmetric(horizontal: side - 20),
            child: AuroraAppBar(title: Text(title), actions: actions),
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

class RendersPage extends StatefulWidget {
  const RendersPage({super.key});

  @override
  State<RendersPage> createState() => _RendersPageState();
}

class _RendersPageState extends State<RendersPage> {
  final waiting = [
    ('Night ferry', 'Two minutes, for the cinema'),
    ('Rooftops', 'Forty seconds, for phones'),
    ('Interview, uncut', 'An hour, for the archive'),
  ];

  bool running = true;
  String size = '4K';
  double power = .7;

  Future<void> _stop() async {
    final sure = await showAuroraDialog<bool>(
      context: context,
      builder: (context) => AuroraDialog(
        title: const Text('Stop this render?'),
        content: const Text('What is done so far is thrown away.'),
        actions: [
          AuroraButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Go on'),
          ),
          AuroraButton(
            isDestructiveAction: true,
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Stop'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(() => running = false);
    showAuroraToast(context, const Text('The render has stopped'));
  }

  void _remove(int i) {
    final film = waiting[i];
    setState(() => waiting.removeAt(i));
    showAuroraToast(
      context,
      Text('${film.$1} is off the list'),
      actionLabel: const Text('Undo'),
      onAction: () => setState(() => waiting.insert(i, film)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = AuroraTheme.of(context);
    final now = AuroraCard(
      running: running,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text(
            running ? 'Rendering now' : 'Stands still',
            style: theme.textTheme.secondary.copyWith(
              color: theme.colors.inkMuted,
            ),
          ),
          Text('Harbour, the long cut', style: theme.textTheme.headline),
          const AuroraProgressBar(value: .64, semanticLabel: 'Rendered'),
          Text('Scene 14 of 22, twelve minutes left', style: theme.textTheme.body),
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: AuroraButton.primary(
                  icon: AuroraIcon(
                    running ? AuroraIcons.pause : AuroraIcons.play,
                  ),
                  onPressed: () => setState(() => running = !running),
                  child: Text(running ? 'Pause' : 'Go on'),
                ),
              ),
              Expanded(
                child: AuroraButton(
                  icon: const AuroraIcon(AuroraIcons.stop),
                  onPressed: running ? _stop : null,
                  child: const Text('Stop'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
    final settings = AuroraCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Text('For the next one', style: theme.textTheme.heading),
          AuroraField(
            labelText: 'Size',
            child: AuroraSegmentedButton<String>(
              expand: true,
              semanticLabel: 'Size',
              value: size,
              segments: const [
                AuroraSegment(value: 'HD', label: 'HD'),
                AuroraSegment(value: '4K', label: '4K'),
                AuroraSegment(value: '8K', label: '8K'),
              ],
              onChanged: (next) => setState(() => size = next),
            ),
          ),
          AuroraField(
            labelText: 'Power it may take',
            child: AuroraSlider(
              semanticLabel: 'Power it may take',
              value: power,
              onChanged: (next) => setState(() => power = next),
            ),
          ),
        ],
      ),
    );
    final list = AuroraListGroup(
      header: const Text('Waiting'),
      children: [
        if (waiting.isEmpty)
          const AuroraListTile(title: Text('Nothing waits')),
        for (final (i, (name, note)) in waiting.indexed)
          AuroraListTile(
            title: Text(name),
            subtitle: Text(note),
            trailing: AuroraIconButton.plain(
              icon: const AuroraIcon(AuroraIcons.close),
              semanticLabel: 'Take $name off the list',
              onPressed: () => _remove(i),
            ),
          ),
      ],
    );
    return AppPage(
      title: 'Renders',
      body: MediaQuery.sizeOf(context).width >= 1024
          ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 24,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 20,
                    children: [now, settings],
                  ),
                ),
                Expanded(child: list),
              ],
            )
          : Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 20,
              children: [now, list, settings],
            ),
    );
  }
}
```

- Use `AppPage` for every page of the app: the bar and the body have the same margin at every width, and the bar is below
  the clock. A page without an `AuroraScaffold` around it ends in a `SafeArea` with `top: false`, above the home bar.
- The body scrolls, so it has no fixed height: a `Row` in it keeps `crossAxisAlignment: CrossAxisAlignment.start`.
- A button is beside what it is for, as in the card above, or at the end of `AuroraAppBar`, in `actions:`. A form has
  its Save button below the last field.
- Two to five main pages: `AuroraScaffold.branches` with a page for each. It is a bar on a phone, a rail on a tablet and
  a sidebar on a desktop.
- On a computer buttons are 38 high and fields 42; on a phone and a tablet buttons are 44 high and fields 46. That comes by itself. Set `device: AuroraDevice.mobile` on `AuroraApp` only for a till
  or a screen on a wall.
- Another page: `Navigator.of(context).push(AuroraPageRoute<void>(builder: (context) => const RendersPage()))`. The back
  button comes by itself.
- A form is checked when it is sent: `AuroraTextField` takes a `validator:`, the fields are in Flutter's `Form` with a
  `GlobalKey<FormState>` as its key, and the button calls `form.currentState!.validate()`. Each error is then shown at
  its field.

## Choices

| What runs now (a timer, a render, a call) | `AuroraCard(running: true)`, one on a page, with a text that says so | a coloured card, a glow of your own |
| Rows | `AuroraListGroup` with `AuroraListTile` | an `AuroraCard` with a `Column` of texts |
| A page of settings | `AuroraListGroup` for each subject, an `AuroraListTile` for each setting with an `AuroraSwitch` as `trailing:` | an `AuroraCard` for each setting |
| Fields of a form | `AuroraTextField` with its `labelText:`; any other control with a label in an `AuroraField` | a `Text` over a control |
| A state | `AuroraTag` with a word; `active: true` on `AuroraTag` for what goes on now | a coloured word |
| Other colours of light | `lights:` on `AuroraThemeData.light` and `AuroraThemeData.dark` | a colour on each component |

## Rules

Each rule has a way to check it.

1. **Light means that something is happening.** Colour is at the edge of what is chosen, running or in use, and the
   components put it there. *Check: without what is chosen and what is running, the page is grey but for its main button.*
2. **Greys without a tint.** The page, the panels and the controls take their greys from the theme. *Check: no
   `Color(0x`, no `Gradient`, no coloured icon.*
3. **One main button.** `AuroraButton.primary` or `AuroraIconButton.primary` is for the main action of the page. All
   others are an `AuroraButton`, or an `AuroraButton.text` for the least important. Buttons beside each other have the
   same height and their labels on one line. *Check: at most one can be seen; an open dialog counts as a page of its own.*
4. **One running card.** `running: true` is for one `AuroraCard`, and only while something is running in it. *Check:
   stop it; the card is as grey as the others.*
5. **Text beside the light.** What is lit also says in a text what it is, for people who can't see the light or have it
   off. *Check: read the page with `AuroraEffects.plain` in the theme; every state is still clear.*
6. **One panel, not two.** No `AuroraCard` is in an `AuroraCard`, and an `AuroraListGroup` is a panel already.
   *Check: look into each panel for another one.*
7. **Text styles for their purpose.** `theme.textTheme.headline` for the title of a page, `theme.textTheme.heading` for
   that of a panel, `theme.textTheme.body` for text, `theme.textTheme.secondary` for a note, `theme.textTheme.display`
   for a large number. Text that is less important has `theme.colors.inkMuted`. *Check: no `TextStyle(`. *
8. **The same spaces everywhere.** 20 between panels and around the page, 24 between two columns, 16 in a panel, 12
   between buttons beside each other. *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.
   *
9. **A width for reading.** `AppPage` is at most 1200 wide for a page of several panels, and 760 for a form, settings or
   one list. *Check at 1440: no field is wider than 760, and no page of several panels is one narrow column beside an
   empty half.*

## Never

- No glow, no coloured shadow and no gradient of your own: the components have the light.
- No picture of a sky behind the page: the background is grey.
- No title in capitals.

## Check

- [ ] The nine rules above, each with its check.

## Theme

AuroraTheme.of(context)

## App in the test



## More parts

### Page
- AuroraApp: The whole app, with light and dark mode, page transitions and toasts.
- AuroraPageRoute: Opens a page with the `Navigator`.
- AuroraDestination: A page of the app's navigation.

### Light
- AuroraEffects: The settings of the light: how bright it is, how far it reaches, how it moves.
- AuroraLights: The colours of the light. Six sets come with the package.
- AuroraSurface: A box with light at its edge, for a component of your own.
- AuroraIcon: An icon.

### Rows and forms
- AuroraField: A label, a help text and an error text for a control of your own.
- AuroraDateField: A field for typing a date.
- AuroraHoldToConfirm: A button that is held, for what can't be undone.

### Over the page
- showAuroraDialog: Opens a dialog and returns what it was closed with.
- AuroraSheet: A sheet at the bottom, with a title and buttons.
- AuroraSideSheet: A sheet at the side.
- AuroraContextMenu: A menu that opens with a right click or a long press.
