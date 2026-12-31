# Navigation drawer: `HyperNavigationRail`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`HyperNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`HyperTree`](tree-view.md) for folders within folders.

## How it is made

With the constructors and parameters on the page [Navigation rail](navigation-rail.md): it is the same component.

## Choose from a sidebar

Choose Home or Search in the open drawer. The page below names the place that is open.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    HyperDestination(icon: HyperIcon(HyperIcons.home), label: 'Home'),
    HyperDestination(icon: HyperIcon(HyperIcons.search), label: 'Search'),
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
              child: HyperNavigationRail(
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
