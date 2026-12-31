# Navigation drawer: `SpectrumSideNavigation`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`SpectrumNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`SpectrumTree`](tree-view.md) for folders within folders.

## How it is made

`SpectrumSideNavigation(…)`

- `required List<SpectrumDestination> destinations`: The destinations, in order.
- `required int selectedIndex`: The index of the current destination.
- `required ValueChanged<int>? onDestinationSelected`: Called with the index of the pressed destination; null disables all of them.
- `bool isCollapsed = false`: Whether only the icons are shown.
- `Widget? header`: Something above the destinations, such as the name of the app; not shown while it `isCollapsed`.
- `Widget? footer`: Something at the bottom, such as an account; not shown while it `isCollapsed`.

Used with it: [`SpectrumDestination`](page.md), [`SpectrumIcon`](page.md).

## Choose from a sidebar

Choose Home or Search in the open drawer. The page below names the place that is open.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    SpectrumDestination(icon: SpectrumIcon(SpectrumIcons.home), label: 'Home'),
    SpectrumDestination(
      icon: SpectrumIcon(SpectrumIcons.search),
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
              child: SpectrumSideNavigation(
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
