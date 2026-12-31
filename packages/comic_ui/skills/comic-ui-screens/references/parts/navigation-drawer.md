# Navigation drawer: `ComicNavigationDrawer`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`ComicNavigationRail`](navigation-rail.md) for a few places with short names.
- [`ComicNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`ComicTreeView`](tree-view.md) for folders within folders.

## How it is made

`ComicNavigationDrawer(…)`

- `required List<ComicNavItem> destinations`: The destinations, in order.
- `int selectedIndex = 0`: The index of the selected destination.
- `ValueChanged<int>? onDestinationSelected`: Called with the index of the pressed destination, in place of its own `onPressed`.
- `Widget? header`: Something above the destinations, such as the name of the app.
- `Widget? footer`: Something below the destinations, such as an account.
- `String? semanticLabel`: The name for a screen reader; "Main" in the app's language when null.
- `double width = 304`: The width beside a page.

Used with it: [`ComicNavItem`](page.md).

## Choose from a sidebar

Choose Home or Search in the open drawer. The page below names the place that is open.

```dart
import 'package:comic_ui/comic_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    ComicNavItem(label: 'Home', short: 'Home', icon: Icon(ComicGlyphs.house)),
    ComicNavItem(
      label: 'Search',
      short: 'Search',
      icon: Icon(ComicGlyphs.search),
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
            child: ComicNavigationDrawer(
              destinations: destinations,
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
