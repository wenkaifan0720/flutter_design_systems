# Navigation drawer: `MacOs9NavigationDrawer`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`MacOs9NavigationRail`](navigation-rail.md) for a few places with short names.
- [`MacOs9NavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`MacOs9Tree`](tree-view.md) for folders within folders.

## How it is made

`MacOs9NavigationDrawer(…)`

- `required List<MacOs9NavigationSection> sections`: The groups of pages.
- `required int selectedIndex`: The index of the page that shows, counted through all groups.
- `required ValueChanged<int>? onDestinationSelected`: Called with the index of a page that the user presses, counted through all groups.
- `Widget? header`: Something above the list, such as the name of the app.
- `Widget? footer`: Something below the list, such as the account.
- `double width = 190`: Its width.

## Its pieces

`MacOs9NavigationSection(…)`: Pages that belong together in a `MacOs9NavigationDrawer`.

- `Widget? title`: The name of the group.
- `required List<MacOs9Destination> destinations`: Its pages.

Used with it: [`MacOs9Destination`](page.md), [`MacOs9Icon`](page.md).

## Choose from a sidebar

Choose Home or Search in the open drawer. The page below names the place that is open.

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
```
