# Navigation drawer: `ApplianceSideNavigation`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`ApplianceNavigationRail`](navigation-rail.md) for a few places with short names.
- [`ApplianceNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`ApplianceTree`](tree-view.md) for folders within folders.

## How it is made

`ApplianceSideNavigation(…)`

- `required List<ApplianceDestination> destinations`: The destinations, in order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onSelected`: Called with the index of the destination the user pressed.
- `Widget? header`: A widget at the top, as a logo.
- `Widget? footer`: A widget at the bottom.
- `String? legend`: A small heading in capitals above the destinations.

## Its pieces

`ApplianceDestination(…)`: A destination of the app's navigation.

- `required Widget icon`: The icon.
- `Widget? selectedIcon`: The icon when it is selected; null uses `icon`.
- `required Widget label`: The label: a `Text` or any widget.
- `String? badge`: A small text beside it, as a number of new things; null for none.

## Choose from a sidebar

Choose Home or Search in the open drawer. The page below names the place that is open.

```dart
import 'package:appliance_ui/appliance_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    ApplianceDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
    ApplianceDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: ApplianceSideNavigation(
              destinations: destinations,
              selectedIndex: selected,
              onSelected: (next) => setState(() => selected = next),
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
