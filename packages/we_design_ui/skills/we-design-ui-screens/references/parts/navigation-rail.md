# Navigation rail: `WeNavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`WeNavigationBar`](navigation-bar.md) on a phone.
- [`WeScaffold`](app-shell.md) to change between them as the window changes.

## How it is made

`WeNavigationRail(…)`

- `required List<WeDestination> destinations`: The destinations, in order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int>? onDestinationSelected`: Called with the index of the pressed destination; null disables all of them.
- `bool extended = false`: Whether the labels are beside the icons, as in a sidebar.
- `Widget? header`: What is above the destinations.
- `Widget? footer`: What is at the bottom.

Used with it: [`WeDestination`](page.md), [`WeIcon`](page.md).

## Navigate along a rail

Choose Search on the rail, and the page beside it changes. Then go back to Home.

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
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsetsDirectional.only(start: 28, top: 28),
          child: WeNavigationRail(
            destinations: destinations,
            selectedIndex: selected,
            onDestinationSelected: (next) => setState(() => selected = next),
          ),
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
