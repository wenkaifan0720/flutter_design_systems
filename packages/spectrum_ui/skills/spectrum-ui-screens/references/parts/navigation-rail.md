# Navigation rail: `SpectrumSideNavigation`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`SpectrumNavigationBar`](navigation-bar.md) on a phone.
- [`SpectrumScaffold`](app-shell.md) to change between them as the window changes.

## How it is made

`SpectrumSideNavigation(…)`

- `required List<SpectrumDestination> destinations`: The destinations, in order.
- `required int selectedIndex`: The index of the current destination.
- `required ValueChanged<int>? onDestinationSelected`: Called with the index of the pressed destination; null disables all of them.
- `bool isCollapsed = false`: Whether only the icons are shown.
- `Widget? header`: Something above the destinations, such as the name of the app; not shown while it `isCollapsed`.
- `Widget? footer`: Something at the bottom, such as an account; not shown while it `isCollapsed`.

Used with it: [`SpectrumDestination`](page.md), [`SpectrumIcon`](page.md).

## Navigate along a rail

Choose Search on the rail, and the page beside it changes. Then go back to Home.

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
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SpectrumSideNavigation(
          isCollapsed: true,
          destinations: destinations,
          selectedIndex: selected,
          onDestinationSelected: (next) => setState(() => selected = next),
        ),
        Expanded(
          child: Center(
            child: Text(selected == 0 ? 'Home page' : 'Search page'),
          ),
        ),
      ],
    ),
  );
}
```
