# Navigation rail: `NothingNavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`NothingNavigationBar`](navigation-bar.md) on a phone.
- [`NothingScaffold`](app-shell.md) to change between them as the window changes.

## How it is made

`NothingNavigationRail(…)`

- `required List<NothingDestination> destinations`: The destinations.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int>? onDestinationSelected`: Called with the index of the destination that is pressed; null disables it.
- `bool extended = false`: Whether the labels are beside the icons, as in a sidebar.
- `Widget? header`: What is above the destinations.
- `Widget? footer`: What is at the bottom.

Used with it: [`NothingDestination`](page.md), [`NothingIcon`](icons-and-pictures.md).

## Navigate along a rail

Choose Search on the rail, and the page beside it changes. Then go back to Home.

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
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        NothingNavigationRail(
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
