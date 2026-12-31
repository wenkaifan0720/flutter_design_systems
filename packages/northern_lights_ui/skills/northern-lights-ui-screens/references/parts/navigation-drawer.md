# Navigation drawer: `AuroraNavigationRail`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`AuroraNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`AuroraTree`](tree-view.md) for folders within folders.

## How it is made

`AuroraNavigationRail(…)`

- `required List<AuroraDestination> destinations`: The destinations.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int>? onDestinationSelected`: Called with the index of the destination that is pressed; null disables it.
- `bool extended = false`: Whether the labels are beside the icons, as in a sidebar, and not below them.
- `Widget? header`: What is above the destinations.
- `Widget? footer`: What is at the bottom.

Used with it: [`AuroraDestination`](page.md), [`AuroraIcon`](light.md).

## Choose from a sidebar

Choose Home or Search in the open drawer. The page below names the place that is open.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    AuroraDestination(icon: AuroraIcon(AuroraIcons.home), label: 'Home'),
    AuroraDestination(icon: AuroraIcon(AuroraIcons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: SizedBox(
              width: 260,
              child: AuroraNavigationRail(
                extended: true,
                destinations: destinations,
                selectedIndex: selected,
                onDestinationSelected: (next) =>
                    setState(() => selected = next),
              ),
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
