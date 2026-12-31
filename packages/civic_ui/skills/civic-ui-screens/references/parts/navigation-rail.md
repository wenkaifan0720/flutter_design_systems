# Navigation rail: `CivicNavigationBar`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`CivicSideNavigation`](navigation-drawer.md) for more places, or longer names.
- [`CivicAppShell`](app-shell.md) to change between them as the window changes.

## How it is made

`CivicNavigationBar(…)`

- `required List<CivicNavigationDestination> destinations`: The items, in order.
- `required int selectedIndex`: The index of the current item.
- `required ValueChanged<int>? onDestinationSelected`: Called with the index of the pressed item; null disables them.

## Its pieces

`CivicNavigationDestination(…)`

- `required Widget icon`: The icon.
- `required String label`: The label.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `Widget? selectedIcon`: The icon while it is the current page; `icon` when null.

## Navigate along a rail

Choose Search on the rail, and the page beside it changes. Then go back to Home.

```dart
import 'package:civic_ui/civic_parts.dart' show CivicRailScope;
import 'package:civic_ui/civic_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    CivicNavigationDestination(icon: Icon(LucideIcons.house), label: 'Home'),
    CivicNavigationDestination(icon: Icon(LucideIcons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CivicRailScope(
          child: CivicNavigationBar(
            destinations: destinations,
            selectedIndex: selected,
            onDestinationSelected: (next) => setState(() => selected = next),
          ),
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
