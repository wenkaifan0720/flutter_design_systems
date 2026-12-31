# Navigation drawer: `CarbonSideNavigation`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`CarbonNavigationRail`](navigation-rail.md) for a few places with short names.
- [`CarbonNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`CarbonTree`](tree-view.md) for folders within folders.

## How it is made

`CarbonSideNavigation(…)`

- `required List<CarbonDestination> destinations`: The destinations.
- `required int selectedIndex`: The index of the current destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the destination that is pressed.
- `Widget? header`: Something above the destinations, usually the name of the app as a `Text`.
- `Widget? action`: A button below the `header`, for the app's main action.
- `Widget? footer`: Something at the bottom, such as the user's account.

## Its pieces

`CarbonDestination(…)`: One of the main pages in an app's navigation.

- `required Widget icon`: Its icon.
- `required String label`: Its label.
- `String? semanticLabel`: What a screen reader reads, when that is more than `label`, such as how many new messages there are.

## Choose from a sidebar

Choose Home or Search in the open drawer. The page below names the place that is open.

```dart
import 'package:carbon_ui/carbon_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    CarbonDestination(icon: Icon(CarbonIcons.home), label: 'Home'),
    CarbonDestination(icon: Icon(CarbonIcons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: CarbonSideNavigation(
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
