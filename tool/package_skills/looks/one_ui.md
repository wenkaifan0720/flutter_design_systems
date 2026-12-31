---
look: one_ui
topic: screens
description: >-
  Builds, changes and checks Flutter screens with the one_design_ui package, the One UI design system: which component to use
  for what, its exact names and parameters, how a page is made for a phone and a desktop, in light and dark mode, and a
  checklist to finish with. Use it whenever a Flutter app depends on one_design_ui or imports
  package:one_design_ui/one_design_ui.dart and any screen, form, list, settings page, dialog, menu, chart, dashboard, navigation
  or theme is to be made, changed or reviewed.
lists:
  OneTextTheme: theme.textTheme.body
  OneColors: theme.colors.inkSoft
  OneTone: OneTone.success
  OneIcons: OneIcon(OneIcons.add)
---

## Intro

One UI is made for one hand: a page starts with its large title in an empty space at the top, so that what people press is in
reach of the thumb. It has white groups with large corners on pale grey, thick sliders, one blue, and buttons above the
bottom of a page.

## Set up

```sh
flutter pub add one_design_ui
```

```dart
import 'package:one_design_ui/one_design_ui.dart';

void main() => runApp(
  OneApp(
    title: 'Rooms',
    debugShowCheckedModeBanner: false,
    home: const RoomPage(),
  ),
);
```

`OneApp` is the whole app: light and dark mode, page transitions, toasts and the texts of all components. Put no other app
widget around it; an app that has to keep its own puts `OneHost` in its `builder:`. For a brand's colour give it two
themes: `OneThemeData.light(colors: OneColors.from(…))` as `theme:` and the dark one as `darkTheme:`.

Icons are `OneIcon(OneIcons.bell)`.

## A page

```dart
class RoomPage extends StatefulWidget {
  const RoomPage({super.key});

  @override
  State<RoomPage> createState() => _RoomPageState();
}

class _RoomPageState extends State<RoomPage> {
  static const lamps = [
    ('Ceiling', 'Warm white', OneIcons.brightness),
    ('Reading lamp', 'Beside the sofa', OneIcons.sun),
    ('Shelf', 'Dims at ten', OneIcons.moon),
  ];

  final on = <String>{'Reading lamp', 'Shelf'};
  double light = .45;
  double warmth = .7;

  Future<void> _off() async {
    final sure = await showOneDialog<bool>(
      context: context,
      builder: (context) => OneDialog(
        title: const Text('Turn everything off?'),
        content: const Text('The heating stays as it is.'),
        actions: [
          OneButton.text(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Cancel'),
          ),
          OneButton.text(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Turn off'),
          ),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    setState(on.clear);
    showOneToast(context, const Text('Everything is off'));
  }

  @override
  Widget build(BuildContext context) {
    final theme = OneTheme.of(context);
    final list = OneListGroup(
      header: const Text('Lamps'),
      children: [
        for (final (name, note, icon) in lamps)
          OneListTile(
            leading: OneIcon(icon),
            title: Text(name),
            subtitle: Text(note),
            trailing: OneSwitch(
              semanticLabel: name,
              value: on.contains(name),
              onChanged: (next) =>
                  setState(() => next ? on.add(name) : on.remove(name)),
            ),
          ),
      ],
    );
    final levels = OneCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text('Brightness', style: theme.textTheme.bodyStrong),
          OneSlider(
            semanticLabel: 'Brightness',
            value: light,
            onChanged: (next) => setState(() => light = next),
          ),
          Text('Warmth', style: theme.textTheme.bodyStrong),
          OneSlider(
            semanticLabel: 'Warmth',
            value: warmth,
            onChanged: (next) => setState(() => warmth = next),
          ),
        ],
      ),
    );
    return OneScreen(
      appBar: OneSliverAppBar(
        title: const Text('Living room'),
        subtitle: Text('${on.length} lamps on'),
      ),
      foot: OneFootButtons(
        children: [
          OneButton(
            onPressed: on.isEmpty ? null : _off,
            child: const Text('All off'),
          ),
          OneButton.primary(
            onPressed: () => setState(() => light = .2),
            child: const Text('Film evening'),
          ),
        ],
      ),
      slivers: [
        SliverToBoxAdapter(
          child: MediaQuery.sizeOf(context).width >= 1024
              ? Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 20,
                  children: [
                    Expanded(child: list),
                    Expanded(child: levels),
                  ],
                )
              : Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 20,
                  children: [list, levels],
                ),
        ),
      ],
    );
  }
}
```

- `OneScreen` scrolls by itself and keeps the bar, the content and the buttons at the bottom in one column, 1200 wide. For a
  form, settings or one list give it `maxWidth: OneScreen.forms`, which is 760. For hundreds of rows put a `OneSliverListGroup`
  among its `slivers:`.
- A page that scrolls has no fixed height: a `Row` in it needs `crossAxisAlignment: CrossAxisAlignment.start`.
- The main action is above the bottom of the page: `OneFootButtons` with one or two buttons as `foot:` of `OneScreen`. The
  bar at the top has only icon buttons.
