# Navigation drawer: `FrostedNavigationDrawer`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`FrostedNavigationRail`](navigation-rail.md) for a few places with short names.
- [`FrostedNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`FrostedTreeView`](tree-view.md) for folders within folders.

## How it is made

`FrostedNavigationDrawer(…)`

- `required List<FrostedNavItem> items`: The destinations in reading order.
- `int selectedIndex = 0`: Zero-based index of the visible page.
- `ValueChanged<int>? onDestinationSelected`: Receives the index of the chosen destination.
- `Widget? header`: What stands at the top in place of the `brand`'s wordmark.
- `Widget? footer`: What stands at the foot in place of the account.
- `String? brand`: The app's wordmark.
- `bool profileCurrent = false`: Whether the account's profile is the page shown.
- `bool noneCurrent = false`: Whether the page shown lights no destination (the notifications).
- `bool solid = false`: Paint the solid background (the media background).

## Its pieces

`FrostedNavItem(icon, label, …)`

- `Widget icon`: The destination's glyph.
- `Widget label`: The destination's name.
- `Widget? selectedIcon`: The glyph while it is the current destination; null keeps `icon`.

`FrostedNavItem.action(…)`: The app's main act as a tab (the text colour pill on a phone), whose text colour button in the sidebar says `actionLabel`: "Move money" where the pill is "Move". Also takes `required Widget actionLabel`. Without `selectedIcon`.

## Choose from a sidebar

Choose Home or Search from the open panel. The current page is printed below it.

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
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: FrostedNavigationDrawer(
              items: destinations,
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
