# Bottom navigation bar: `MinimalNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`MinimalNavigationRail`](navigation-rail.md) on a wider window.
- [`MinimalNavigationDrawer`](navigation-drawer.md) for more places than fit.
- [`MinimalTabBar`](tabs.md) for the sections of one page.

## How it is made

`MinimalNavigationBar(…)`

- `required List<MinimalNavItem> items`: The pages.
- `required int selectedIndex`: The index of the current page.
- `ValueChanged<int>? onDestinationSelected`: Called with the index of the page that is pressed.
- `Widget? action`: The icon of a button at the end, such as to create something; null for none.
- `VoidCallback? onAction`: Called when that button is pressed; null disables it.
- `String? actionLabel`: The name of that button for a screen reader; `MinimalLocalizations.create` when null.
- `bool actionAccent = false`: Whether that button is in the accent colour.
- `Key? actionKey`: The key of that button.

Used with it: [`MinimalNavItem`](page.md).

## Switch destinations

Choose Search and then Home. The page above the bar changes with it.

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
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      MinimalNavigationBar(
        items: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
