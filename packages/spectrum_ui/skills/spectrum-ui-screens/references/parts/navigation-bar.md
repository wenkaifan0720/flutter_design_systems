# Bottom navigation bar: `SpectrumNavigationBar`

A bottom navigation bar keeps the main places of an app within reach of the thumb.

**Use it** on a phone, for three to five places.

**Use instead:**

- [`SpectrumSideNavigation`](navigation-rail.md) on a wider window.
- [`SpectrumSideNavigation`](navigation-drawer.md) for more places than fit.
- [`SpectrumTabs`](tabs.md) for the sections of one page.

## How it is made

`SpectrumNavigationBar(…)`

- `required List<SpectrumDestination> destinations`: The destinations, in order.
- `required int selectedIndex`: The index of the current destination.
- `required ValueChanged<int>? onDestinationSelected`: Called with the index of the pressed destination; null disables all of them.

Used with it: [`SpectrumDestination`](page.md), [`SpectrumIcon`](page.md).

## Switch destinations

Choose Search and then Home. The page above the bar changes with it.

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
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(selected == 0 ? 'Home page' : 'Search page'),
      const SizedBox(height: 12),
      SpectrumNavigationBar(
        destinations: destinations,
        selectedIndex: selected,
        onDestinationSelected: (next) => setState(() => selected = next),
      ),
    ],
  );
}
```
