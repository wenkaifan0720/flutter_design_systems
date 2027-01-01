# App shell: `Fluent2AppShell`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`Fluent2NavigationBar`](navigation-bar.md) for the bar alone.
- [`Fluent2NavigationRail`](navigation-rail.md) for the rail alone.
- [`Fluent2TabList`](tabs.md) for the sections of one page.

## How it is made

`Fluent2AppShell(…)`

- `required List<Fluent2NavItem> destinations`: The destinations, in order.
- `List<Fluent2NavItem> footer = const []`: The destinations at the bottom of the rail and the pane, such as Settings.
- `required int selectedIndex`: The index of the current destination.
- `required ValueChanged<int>? onDestinationSelected`: Called with the index of the pressed destination, also when it is the current one.
- `required Widget body`: The page; null with `branches`.
- `Fluent2ShellAction? action`: The app's main action, available on every destination.
- `Widget? header`: Shown at the top of the pane, such as the app's name.
- `double? sidebarWidth`: The width of the pane.

`Fluent2AppShell.branches(…)`: A shell where each destination has its own navigator and starts on its page in `branches`. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`. Without `body`.

## Its pieces

`Fluent2NavItem(icon, label, selectedIcon, labelWidget)`: A destination in the tab bar or the navigation pane.

- `Widget icon`: The icon.
- `String label`: The label, also the name for a screen reader.
- `Widget? selectedIcon`: The icon while selected; when null, `icon` is drawn filled, or on Windows as it is.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.

`RawBranchBackBehavior`: `firstDestination`, `history`, `none`

Used with it: [`Fluent2AppBar`](app-bar.md), [`Fluent2Scaffold`](page.md), [`Fluent2ShellAction`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => Fluent2AppShell.branches(
    header: const Text('Workspace'),
    destinations: const [
      Fluent2NavItem(Icon(Fluent2Icons.home), 'Home'),
      Fluent2NavItem(Icon(Fluent2Icons.search), 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const Fluent2Scaffold(
        topBar: Fluent2AppBar(title: Text('Home')),
        body: Center(child: Text('Home page')),
      ),
      (context) => const Fluent2Scaffold(
        topBar: Fluent2AppBar(title: Text('Search')),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}
```
