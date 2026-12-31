# Navigation rail: `KeycapNavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`KeycapNavigationBar`](navigation-bar.md) on a phone.
- [`KeycapSideNavigation`](navigation-drawer.md) for more places, or longer names.
- [`KeycapScaffold`](app-shell.md) to change between them as the window changes.

## How it is made

`KeycapNavigationRail(…)`

- `required List<KeycapDestination> destinations`: The destinations, in order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the pressed destination.
- `Widget? action`: A button above the destinations, for the app's main action.
- `double? maxTextScale = 1.3`: The most the labels grow with the user's text size, as a multiple; null has no limit.

## Its pieces

`KeycapDestination(…)`: A destination of an app, for a `KeycapNavigationBar`, a `KeycapNavigationRail`, a `KeycapSideNavigation` or a `KeycapScaffold`.

- `required Widget icon`: The icon.
- `required Widget label`: The label, usually a `Text`.
- `String? semanticLabel`: The name for a screen reader; null uses the text of `label`.

## Navigate along a rail

Choose Search on the rail, and the page beside it changes. Then go back to Home.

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
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        KeycapNavigationRail(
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
