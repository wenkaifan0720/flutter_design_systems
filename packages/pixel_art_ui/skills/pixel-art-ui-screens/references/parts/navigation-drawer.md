# Navigation drawer: `PixelNavigationRail`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`PixelNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`PixelTree`](tree-view.md) for folders within folders.

## How it is made

`PixelNavigationRail(…)`

- `required List<PixelDestination> destinations`: The destinations, in order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the destination the user pressed.
- `bool extended = false`: Whether the labels are beside the icons, as in a sidebar.
- `Widget? header`: Something above the destinations, such as the name of the app.
- `Widget? action`: A button above the destinations, for the app's main action.
- `Widget? footer`: Shown at the bottom.

Used with it: [`PixelDestination`](page.md), [`PixelGapY`](page.md), [`PixelIcon`](drawn-in-pixels.md).

## Choose from a sidebar

Choose Home or Search in the open drawer. The page below names the place that is open.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});

  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    PixelDestination(icon: PixelIcon(PixelIcons.home), label: 'Home'),
    PixelDestination(icon: PixelIcon(PixelIcons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: PixelNavigationRail(
              extended: true,
              destinations: destinations,
              selectedIndex: selected,
              onDestinationSelected: (next) => setState(() => selected = next),
            ),
          ),
        ),
        const PixelGapY(4),
        Text(selected == 0 ? 'Home page' : 'Search page'),
      ],
    ),
  );
}
```
