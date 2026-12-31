# Navigation rail: `MinimalNavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`MinimalNavigationBar`](navigation-bar.md) on a phone.
- [`MinimalNavigationDrawer`](navigation-drawer.md) for more places, or longer names.
- [`MinimalAppShell`](app-shell.md) to change between them as the window changes.

## How it is made

`MinimalNavigationRail(…)`

- `required List<MinimalNavItem> destinations`: The pages.
- `required int selectedIndex`: The index of the current page.
- `ValueChanged<int>? onDestinationSelected`: Called with the index of the page that is pressed.
- `Widget? leading`: Something above the pages, such as a button that creates something.
- `Widget? trailing`: Something at the bottom, such as the account.

Used with it: [`MinimalNavItem`](page.md).

## Navigate along a rail

Choose Search on the rail, and the page beside it changes. Then go back to Home.

```dart
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    MinimalNavItem(Icon(LucideIcons.house), 'Home'),
    MinimalNavItem(Icon(LucideIcons.search), 'Search'),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        MinimalNavigationRail(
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
