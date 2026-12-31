# Navigation rail: `ApplianceNavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`ApplianceNavigationBar`](navigation-bar.md) on a phone.
- [`ApplianceSideNavigation`](navigation-drawer.md) for more places, or longer names.
- [`ApplianceScaffold`](app-shell.md) to change between them as the window changes.

## How it is made

`ApplianceNavigationRail(…)`

- `required List<ApplianceDestination> destinations`: The destinations, in order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onSelected`: Called with the index of the destination the user pressed.
- `Widget? leading`: A widget at the top, as a logo.

## Its pieces

`ApplianceDestination(…)`: A destination of the app's navigation.

- `required Widget icon`: The icon.
- `Widget? selectedIcon`: The icon when it is selected; null uses `icon`.
- `required Widget label`: The label: a `Text` or any widget.
- `String? badge`: A small text beside it, as a number of new things; null for none.

## Navigate along a rail

Choose Search on the rail, and the page beside it changes. Then go back to Home.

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
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ApplianceNavigationRail(
          destinations: destinations,
          selectedIndex: selected,
          onSelected: (next) => setState(() => selected = next),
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
