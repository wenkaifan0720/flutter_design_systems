# Bottom navigation bar: `ApplianceNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`ApplianceNavigationRail`](navigation-rail.md) on a wider window.
- [`ApplianceSideNavigation`](navigation-drawer.md) for more places than fit.
- [`ApplianceTabBar`](tabs.md) for the sections of one page.

## How it is made

`ApplianceNavigationBar(…)`

- `required List<ApplianceDestination> destinations`: The destinations, in order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onSelected`: Called with the index of the destination the user pressed.
- `Widget? trailing`: A widget at the end, after the destinations, as a button for the main action.

## Its pieces

`ApplianceDestination(…)`: A destination of the app's navigation.

- `required Widget icon`: The icon.
- `Widget? selectedIcon`: The icon when it is selected; null uses `icon`.
- `required Widget label`: The label: a `Text` or any widget.
- `String? badge`: A small text beside it, as a number of new things; null for none.

## Switch destinations

Choose Search and then Home. The page above the bar changes with it.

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
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      ApplianceNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
