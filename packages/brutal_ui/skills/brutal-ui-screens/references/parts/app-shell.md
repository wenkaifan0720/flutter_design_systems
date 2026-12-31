# App shell: `BrutalAppShell`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`BrutalNavigationBar`](navigation-bar.md) for the bar alone.
- [`BrutalNavigationRail`](navigation-rail.md) for the rail alone.
- [`BrutalTabBar`](tabs.md) for the sections of one page.

## How it is made

`BrutalAppShell(…)`

- `required List<BrutalDestination> destinations`: The main pages, as in a `BrutalScaffold`.
- `required int selectedIndex`: The index of the page shown.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of a page when it is chosen.
- `required Widget child`: Your own pages; null with `BrutalAppShell.branches`.
- `BrutalShellAction? action`: The main button of the app, over its main pages.
- `Widget? brand`: The name of the app at the top of the rail or the sidebar, usually a `BrutalBrand` or a logo.
- `bool showPlaces = true`: Whether the bar of a phone is shown, as when a page of your own covers a main page.
- `RawNavigationModeForWidth modeForWidth = BrutalAppShell.modeFor`: Chooses the navigation for a width; `modeFor` by default.

`BrutalAppShell.branches(…)`: The navigation with the open pages of each main page, starting with its page in `branches`. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `child`.

## Its pieces

`BrutalDestination(…)`: A main page of the app, for the navigation.

- `required Widget icon`: The icon.
- `Widget? selectedIcon`: The icon while the page is selected; null uses `icon`.
- `required Widget label`: The name.

`RawBranchBackBehavior`: `firstDestination`, `history`, `none`

Used with it: [`BrutalScreen`](page.md), [`BrutalShellAction`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

```dart
import 'package:brutal_ui/brutal_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => BrutalAppShell.branches(
    brand: Text('Workspace'),
    destinations: const [
      BrutalDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
      BrutalDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const BrutalScreen(body: Center(child: Text('Home page'))),
      (context) => const BrutalScreen(body: Center(child: Text('Search page'))),
    ],
  );
}
```
