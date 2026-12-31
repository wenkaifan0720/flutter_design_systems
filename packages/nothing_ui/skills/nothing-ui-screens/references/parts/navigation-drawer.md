# Navigation drawer: `NothingNavigationRail`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`NothingNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`NothingTree`](tree-view.md) for folders within folders.

## How it is made

`NothingNavigationRail(…)`

- `required List<NothingDestination> destinations`: The destinations.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int>? onDestinationSelected`: Called with the index of the destination that is pressed; null disables it.
- `bool extended = false`: Whether the labels are beside the icons, as in a sidebar.
- `Widget? header`: What is above the destinations.
- `Widget? footer`: What is at the bottom.

Used with it: [`NothingDestination`](page.md), [`NothingIcon`](icons-and-pictures.md).

## Choose from a sidebar

Choose Home or Search in the open drawer. The page below names the place that is open.

```dart
import 'package:nothing_ui/nothing_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    NothingDestination(icon: NothingIcon(NothingIcons.home), label: 'Home'),
    NothingDestination(icon: NothingIcon(NothingIcons.search), label: 'Search'),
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
              child: NothingNavigationRail(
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
