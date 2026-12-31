# Navigation rail: `PixelNavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`PixelNavigationBar`](navigation-bar.md) on a phone.
- [`PixelScaffold`](app-shell.md) to change between them as the window changes.

## How it is made

`PixelNavigationRail(…)`

- `required List<PixelDestination> destinations`: The destinations, in order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the destination the user pressed.
- `bool extended = false`: Whether the labels are beside the icons, as in a sidebar.
- `Widget? header`: Something above the destinations, such as the name of the app.
- `Widget? action`: A button above the destinations, for the app's main action.
- `Widget? footer`: Shown at the bottom.

Used with it: [`PixelDestination`](page.md), [`PixelIcon`](drawn-in-pixels.md).

## Navigate along a rail

Choose Search on the rail, and the page beside it changes. Then go back to Home.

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
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PixelNavigationRail(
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
