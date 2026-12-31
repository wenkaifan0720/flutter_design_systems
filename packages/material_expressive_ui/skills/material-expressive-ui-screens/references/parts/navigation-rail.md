# Navigation rail: `ExpressiveNavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`ExpressiveNavigationBar`](navigation-bar.md) on a phone.
- [`ExpressiveNavigationDrawer`](navigation-drawer.md) for more places, or longer names.
- [`ExpressiveAppShell`](app-shell.md) to change between them as the window changes.

## How it is made

`ExpressiveNavigationRail(…)`

- `required List<ExpressiveNavItem> destinations`: The pages.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the pressed destination.
- `Widget? header`: Something above the destinations, usually an `ExpressiveFloatingActionButton`.
- `bool expanded = false`: Whether the labels are beside the icons and not below them.

Used with it: [`ExpressiveNavItem`](page.md).

## Navigate along a rail

Choose Search on the rail, and the page beside it changes. Then go back to Home.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    ExpressiveNavItem(Icon(ExpressiveSymbols.home), Text('Home')),
    ExpressiveNavItem(Icon(ExpressiveSymbols.search), Text('Search')),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ExpressiveNavigationRail(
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
