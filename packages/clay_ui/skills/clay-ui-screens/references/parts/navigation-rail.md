# Navigation rail: `ClayNavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`ClayNavigationBar`](navigation-bar.md) on a phone.
- [`ClaySidebar`](navigation-drawer.md) for more places, or longer names.
- [`ClayScaffold`](app-shell.md) to change between them as the window changes.

## How it is made

`ClayNavigationRail(…)`

- `required List<ClayDestination> destinations`: The destinations, in order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the pressed destination.
- `Widget? leading`: A widget at the top, such as a logo or a button.

## Its pieces

`ClayDestination(…)`: A destination of an app, for a `ClayNavigationBar`, a `ClayNavigationRail`, a `ClaySidebar` or a `ClayScaffold`.

- `required Widget icon`: The icon.
- `required Widget label`: The label.
- `Widget? selectedIcon`: The icon while the destination is selected; null uses `icon`.

## Navigate along a rail

Choose Search on the rail, and the page beside it changes. Then go back to Home.

```dart
import 'package:clay_ui/clay_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    ClayDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
    ClayDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ClayNavigationRail(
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
