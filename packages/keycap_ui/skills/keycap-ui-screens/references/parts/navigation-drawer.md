# Navigation drawer: `KeycapSideNavigation`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`KeycapNavigationRail`](navigation-rail.md) for a few places with short names.
- [`KeycapNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`KeycapTree`](tree-view.md) for folders within folders.

## How it is made

`KeycapSideNavigation(…)`

- `required List<KeycapDestination> destinations`: The destinations, in order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the pressed destination.
- `Widget? header`: A widget at the top, such as the app's name.
- `Widget? action`: A button below the `header`, for the app's main action.
- `Widget? footer`: A widget at the bottom, such as the user's account.

## Its pieces

`KeycapDestination(…)`: A destination of an app, for a `KeycapNavigationBar`, a `KeycapNavigationRail`, a `KeycapSideNavigation` or a `KeycapScaffold`.

- `required Widget icon`: The icon.
- `required Widget label`: The label, usually a `Text`.
- `String? semanticLabel`: The name for a screen reader; null uses the text of `label`.

## Choose from a sidebar

Choose Home or Search in the open drawer. The page below names the place that is open.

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
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: KeycapSideNavigation(
              destinations: destinations,
              selectedIndex: selected,
              onDestinationSelected: (next) => setState(() => selected = next),
            ),
          ),
        ),
        const SizedBox(height: 8),
        Text(selected == 0 ? 'Home page' : 'Search page'),
      ],
    ),
  );
}
```
