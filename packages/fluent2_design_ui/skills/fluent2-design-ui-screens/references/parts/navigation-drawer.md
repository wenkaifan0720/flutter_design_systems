# Navigation drawer: `Fluent2NavigationDrawer`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`Fluent2NavigationRail`](navigation-rail.md) for a few places with short names.
- [`Fluent2NavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`Fluent2Tree`](tree-view.md) for folders within folders.

## How it is made

`Fluent2NavigationDrawer(…)`

- `required List<Fluent2NavItem> items`: The destinations, in order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the pressed destination.
- `List<Fluent2NavItem> footer = const []`: The destinations at the bottom, such as Settings, which stay in view.
- `Widget? search`: A search field above the destinations, such as a `Fluent2SearchBox`.
- `Fluent2ShellAction? action`: The app's main action, a button above the destinations.
- `Widget? brand`: The app's name at the top; hidden while `collapsed`.
- `bool collapsed = false`: Whether it is a narrow rail that shows only icons.
- `VoidCallback? onToggle`: Called when the menu button is pressed, to change `collapsed`; null hides the button.
- `bool profileCurrent = false`: Whether the account at the bottom is selected instead of a destination.
- `bool noneCurrent = false`: Whether no destination is selected, as on a page that isn't one of them.
- `bool solid = false`: Whether it uses a neutral surface colour instead of the page colour, as over a photo or a video.

## Its pieces

`Fluent2NavDestination(…)`: A destination with a heading, a badge, or a group of destinations in it.

- `required Widget icon`: The icon.
- `required String label`: The label, also the name for a screen reader.
- `Widget? selectedIcon`: The icon while selected; when null, `icon` is drawn filled, or on Windows as it is.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `String? heading`: The heading above it, for it and those that follow.
- `bool divider = false`: Whether a line stands above it.
- `Widget? badge`: Shown at its end, or on its icon in the rail and the tab bar, such as a `Fluent2Badge`.
- `List<Fluent2NavItem> children = const []`: The destinations in it, which may be groups too.

`Fluent2NavItem(icon, label, selectedIcon, labelWidget)`: A destination in the tab bar or the navigation pane.

- `Widget icon`: The icon.
- `String label`: The label, also the name for a screen reader.
- `Widget? selectedIcon`: The icon while selected; when null, `icon` is drawn filled, or on Windows as it is.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.

Used with it: [`Fluent2Badge`](badge.md), [`Fluent2BadgeSize`](badge.md), [`Fluent2SearchBox`](search-field.md), [`Fluent2ShellAction`](page.md).

## Choose from a sidebar

Choose Home or Search in the open drawer. The page below names the place that is open.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    Fluent2NavItem(Icon(Fluent2Icons.home), 'Home'),
    Fluent2NavItem(Icon(Fluent2Icons.search), 'Search'),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Fluent2NavigationDrawer(
              items: destinations,
              selectedIndex: selected,
              onDestinationSelected: (next) => setState(() => selected = next),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(selected == 0 ? 'Home page' : 'Search page'),
      ],
    ),
  );
}
```

## Put places in groups

Press Mail to close its group and to open it again. The arrow keys go from row to row: Right opens a group, Left closes it. The button at the top makes the sidebar narrow; there Mail shows its places in a list beside it, and Escape closes that.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class GroupDestinations extends StatefulWidget {
  const GroupDestinations({super.key});
  @override
  State<GroupDestinations> createState() => _GroupDestinationsState();
}

class _GroupDestinationsState extends State<GroupDestinations> {
  int selected = 1;
  bool collapsed = false;
  static const names = ['Home', 'Inbox', 'Sent', 'Reports', 'Settings'];

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Fluent2NavigationDrawer(
        collapsed: collapsed,
        onToggle: () => setState(() => collapsed = !collapsed),
        search: Fluent2SearchBox(onChanged: (_) {}),
        items: const [
          Fluent2NavItem(Icon(Fluent2Icons.home), 'Home'),
          Fluent2NavDestination(
            icon: Icon(Fluent2Icons.mail),
            label: 'Mail',
            children: [
              Fluent2NavDestination(
                icon: Icon(Fluent2Icons.archive),
                label: 'Inbox',
                badge: Fluent2Badge(3, size: Fluent2BadgeSize.small),
              ),
              Fluent2NavItem(Icon(Fluent2Icons.send), 'Sent'),
            ],
          ),
          Fluent2NavDestination(
            icon: Icon(Fluent2Icons.document),
            label: 'Reports',
            heading: 'Work',
          ),
        ],
        footer: const [Fluent2NavItem(Icon(Fluent2Icons.settings), 'Settings')],
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
      Expanded(child: Center(child: Text('${names[selected]} page'))),
    ],
  );
}
```