- Two to five main pages: `OneScaffold.branches` with the first page of each, which keeps the pages opened in it. It is a bar
  at the bottom of a phone, a sidebar with icons from 760 wide, and one with labels from 1100; its `floatingAction:` is a
  `OneFloatingActionButton` beside the bar.
- Another page: `Navigator.of(context).push(OnePageRoute<void>(builder: (context) => const RoomPage()))`. It starts with the
  small title, and the back button comes by itself.
- A form is checked when it is sent: give `OneTextField` a `validator:`, put the fields into Flutter's `Form` with a
  `GlobalKey<FormState>` as its key, and let the button call `form.currentState!.validate()`. Each error is then shown at
  its field.

## Choices

| A page of settings | `OneListGroup` for each subject, `OneListTile` with a `OneSwitch` as `trailing:` | a `OneCard` for each setting |
| A setting that is on or off and has a page of its own | `OneListTile(split: true)`: a press on the text opens the page, and the switch works by itself | two rows |
| The first page of settings | `OneTile` as `leading:` of `OneListTile`, a colour for each subject | `OneTile` in every list |
| A level | `OneSlider`, as wide as its card | `OneNumberField` |
| A search in the content of the page | `OneSearchField(isFloating: true)` as `foot:` of `OneScreen` | `OneSearchField` at the top of a phone |
| Yes or no | `OneDialog` with two `OneButton.text` | `OneButton.primary` in a dialog |
| A page about the person who uses the app (a day, health) | `glow:` on `OneScreen`, once in the app | `glow:` on every page |

## Rules

Each rule has a way to check it.

1. **The top is for looking, the bottom for pressing.** The title is in the empty space of `OneSliverAppBar`; what is pressed
   often is in the lower two thirds. *Check at 402: no button that a page needs is in the top bar.*
2. **One blue button.** The main action of the page is a `OneButton.primary` in `OneFootButtons`, or the
   `OneFloatingActionButton`, never both. The button beside it is a plain `OneButton`. *Check: at most one can be seen.*
3. **White groups on grey.** Rows are in a `OneListGroup`, other things in a `OneCard`; neither has an outline, and no
   group is in a card. *Check: no `Border`, no `BoxShadow`, and no card in a card.*
4. **Only what is above the page has a shadow.** That is the navigation bar, the buttons at the bottom and a dialog; they have
   it by themselves. *Check: scroll; nothing that moves with the page has a shadow.*
5. **Blue is for what is on.** A switch, a slider, what is chosen, the main button. A coloured circle is only for the first
   page of settings. *Check: turn everything off; only the button is blue.*
6. **Large corners.** The components have them. *Check: no `ClipRRect` and no `BorderRadius` of your own except around a
   picture.*
7. **The value is below the title.** A row has a title, and below it in grey what is set now. *Check: no row ends with a
   sentence.*
8. **A text style for each purpose.** `theme.textTheme.bodyStrong` for a title in a card, `theme.textTheme.body` for text,
   `theme.textTheme.secondary` for a note, `theme.textTheme.display` for one large number. Less important text has the colour
   `theme.colors.inkSoft`. *Check: no `TextStyle(`.*
9. **The same spaces everywhere.** 20 between groups, between two columns and between the fields of a form, 12 in a card.
   *Check: no other number in a `SizedBox`, a `Padding` or the `spacing:` of a `Row` or `Column`.*

## Never

- No small title at the top of a first page, and no buttons with text in the bar.
- No arrow at the end of a row that opens a page: One UI has none.
- No name, logo, icon or font of the company: this design system only follows its system.

## Check

- [ ] The nine rules above, each with its check.

## Theme

OneTheme.of(context)

## App in the test

## More parts

### Page
- OneApp: The whole app, with light and dark mode and toasts.
- OneScreen: A page: its bar, its content, and what is above its bottom.
- OneSliverAppBar: The large title in an empty space at the top, which goes away when the page scrolls.
- OneFootButtons: One or two buttons above the bottom of a page.
- OneSliverListGroup: A group for hundreds of rows.
- OnePageRoute: Opens a page with the `Navigator`.
- OnePage: A page in a router's list.
- OneHost: One UI in a MaterialApp or another app widget, in its builder.
- OneDestination: A page of the app's navigation.
- OneFeel: The accent colour, the corners, the empty space at the top and the shadows, for the app or for one component.
- OneIcon: An icon with rounded lines.

### Rows and forms
- OneTile: A small coloured circle with a white icon, for a row that opens a page of settings.
- OneField: A label, a help text and an error for any control.
- OneDateField: A field for typing a day.
- OneHoldToConfirm: A button that is held, for what can't be undone.

### Over the page
- showOneDialog: Opens a dialog and returns what it was closed with.
- OneActionSheet: A short list of actions.
- OneSideSheet: A sheet at the side of the window.
- OneContextMenu: A menu that opens on a right click or a long press.
