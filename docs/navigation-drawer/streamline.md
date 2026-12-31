# Navigation drawer in Streamline

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/streamline.md) for a few places with short names.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/streamline.md) on a phone, for three to five places.
- [Tree view](https://wenkaifan0720.github.io/flutter_design_systems/docs/tree-view/streamline.md) for folders within folders.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Choose from a sidebar

The drawer is the navigation rail with `extended: true`. `StreamlineScaffold` shows it from a width of 1024.

```dart
import 'package:streamline_ui/streamline_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    StreamlineDestination(
      icon: StreamlineIcon(StreamlineIcons.home),
      label: 'Home',
    ),
    StreamlineDestination(
      icon: StreamlineIcon(StreamlineIcons.search),
      label: 'Search',
    ),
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
              child: StreamlineNavigationRail(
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

void main() => runApp(
  const StreamlineApp(
    home: Center(child: SwitchDestination()),
  ),
);
```

## Parameters

- `extended`: Whether it is a sidebar, with the names beside the icons.
- `destinations`: The destinations, in order.
- `selectedIndex`: The index of the selected destination.
- `onDestinationSelected`: Called with the index of the destination the user pressed; null disables them.
- `header`: What stands above the destinations in a sidebar, as the app's name.
- `footer`: What stands at the bottom of a sidebar.

API: [StreamlineNavigationRail](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineNavigationRail-class.html)

## Shared behaviour

- **Keyboard and focus.** A drawer that opens over the page takes the focus, and Escape closes it. The focus then goes back to where it was.
- **Screen readers.** Each place is read with its label and whether it is open.
- **Direction and type.** The drawer is at the reading start, on the right in right-to-left text.
