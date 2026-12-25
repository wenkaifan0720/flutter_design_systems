# Navigation rail: `FrostedNavigationRail`

A navigation rail keeps the main places of an app in a narrow column at the side.

**Use it** on a wide window, for three to seven places with short names.

**Use instead:**

- [`FrostedNavigationBar`](navigation-bar.md) on a phone.
- [`FrostedNavigationDrawer`](navigation-drawer.md) for more places, or longer names.
- [`FrostedAppShell`](app-shell.md) to change between them as the window changes.

## How it is made

`FrostedNavigationRail(…)`

- `required List<FrostedNavItem> items`: The destinations in reading order.
- `int? selectedIndex`: Zero-based index of the visible page.
- `ValueChanged<int>? onDestinationSelected`: Receives the index of the chosen destination.
- `Widget? leading`: What stands over the destinations.
- `Widget? trailing`: What stands at the rail's foot.
- `String? semanticLabel`: What a screen reader calls the rail.

## Its pieces

`FrostedNavItem(icon, label, …)`

- `Widget icon`: The destination's glyph.
- `Widget label`: The destination's name.
- `Widget? selectedIcon`: The glyph while it is the current destination; null keeps `icon`.

`FrostedNavItem.action(…)`: The app's main act as a tab (the text colour pill on a phone), whose text colour button in the sidebar says `actionLabel`: "Move money" where the pill is "Move". Also takes `required Widget actionLabel`. Without `selectedIcon`.

## Navigate along a rail

Choose Search on the rail to change the content beside it. Return to Home to restore the first page.

```dart
import 'package:frosted_ui/frosted_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    FrostedNavItem(Icon(FrostedGlyphs.house), Text('Home')),
    FrostedNavItem(Icon(FrostedGlyphs.search), Text('Search')),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 740),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FrostedNavigationRail(
          items: destinations,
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
