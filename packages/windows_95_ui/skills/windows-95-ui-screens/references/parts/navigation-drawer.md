# Navigation drawer: `Win95NavigationDrawer`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`Win95NavigationRail`](navigation-rail.md) for a few places with short names.
- [`Win95NavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`Win95Tree`](tree-view.md) for folders within folders.

## How it is made

`Win95NavigationDrawer(…)`

- `required List<Win95NavigationSection> sections`: The groups of pages.
- `required int selectedIndex`: The index of the page that shows, counted through all groups.
- `required ValueChanged<int>? onDestinationSelected`: Called with the index of a page that the user presses, counted through all groups.
- `Widget? header`: Something above the list, such as the name of the app.
- `Widget? footer`: Something below the list, such as the account.
- `double width = 190`: Its width.

## Its pieces

`Win95NavigationSection(…)`: Pages that belong together in a `Win95NavigationDrawer`.

- `Widget? title`: The name of the group.
- `required List<Win95Destination> destinations`: Its pages.

Used with it: [`Win95Destination`](page.md), [`Win95Icon`](page.md).

## Choose from a sidebar

Choose Home or Search in the open drawer. The page below names the place that is open.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    Win95Destination(icon: Win95Icon(Win95Icons.home), label: 'Home'),
    Win95Destination(icon: Win95Icon(Win95Icons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: Win95NavigationDrawer(
              sections: const [
                Win95NavigationSection(destinations: destinations),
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
