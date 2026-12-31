# Navigation drawer: `FrostedNavigationDrawer`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`FrostedNavigationRail`](navigation-rail.md) for a few places with short names.
- [`FrostedNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`FrostedTreeView`](tree-view.md) for folders within folders.

## How it is made

`FrostedNavigationDrawer(…)`

- `required List<FrostedNavItem> items`: The pages, as in the bar at the bottom.
- `int selectedIndex = 0`: The index of the selected page.
- `ValueChanged<int>? onDestinationSelected`: Called with the index of the pressed page; null disables them.
- `Widget? header`: What is at the top, instead of the name of the app.
- `Widget? footer`: What is at the bottom, instead of the account.
- `String? brand`: The name of the app.
- `bool profileCurrent = false`: Whether the profile is open, so that the account looks selected.
- `bool noneCurrent = false`: Whether no page looks selected, as for the notifications.
- `bool solid = false`: Whether the background is a plain colour, as beside a video.

## Its pieces

`FrostedNavItem(icon, label, …)`: A page of the navigation, for the bar at the bottom and for the sidebar: an `icon`, a `label`, and perhaps a `selectedIcon`.

- `Widget icon`: Its icon.
- `Widget label`: Its name.
- `Widget? selectedIcon`: The icon while it is selected; null keeps `icon`.

`FrostedNavItem.action(…)`: The main button of the app: a dark button with `label` in the bar at the bottom, as "Move", and with `actionLabel` in the sidebar, as "Move money". Also takes `required Widget actionLabel`. Without `selectedIcon`.

## Choose from a sidebar

Choose Home or Search in the open drawer. The page below names the place that is open.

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
