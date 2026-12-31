# App shell: `LedgerAppShell`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`LedgerNavBar`](navigation-bar.md) for the bar alone.
- [`LedgerSideBar`](navigation-rail.md) for the rail alone.
- [`LedgerTabs`](tabs.md) for the sections of one page.

## How it is made

`LedgerAppShell(…)`

- `required List<LedgerNavItem> destinations`: The destinations.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the destination that is pressed.
- `required Widget body`: The page of the selected destination; null with `branches`.
- `Widget? brand`: The app's name in the sidebar; null shows none.
- `bool raised = true`: Whether the middle one of five destinations is the main action, as a round button on a phone.
- `LedgerShellAction? action`: The main action, when it isn't one of the `destinations`.

`LedgerAppShell.branches(…)`: A layout in which each destination has pages of its own, starting with its page in `branches`. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`.

## Its pieces

`LedgerNavItem(icon, label, …)`: A destination of a `LedgerNavBar`, a `LedgerSideBar` or a `LedgerAppShell`.

- `Widget icon`: Its icon, usually an `Icon`.
- `String label`: Its label.
- `Widget? selectedIcon`: The icon while it is selected; null keeps `icon`.

`LedgerNavItem.action(…)`: The main action among the destinations, shown as a round button in the tab bar and as a button called `actionLabel` in the sidebar. Also takes `required String actionLabel`. Without `selectedIcon`.

`RawBranchBackBehavior`: `firstDestination`, `history`, `none`

Used with it: [`LedgerScreen`](page.md), [`LedgerShellAction`](page.md), [`LedgerTopBar`](app-bar.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

```dart
import 'package:ledger_ui/ledger_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => LedgerAppShell.branches(
    brand: Text('Workspace'),
    destinations: const [
      LedgerNavItem(Icon(LucideIcons.house), 'Home'),
      LedgerNavItem(Icon(LucideIcons.search), 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const LedgerScreen(
        topBar: LedgerTopBar(title: Text('Home')),
        body: Center(child: Text('Home page')),
      ),
      (context) => const LedgerScreen(
        topBar: LedgerTopBar(title: Text('Search')),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}
```
