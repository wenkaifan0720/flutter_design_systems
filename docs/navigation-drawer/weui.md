# Navigation drawer in WeUI

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/weui.md) for a few places with short names.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/weui.md) on a phone, for three to five places.
- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/weui.md) for folders within folders.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Choose from a sidebar

WeUI has no part of its own for this: a `WeNavigationRail` stands in a `WeSideSheet`.

```dart
import 'package:we_design_ui/we_design_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    WeDestination(icon: WeIcon(WeIcons.home), label: 'Home'),
    WeDestination(icon: WeIcon(WeIcons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: SizedBox(
              width: 200,
              child: WeNavigationRail(
                extended: true,
                destinations: destinations,
                selectedIndex: selected,
                onDestinationSelected: (next) =>
                    setState(() => selected = next),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        Text(selected == 0 ? 'Home page' : 'Search page'),
      ],
    ),
  );
}

void main() => runApp(
  const WeApp(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Parameters

- `extended`: Whether the labels are beside the icons, as in a sidebar.
- `destinations`: The destinations, in order.
- `selectedIndex`: The index of the selected destination.
- `onDestinationSelected`: Called with the index of the pressed destination; null disables all of them.
- `header`: What is above the destinations.
- `footer`: What is at the bottom.

API: [WeNavigationRail](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeNavigationRail-class.html)

## Shared behaviour

- **Keyboard and focus.** A drawer that opens over the page takes the focus, and Escape closes it. The focus then goes back to where it was.
- **Screen readers.** Each place is read with its label and whether it is open.
- **Direction and type.** The drawer stands at the reading start, on the right in right-to-left text.
