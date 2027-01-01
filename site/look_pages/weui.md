Text is large, and the main button is green. It suits a short task on a phone, such as a booking, a payment or a form.

## Build an app

`WeApp` takes the place of `MaterialApp`; for a router there is `WeApp.router`. To keep your `MaterialApp`, put a `WeHost` in its `builder:`.

`WeScaffold` is the frame of an app. It shows the main pages in a bar at the bottom of a phone and at the side from 640 logical pixels wide. With `WeScaffold.branches` each main page has a `Navigator` of its own, so the pages opened from it stay open.

A page that scrolls is a `CustomScrollView` with a `WeSliverAppBar` and a `WeSliverPage`. Its content is at most 1200 wide; give both `maxWidth: 760` for a form. Text and controls that are not in a group need 16 at the sides.

Give a page one `WeButton.primary`, in the middle and not from side to side. `showWeToast` is for what went well; say what went wrong beside the field or in a `WeDialog`. `WeTextField` takes part in Flutter's `Form`.

## Rows from edge to edge

Put rows and fields in a `WeListGroup`. On a phone it reaches both edges of the window by itself, so the page needs no margin of its own. In a wide window the same group is a block with round corners.

```dart
WeListGroup(
  header: const Text('Delivery'),
  children: [
    WeTextField(labelText: 'Name', controller: name),
    WeListTile(
      title: const Text('Address'),
      trailing: const Text('Mill Street 4'),
      onTap: chooseAddress,
    ),
  ],
)
```

## On a computer, a tablet and a phone

The controls have two sizes: fields and rows 44 high with text of 15 on a computer, and fields and rows 56 high with text of 17 on a phone and a tablet. Say once that each device gets its own. Without it they have the larger size everywhere:

```dart
WeApp(
  device: WeDevice.adaptive(context),
  home: const HomePage(),
)
```

A phone's browser is a phone, and a narrow window on a computer is still a computer's. `WeDevice.mobile` on a computer is for a till or a screen on a wall: a mouse gets the larger sizes too. Whether the main pages are in a bar or at the side depends on the width of the window alone.

## Ask at the bottom of the window

On a phone, choices open at the bottom, near the thumb: `showWeBottomSheet` for a form or a list, `showWeActionSheet` for one of a few actions. In a wide window the same calls show a dialog in the middle, and a menu where somebody clicked.

```dart
showWeActionSheet(
  context: context,
  actions: [
    WeSheetAction('Forward', onPressed: forward),
    WeSheetAction('Delete', isDestructiveAction: true, onPressed: delete),
  ],
)
```

## Care mode

WeUI has a second set of colours for people who read with difficulty. Text is darker, the green is deeper and buttons are easier to see. Give people a switch for it:

```dart
WeThemeData.light(care: true)
```

Somebody whose device asks for more contrast gets it without a switch.

## Another colour

The main button, the open tab and what is switched on are green. For a colour of your own, set `accent` in the `theme` and the `darkTheme` of `WeApp`:

```dart
WeThemeData.light(accent: const Color(0xFF1485EE))
```

## What WeUI doesn't have

WeUI itself has about a third of these components, and it is made for a phone alone: the sizes for a computer are this package's. The others, such as the table, the charts and the calendar for a range of days, are drawn with its colours, lines, corners and sizes. A mouse and a keyboard are new to it too: a row turns a little darker under the mouse, and a line in the colour of the text shows the focus.

## Change the rest

A component's `style` changes only that component. In the theme, a style changes all components of its kind:

```dart
// Every card.
WeThemeData.light(
  cardStyle: WeStyle.from(
    borderRadius: BorderRadius.circular(4),
  ),
)

// One card.
WeCard(
  style: WeStyle.from(
    backgroundColor: const Color(0xFFFAFAFA),
  ),
  child: const Text('Harbour film'),
)
```

`corners` on the theme sets those of buttons and fields.

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `WeSurface` draws the box that a `WeFace` describes, with its focus ring. It takes a new one at once, as WeUI's components do.

A seat to choose:

```dart
class SeatTile extends StatelessWidget {
  const SeatTile({
    super.key,
    required this.seat,
    required this.chosen,
    this.onPressed,
  });

  final String seat;
  final bool chosen;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = WeTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        final on = chosen && !off;
        return WeSurface(
          face: WeFace(
            fill: on ? c.accent : c.card,
            veil:
                states.contains(WidgetState.pressed) ||
                    states.contains(WidgetState.hovered)
                ? c.hover
                : null,
            radius: theme.corners.card,
            focus: states.contains(WidgetState.focused),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.textTheme.heading.copyWith(
                color: off
                    ? c.inkOff
                    : on
                    ? c.onAccent
                    : c.ink,
              ),
            ),
          ),
        );
      },
    );
  }
}
```

## Languages and accessibility

- The components have their texts in 30 languages, and dates and numbers follow. Set `supportedLocales: RawWidgetsLocalizations.supportedLocales`. Names on this page that begin with `Raw` are from ui_core and come with the package.
- To say one text in other words and keep all others in the user's language, extend `DefaultRawWidgetsLocalizations` with its `forLocale` constructor. Load your class with a `LocalizationsDelegate<RawWidgetsLocalizations>` in `localizationsDelegates`.
- Give every control without text a `semanticLabel`.
- A line in the colour of the text shows the focus.
- Pages work up to a text size of 200 %: controls get taller.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(weLoadFonts)`.