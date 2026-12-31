# Navigation rail: `CarbonNavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`CarbonNavigationBar`](navigation-bar.md) on a phone.
- [`CarbonSideNavigation`](navigation-drawer.md) for more places, or longer names.
- [`CarbonScaffold`](app-shell.md) to change between them as the window changes.

## How it is made

`CarbonNavigationRail(…)`

- `required List<CarbonDestination> destinations`: The destinations.
- `required int selectedIndex`: The index of the current destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the destination that is pressed.
- `Widget? action`: A button above the destinations, for the app's main action.

## Its pieces

`CarbonDestination(…)`: One of the main pages in an app's navigation.

- `required Widget icon`: Its icon.
- `required String label`: Its label.
- `String? semanticLabel`: What a screen reader reads, when that is more than `label`, such as how many new messages there are.

## Navigate along a rail

Choose Search on the rail, and the page beside it changes. Then go back to Home.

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
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        CarbonNavigationRail(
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
