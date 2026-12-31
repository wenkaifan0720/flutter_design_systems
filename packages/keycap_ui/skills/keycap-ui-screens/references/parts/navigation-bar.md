# Bottom navigation bar: `KeycapNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`KeycapNavigationRail`](navigation-rail.md) on a wider window.
- [`KeycapSideNavigation`](navigation-drawer.md) for more places than fit.
- [`KeycapTabBar`](tabs.md) for the sections of one page.

## How it is made

`KeycapNavigationBar(…)`

- `required List<KeycapDestination> destinations`: The destinations, in order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the pressed destination.
- `double? maxTextScale = 1.3`: The most the labels grow with the user's text size, as a multiple; null has no limit.

## Its pieces

`KeycapDestination(…)`: A destination of an app, for a `KeycapNavigationBar`, a `KeycapNavigationRail`, a `KeycapSideNavigation` or a `KeycapScaffold`.

- `required Widget icon`: The icon.
- `required Widget label`: The label, usually a `Text`.
- `String? semanticLabel`: The name for a screen reader; null uses the text of `label`.

## Switch destinations

Choose Search and then Home. The page above the bar changes with it.

```dart
import 'package:keycap_ui/keycap_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    KeycapDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
    KeycapDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
  ];

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      KeycapNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
