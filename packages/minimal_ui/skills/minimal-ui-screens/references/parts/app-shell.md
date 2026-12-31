# App shell: `MinimalAppShell`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`MinimalNavigationBar`](navigation-bar.md) for the bar alone.
- [`MinimalNavigationRail`](navigation-rail.md) for the rail alone.
- [`MinimalTabBar`](tabs.md) for the sections of one page.

## How it is made

`MinimalAppShell(…)`

- `required List<MinimalNavItem> destinations`: The pages.
- `required int selectedIndex`: The index of the current page.
- `required ValueChanged<int>? onDestinationSelected`: Called with the index of the page that is pressed, also for the current one; null disables them.
- `required Widget body`: The current page; null with `branches`.
- `MinimalShellAction? action`: The most important action of the app, as a button on every page.
- `Widget? header`: Something at the top of the sidebar, such as the app's name.
- `double sidebarWidth = defaultSidebarWidth`: The width of the sidebar.
- `bool extended = true`: Whether a wide window has the sidebar; if not, it has the rail.
- `ValueChanged<bool>? onExtendedChanged`: Called with the new value of `extended` by a button that folds the sidebar; null leaves the button out.

`MinimalAppShell.branches(…)`: A shell that shows the page of `branches` with the index `selectedIndex`, each with its own navigator. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`. Without `body`.

## Its pieces

`MinimalShellAction(…)`: The most important action of an app, for a `MinimalAppShell`.

- `required Widget icon`: The icon.
- `required void Function(BuildContext) onPressed`: Called when pressed, with the context of the button.
- `String? label`: The label in the sidebar, and the name for a screen reader elsewhere; `MinimalLocalizations.create` when null.
- `bool primary = false`: Whether its button is in the accent colour.

`RawBranchBackBehavior`: `firstDestination`, `history`, `none`

Used with it: [`MinimalAppBar`](app-bar.md), [`MinimalNavItem`](page.md), [`MinimalScaffold`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

```dart
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => MinimalAppShell.branches(
    header: const Text('Workspace'),
    destinations: const [
      MinimalNavItem(Icon(LucideIcons.house), 'Home'),
      MinimalNavItem(Icon(LucideIcons.search), 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const MinimalScaffold(
        topBar: MinimalAppBar(title: 'Home'),
        body: Center(child: Text('Home page')),
      ),
      (context) => const MinimalScaffold(
        topBar: MinimalAppBar(title: 'Search'),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}
```
