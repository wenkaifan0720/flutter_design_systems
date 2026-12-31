# App shell: `ApplianceScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`ApplianceNavigationBar`](navigation-bar.md) for the bar alone.
- [`ApplianceNavigationRail`](navigation-rail.md) for the rail alone.
- [`ApplianceTabBar`](tabs.md) for the sections of one page.

## How it is made

`ApplianceScaffold(…)`

- `required List<ApplianceDestination> destinations`: The destinations, in order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onSelected`: Called with the index of the destination the user pressed.
- `required Widget body`: The page of the selected destination; null with `branches`.
- `Widget? header`: A widget at the top of the side navigation, as a logo.
- `Widget? railLeading`: A widget at the top of the rail, as a logo.
- `Widget? sideFooter`: A widget at the bottom of the side navigation.
- `String? sideLegend`: A small heading in capitals above the destinations in the side navigation.
- `ApplianceShellAction? action`: The main action of the app; null for none.
- `bool showNavigation = true`: Whether the bar of a phone shows; hide it when a page covers the destination.

`ApplianceScaffold.branches(…)`: Navigation in which each destination has a navigator of its own, which begins with its page in `branches`. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`. Without `body`, `showNavigation`.

## Its pieces

`ApplianceDestination(…)`: A destination of the app's navigation.

- `required Widget icon`: The icon.
- `Widget? selectedIcon`: The icon when it is selected; null uses `icon`.
- `required Widget label`: The label: a `Text` or any widget.
- `String? badge`: A small text beside it, as a number of new things; null for none.

`ApplianceShellAction(…)`: The main action of an app, as to add something: a button at the end of the bar on a phone, at the top of the rail on a tablet and at the top of the side navigation on a desktop.

- `required Widget icon`: The icon.
- `required void Function(BuildContext) onPressed`: Called when it is pressed, with a context below the app's navigator.
- `Widget? label`: The label: a `Text` or any widget.
- `bool accent = false`: Whether the button has the accent colour.

`RawBranchBackBehavior`: `firstDestination`, `history`, `none`

Used with it: [`ApplianceAppBar`](app-bar.md), [`ApplianceScreen`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

```dart
import 'package:appliance_ui/appliance_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => ApplianceScaffold.branches(
    header: const Text('Workspace'),
    destinations: const [
      ApplianceDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
      ApplianceDestination(
        icon: Icon(LucideIcons.search),
        label: Text('Search'),
      ),
    ],
    selectedIndex: selected,
    onSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const ApplianceScreen(
        topBar: ApplianceAppBar(title: Text('Home')),
        body: Center(child: Text('Home page')),
      ),
      (context) => const ApplianceScreen(
        topBar: ApplianceAppBar(title: Text('Search')),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}
```
