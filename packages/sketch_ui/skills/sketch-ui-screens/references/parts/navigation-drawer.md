# Navigation drawer: `SketchSideNavigation`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`SketchNavigationRail`](navigation-rail.md) for a few places with short names.
- [`SketchNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`SketchTree`](tree-view.md) for folders within folders.

## How it is made

`SketchSideNavigation(…)`

- `required List<SketchDestination> destinations`: The destinations, in order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the pressed destination.
- `Widget? header`: The app's name or logo at the top, on one line, such as `Text('Shelf')`.
- `Widget? action`: A button below the `header`, for the app's main action.
- `Widget? footer`: A widget at the bottom, such as the user's account.

Used with it: [`SketchDestination`](page.md), [`SketchIcon`](drawn-by-hand.md).

## Choose from a sidebar

Choose Home or Search in the open drawer. The page below names the place that is open.

```dart
import 'package:sketch_ui/sketch_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    SketchDestination(icon: SketchIcon(SketchIcons.house), label: 'Home'),
    SketchDestination(icon: SketchIcon(SketchIcons.search), label: 'Search'),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: SketchSideNavigation(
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
