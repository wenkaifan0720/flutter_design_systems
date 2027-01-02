# Navigation drawer in Mac OS 9

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/mac_os_9.md) for a few places with short names.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/mac_os_9.md) on a phone, for three to five places.
- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/mac_os_9.md) for folders within folders.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Choose from a sidebar

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    MacOs9Destination(icon: MacOs9Icon(MacOs9Icons.home), label: 'Home'),
    MacOs9Destination(icon: MacOs9Icon(MacOs9Icons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: MacOs9NavigationDrawer(
              sections: const [
                MacOs9NavigationSection(destinations: destinations),
              ],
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
  const MacOs9App(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Parameters

- `sections`: The groups of pages.
- `selectedIndex`: The index of the page that shows, counted through all groups.
- `onDestinationSelected`: Called with the index of a page that the user presses, counted through all groups.
- `header`: Something above the list, such as the name of the app.
- `footer`: Something below the list, such as the account.
- `width`: Its width.

API: [MacOs9NavigationDrawer](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9NavigationDrawer-class.html)

## Parameters of MacOs9NavigationSection

- `title`: The name of the group.
- `destinations`: Its pages.

API: [MacOs9NavigationSection](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9NavigationSection-class.html)

## Shared behaviour

- **Keyboard and focus.** A drawer that opens over the page takes the focus, and Escape closes it. The focus then goes back to where it was.
- **Screen readers.** Each place is read with its label and whether it is open.
- **Direction and type.** The drawer is at the reading start, on the right in right-to-left text.
