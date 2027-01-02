# Navigation rail: `Win95NavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`Win95NavigationBar`](navigation-bar.md) on a phone.
- [`Win95NavigationDrawer`](navigation-drawer.md) for more places, or longer names.
- [`Win95Scaffold.branches`](app-shell.md) to change between them as the window changes.

## How it is made

`Win95NavigationRail(…)`

- `required List<Win95Destination> destinations`: The pages.
- `required int selectedIndex`: The index of the page that shows.
- `required ValueChanged<int>? onDestinationSelected`: Called with the index of a page that the user presses.
- `Widget? leading`: Something above the buttons.
- `Widget? trailing`: Something at the bottom of the column.
- `double width = 80`: Its width.

Used with it: [`Win95Destination`](page.md), [`Win95Icon`](page.md).

## Navigate along a rail

Choose Search on the rail, and the page beside it changes. Then go back to Home.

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
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Win95NavigationRail(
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
