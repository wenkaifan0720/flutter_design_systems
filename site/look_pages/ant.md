On a phone it follows Ant Design Mobile. It suits a tool that people work with all day, such as an admin panel or a back office.

## Build an app

`AntApp` takes the place of `MaterialApp`; for a router there is `AntApp.router`. To keep your `MaterialApp`, put an `AntHost` in its `builder:`.

`AntLayout` is the frame of an app. A wide window shows the `header` and the `sider`, a phone the `navBar` and the `tabBar`, so give it all of them:

```dart
AntLayout(
  sider: AntSider(child: menu),
  header: header,
  navBar: const AntNavBar(title: Text('Tasks')),
  tabBar: tabs,
  child: page,
)
```

`AntLayout.branches` makes the list at the side and the bar from one list of main pages. Each of them keeps the pages that were opened from it:

```dart
AntLayout.branches(
  items: const [
    AntTabBarItem(label: 'Tasks', icon: AntIcon(AntIcons.checkOutlined)),
    AntTabBarItem(label: 'Team', icon: AntIcon(AntIcons.teamOutlined)),
  ],
  selectedIndex: place,
  onChanged: (index) => setState(() => place = index),
  branches: [(context) => const TasksPage(), (context) => const TeamPage()],
)
```

Keep a page at most 1200 wide, and a form at most 760. To check fields, put Flutter's `Form` around an `AntForm`. Say what happened with `showAntMessage`, keep `AntAlert` for what must stay on the page, and ask with `showAntConfirm` before something that can't be undone.

## On a computer, a tablet and a phone

Ant Design has one library for the web and another for phones. This package has both, and a tablet gets the web's in its large size. Say once that each device gets its own:

```dart
AntApp(
  device: AntDevice.adaptive(context),
  home: const OrdersPage(),
)
```

- `AntDevice.desktop` has the web's components: controls 32 high, words of 14, menus and calendars at their button.
- `AntDevice.tablet` has the same components with controls 40 high, as a finger needs them, and words of 16 in fields and buttons.
- `AntDevice.mobile` has those of Ant Design Mobile: larger rows, wheels to choose from, and sheets.

The code is the same for all three:

```dart
AntSelect<String>(
  labelText: 'Paper size',
  options: const [
    AntSelectOption(value: 'A4', label: 'A4'),
    AntSelectOption(value: 'A5', label: 'A5'),
  ],
  value: paper,
  onChanged: choose,
)
```

A phone's browser is a phone, and a narrow window on a computer is still a computer's. Without `device` the width of the window decides: under 600 logical pixels the components are the phone's, above them the computer's. To keep one of the three everywhere, set it on the app or in the theme, `AntThemeData.light(device: AntDevice.desktop)`.

Above every preview on these pages are all three. Here is the example app [on a tablet](../../stint/?look=ant&width=834) and [on a phone](../../stint/?look=ant&width=390).

## Choose the colour

The main colour is blue at first. Take one of Ant Design's hues or a colour of your own. The lighter and darker steps are made from it, as in Ant Design. Set it in the `theme` and the `darkTheme` of `AntApp`:

```dart
AntThemeData.light(primary: AntHue.purple.color)

AntThemeData.light(primary: const Color(0xFF00857A))
```

## Show more on a page

For pages with many rows, choose the compact sizes. Controls become 28 high in place of 32, and text and spacing shrink with them.

```dart
AntThemeData.light(density: AntDensity.compact)
```

## Change the rest

A component's `style` changes only that component. In the theme, a style changes all components of its kind:

```dart
// Every card.
AntThemeData.light(
  cardStyle: AntStyle.from(
    borderRadius: BorderRadius.circular(4),
  ),
)

// One card.
AntCard(
  style: AntStyle.from(
    backgroundColor: const Color(0xFFFAFAFA),
  ),
  title: const Text('Harbour film'),
)
```

## Make a component of your own

`RawButton` is a press area that draws nothing: it works with a finger, a mouse, the keyboard and a screen reader, and gives your builder its states. `AntSurface` draws the box that an `AntFace` describes, with its focus ring, and fades to a new one by itself.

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
    final theme = AntTheme.of(context), c = theme.colors;
    return RawButton(
      onPressed: onPressed,
      semanticSelected: chosen,
      builder: (context, states, _) {
        final off = states.contains(WidgetState.disabled);
        return AntSurface(
          face: AntFace(
            fill: off
                ? c.fillTertiary
                : chosen
                ? c.primary.bg
                : c.container,
            line: off
                ? c.border
                : states.contains(WidgetState.pressed)
                ? c.primary.active
                : chosen || states.contains(WidgetState.hovered)
                ? c.primary.base
                : c.border,
            radius: theme.corners.lg,
            focus: states.contains(WidgetState.focused),
          ),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              seat,
              style: theme.textTheme.large.copyWith(
                color: off ? c.textQuaternary : c.text,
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
- A line around the control shows the focus.
- Pages work up to a text size of 200 %: controls get taller.
- The area that takes a tap is at least 40 by 40; `RawTapTargetScope` makes it larger.

In a widget test that draws text, load the fonts first: `setUpAll(antLoadFonts)`.