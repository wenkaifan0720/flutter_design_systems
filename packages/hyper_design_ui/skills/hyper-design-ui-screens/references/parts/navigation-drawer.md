# Navigation drawer: `HyperNavigationRail`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`HyperNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`HyperTree`](tree-view.md) for folders within folders.

## How it is made

`HyperNavigationRail(…)`

- `required List<HyperDestination> destinations`: The destinations in their order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int>? onDestinationSelected`: Called with the index of the destination that is pressed; null disables it.
- `bool extended = false`: Whether the labels are beside the icons, as in a sidebar.
- `Widget? header`: What is above the destinations.
- `Widget? footer`: What is at the bottom.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`HyperDestination(…)`

- `required Widget icon`: The icon, a filled one.
- `required String label`: The label.
- `String? badge`: A short number: on the icon in the bar of a phone, and after the label in the sidebar.
- `String? badgeLabel`: What a screen reader says for `badge`, such as "3 unread"; null reads the badge.

`HyperIcon(icon, …)`

- `HyperIconData icon`: The icon.
- `double? size`: Its size; null takes that of the `IconTheme`.
- `Color? color`: Its colour; null takes that of the `IconTheme`.
- `double? weight`: The width of its lines, in the units of its box; null takes 1.75, or less where a component shows it large.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the text size; null takes the setting of the `IconTheme`, which is yes in HyperOS.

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
