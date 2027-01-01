# Navigation drawer in Fluent

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/fluent2.md) for a few places with short names.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/fluent2.md) on a phone, for three to five places.
- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/fluent2.md) for folders within folders.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Choose from a sidebar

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

void main() => runApp(
  const Fluent2App(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Put places in groups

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

void main() => runApp(
  const Fluent2App(
    home: Center(child: GroupDestinations()),
  ),
);
```

## Parameters

- `items`: The destinations, in order.
- `selectedIndex`: The index of the selected destination.
- `onDestinationSelected`: Called with the index of the pressed destination.
- `footer`: The destinations at the bottom, such as Settings, which stay in view.
- `search`: A search field above the destinations, such as a `Fluent2SearchBox`.
- `collapsed`: Whether it is a narrow rail that shows only icons.
- `onToggle`: Called when the menu button is pressed, to change `collapsed`; null hides the button.

API: [Fluent2NavigationDrawer](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2NavigationDrawer-class.html)

## Shared behaviour

- **Keyboard and focus.** A drawer that opens over the page takes the focus, and Escape closes it. The focus then goes back to where it was.
- **Screen readers.** Each place is read with its label and whether it is open.
- **Direction and type.** The drawer is at the reading start, on the right in right-to-left text.
