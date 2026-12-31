# App shell: `ExpressiveAppShell`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`ExpressiveNavigationBar`](navigation-bar.md) for the bar alone.
- [`ExpressiveNavigationRail`](navigation-rail.md) for the rail alone.
- [`ExpressiveTabBar`](tabs.md) for the sections of one page.

## How it is made

`ExpressiveAppShell(…)`

- `required List<ExpressiveNavItem> destinations`: The destinations, in order: three to five on a phone.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the destination pressed, also when it is the selected one, which then goes back to its first page.
- `required Widget body`: The current page; null with `branches`.
- `bool showNavigation = true`: Whether the bar of a phone is shown, with a `body`.
- `Widget? action`: The app's most important action, usually an `ExpressiveFloatingActionButton`.

`ExpressiveAppShell.branches(…)`: A layout in which every destination keeps its own pages. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`, `showNavigation`.

## Its pieces

`ExpressiveScaffold(…)`: A page: the bar at its top, its content, which scrolls by itself, and what is at its bottom.

- `required Widget body`: The page's content.
- `Widget? title`: The title of the bar that the page gets without a `topBar`.
- `Widget? topBar`: The bar at the top, usually an `ExpressiveAppBar`.
- `Widget? bottomNav`: A bar at the bottom, on a page outside an `ExpressiveAppShell`, which has its own.
- `Widget? footer`: Something that stays at the bottom, such as buttons.
- `Widget? floating`: Something over the content in the bottom corner, such as an `ExpressiveFloatingActionButton`.
- `bool scroll = true`: Whether `body` scrolls.
- `EdgeInsetsGeometry? padding`: The space around the content when it scrolls; `defaultPadding` when null.
- `bool fullBleed = false`: Whether `body` begins behind the status bar and the bar, as for a picture.

Has to be true: `footer == null || floating == null`.

`RawBranchBackBehavior`: `firstDestination`, `history`, `none`

Used with it: [`ExpressiveAppBar`](app-bar.md), [`ExpressiveNavItem`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => ExpressiveAppShell.branches(
    destinations: const [
      ExpressiveNavItem(Icon(ExpressiveSymbols.home), Text('Home')),
      ExpressiveNavItem(Icon(ExpressiveSymbols.search), Text('Search')),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const ExpressiveScaffold(
        topBar: ExpressiveAppBar(title: Text('Home')),
        body: Center(child: Text('Home page')),
      ),
      (context) => const ExpressiveScaffold(
        topBar: ExpressiveAppBar(title: Text('Search')),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}
```
