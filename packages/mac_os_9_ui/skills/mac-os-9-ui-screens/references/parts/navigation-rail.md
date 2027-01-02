# Navigation rail: `MacOs9NavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`MacOs9NavigationBar`](navigation-bar.md) on a phone.
- [`MacOs9NavigationDrawer`](navigation-drawer.md) for more places, or longer names.
- [`MacOs9Scaffold.branches`](app-shell.md) to change between them as the window changes.

## How it is made

`MacOs9NavigationRail(…)`

- `required List<MacOs9Destination> destinations`: The pages.
- `required int selectedIndex`: The index of the page that shows.
- `required ValueChanged<int>? onDestinationSelected`: Called with the index of a page that the user presses.
- `Widget? leading`: Something above the buttons.
- `Widget? trailing`: Something at the bottom of the column.
- `double width = 84`: Its width.

Used with it: [`MacOs9Destination`](page.md), [`MacOs9Icon`](page.md).

## Navigate along a rail

Choose Search on the rail, and the page beside it changes. Then go back to Home.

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
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MacOs9NavigationRail(
          destinations: destinations,
          selectedIndex: selected,
          onDestinationSelected: (next) => setState(() => selected = next),
        ),
        Expanded(
          child: Center(
            child: Text(selected == 0 ? 'Home page' : 'Search page'),
          ),
        ),
      ],
    ),
  );
}
```
