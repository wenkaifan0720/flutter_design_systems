# Navigation rail: `StreamlineNavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`StreamlineNavigationBar`](navigation-bar.md) on a phone.
- [`StreamlineScaffold`](app-shell.md) to change between them as the window changes.

## How it is made

`StreamlineNavigationRail(…)`

- `required List<StreamlineDestination> destinations`: The destinations, in order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int>? onDestinationSelected`: Called with the index of the destination the user pressed; null disables them.
- `bool extended = false`: Whether it is a sidebar, with the names beside the icons.
- `Widget? header`: What stands above the destinations in a sidebar, as the app's name.
- `Widget? action`: A button above the destinations, as a `StreamlineFloatingActionButton`.
- `Widget? footer`: What stands at the bottom of a sidebar.

Used with it: [`StreamlineDestination`](page.md), [`StreamlineIcon`](instruments.md).

## Navigate along a rail

Choose Search on the rail, and the page beside it changes. Then go back to Home.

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
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        StreamlineNavigationRail(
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
