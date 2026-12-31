# Navigation drawer: `LacquerScaffold`

A navigation drawer lists the places of an app at the side, with room for full names.

**Use it** for many places, or places in groups.

**Use instead:**

- [`LacquerNavigationRail`](navigation-rail.md) for a few places with short names.
- [`LacquerNavigationBar`](navigation-bar.md) on a phone, for three to five places.
- [`LacquerTree`](tree-view.md) for folders within folders.

## How it is made

`LacquerScaffold(…)`

- `required List<LacquerDestination> destinations`: The destinations, in order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the pressed destination.
- `required Widget body`: The current page; null with `LacquerScaffold.branches`.
- `Widget? header`: Something at the top of the drawer, such as the name of the app.
- `Widget? sideFooter`: Something at the bottom of the sidebar, such as the user's account.
- `bool showNavigation = true`: Whether the bar at the bottom of a phone shows.
- `RawNavigationModeForWidth modeForWidth = LacquerScaffold.modeFor`: Which navigation shows at which width.

`LacquerScaffold.branches(…)`: Navigation that keeps a stack of pages for each destination. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`.

## Its pieces

`LacquerDestination(…)`: A destination of the app's navigation.

- `required Widget icon`: The icon.
- `required Widget label`: The label.

`RawBranchBackBehavior`: `firstDestination`, `history`, `none`

## Choose from a sidebar

Choose Home or Search in the open drawer. The page below names the place that is open.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:ui_core/ui_core.dart';

class SwitchDestination extends StatefulWidget {
  const SwitchDestination({super.key});
  @override
  State<SwitchDestination> createState() => _SwitchDestinationState();
}

class _SwitchDestinationState extends State<SwitchDestination> {
  int selected = 0;
  static const destinations = [
    LacquerDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
    LacquerDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
  ];

  // Lacquer's places stand in its scaffold, which picks the sidebar for the
  // window's width; here it is held to the sidebar.
  @override
  Widget build(BuildContext context) => SizedBox(
    height: 280,
    child: LacquerScaffold(
      modeForWidth: (_) => RawNavigationMode.sidebar,
      header: const Text('Workspace'),
      destinations: destinations,
      selectedIndex: selected,
      onDestinationSelected: (next) => setState(() => selected = next),
      body: Center(child: Text(selected == 0 ? 'Home page' : 'Search page')),
    ),
  );
}
```
