# App shell: `CivicAppShell`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`CivicNavigationBar`](navigation-bar.md) for the bar alone.
- [`CivicNavigationBar`](navigation-rail.md) for the rail alone.
- [`CivicTabBar`](tabs.md) for the sections of one page.

## How it is made

`CivicAppShell(…)`

- `required List<CivicNavigationDestination> destinations`: The items, in order.
- `required int selectedIndex`: The index of the current item.
- `required ValueChanged<int>? onDestinationSelected`: Called with the index of the pressed item, also when it is the current one; null disables them.
- `required Widget child`: The current page; null with `branches`.
- `CivicShellAction? action`: A button beside the items; null for none.
- `String? brand`: The name of the service, above the items from a window width of `CivicLayout.expanded`.
- `bool showPlaces = true`: Whether the navigation at the bottom is shown.

`CivicAppShell.branches(…)`: A frame in which every item has pages of its own, starting with the one in `branches`. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `child`.

## Its pieces

`CivicNavigationDestination(…)`: An item of a `CivicNavigationBar`, a `CivicSideNavigation` or a `CivicAppShell`.

- `required Widget icon`: The icon.
- `required String label`: The label.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `Widget? selectedIcon`: The icon while it is the current page; `icon` when null.

`CivicScreen(…)`: A page: a `topBar` and the `body` with margins, at most `CivicThemeData.measure` wide.

- `required Widget body`: The page's content.
- `Widget? topBar`: The bar at the top, usually a `CivicTopBar`; null shows none.
- `bool scroll = true`: Whether the page scrolls.
- `bool fullBleed = false`: Whether `body` fills the page without margins, such as a map.
- `String? skipLinkLabel`: The label of a link that jumps over the navigation to the content, for the keyboard and screen readers.

`CivicShellAction(…)`: A button in the navigation of a `CivicAppShell`, for the most common action of the app.

- `required Widget icon`: The icon.
- `required void Function(BuildContext) onPressed`: Called when pressed.
- `String? label`: The label, which also names the button for a screen reader.
- `bool accent = false`: Whether it has the action colour, to stand out.

`RawBranchBackBehavior`: `firstDestination`, `history`, `none`

Used with it: [`CivicTopBar`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

```dart
import 'package:civic_ui/civic_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => CivicAppShell.branches(
    brand: 'Workspace',
    destinations: const [
      CivicNavigationDestination(icon: Icon(LucideIcons.house), label: 'Home'),
      CivicNavigationDestination(
        icon: Icon(LucideIcons.search),
        label: 'Search',
      ),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const CivicScreen(
        topBar: CivicTopBar(title: Text('Home')),
        body: Center(child: Text('Home page')),
      ),
      (context) => const CivicScreen(
        topBar: CivicTopBar(title: Text('Search')),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}
```
