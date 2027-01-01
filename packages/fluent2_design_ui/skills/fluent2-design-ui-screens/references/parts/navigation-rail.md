# Navigation rail: `Fluent2NavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`Fluent2NavigationBar`](navigation-bar.md) on a phone.
- [`Fluent2NavigationDrawer`](navigation-drawer.md) for more places, or longer names.
- [`Fluent2AppShell`](app-shell.md) to change between them as the window changes.

## How it is made

`Fluent2NavigationRail(…)`

- `required List<Fluent2NavItem> items`: The pages, in order.
- `required int selectedIndex`: The index of the current page.
- `ValueChanged<int>? onDestinationSelected`: Called with the index of the pressed page; null disables them.
- `Widget? header`: Shown above the pages.
- `Widget? footer`: Shown at the bottom.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`Fluent2NavItem(icon, label, selectedIcon, labelWidget)`: A destination in the tab bar or the navigation pane.

- `Widget icon`: The icon.
- `String label`: The label, also the name for a screen reader.
- `Widget? selectedIcon`: The icon while selected; when null, `icon` is drawn filled, or on Windows as it is.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.

## Navigate along a rail

Choose Search on the rail, and the page beside it changes. Then go back to Home.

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
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Fluent2NavigationRail(
          items: destinations,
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
