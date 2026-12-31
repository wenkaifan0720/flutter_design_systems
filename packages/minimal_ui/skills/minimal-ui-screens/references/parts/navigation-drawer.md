# Navigation drawer: `MinimalNavigationDrawer`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`MinimalNavigationRail`](navigation-rail.md) for a few places with short names.
- [`MinimalNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`MinimalTreeView`](tree-view.md) for folders within folders.

## How it is made

`MinimalNavigationDrawer(…)`

- `required List<MinimalNavigationSection> sections`: The groups of pages.
- `required int selectedIndex`: The index of the current page, counted through all groups.
- `ValueChanged<int>? onDestinationSelected`: Called with the index of the page that is pressed, counted through all groups.
- `Widget? header`: Something above the pages, such as the name of the workspace or a search field.
- `Widget? footer`: Something at the bottom, such as the account.
- `double width = 248`: Its width.

## Its pieces

`MinimalNavigationSection(…)`: A group of pages in a `MinimalNavigationDrawer`.

- `Widget? title`: The title; null for none.
- `required List<MinimalNavItem> destinations`: The pages.

Used with it: [`MinimalNavItem`](page.md).

## Choose from a sidebar

Choose Home or Search in the open drawer. The page below names the place that is open.

```dart
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    MinimalNavItem(Icon(LucideIcons.house), 'Home'),
    MinimalNavItem(Icon(LucideIcons.search), 'Search'),
  ];

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 680),
    child: Column(
      children: [
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.centerStart,
            child: MinimalNavigationDrawer(
              sections: const [
                MinimalNavigationSection(destinations: destinations),
              ],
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
