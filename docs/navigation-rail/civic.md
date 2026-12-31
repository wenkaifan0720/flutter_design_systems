# Navigation rail in Civic

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/civic.md) on a phone.
- [Navigation drawer](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-drawer/civic.md) for more places, or longer names.
- [App shell](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/civic.md) to change between them as the window changes.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Navigate along a rail

CivicRailScope gives CivicNavigationBar its vertical layout. The same destinations power the bottom bar.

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

void main() => runApp(
  const CivicApp(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Parameters

- `destinations`: The items, in order.
- `selectedIndex`: The index of the current item.
- `onDestinationSelected`: Called with the index of the pressed item; null disables them.

API: [CivicNavigationBar](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicNavigationBar-class.html)

## Shared behaviour

- **Keyboard and focus.** In an app shell the rail is one Tab stop: Up and Down go along it, and Enter or Space opens a place. A rail on its own has a stop for each place in most design systems.
- **Screen readers.** Each place is read with its label and whether it is open.
- **Direction and type.** The rail stands at the reading start, on the right in right-to-left text.
