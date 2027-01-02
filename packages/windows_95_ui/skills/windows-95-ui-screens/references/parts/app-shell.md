# App shell: `Win95Scaffold.branches`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`Win95NavigationBar`](navigation-bar.md) for the bar alone.
- [`Win95NavigationRail`](navigation-rail.md) for the rail alone.
- [`Win95Tabs`](tabs.md) for the sections of one page.

## How it is made

`Win95Scaffold.branches(…)`

- `required List<Win95Destination> destinations`: The places of the app.
- `required int selectedIndex`: The index of the current place.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the place that the user selects.
- `required List<Widget Function(BuildContext)> branches`: The first page of each place, often a `Win95Scaffold`; null with `body`.
- `List<GlobalKey<NavigatorState>>? navigatorKeys`: Keys for the navigators of the places, to open a page from outside.
- `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`: Where the back button goes from the first page of a place.
- `bool hideBarOnPush = true`: Whether the tabs at the bottom go while a page is open over the first one.
- `bool showNavigation = true`: Whether the places show.
- `Widget? header`: Something above the list at the side of a wide window, such as the name of the app.
- `Widget? footer`: Something below that list, such as the account.
- `RawNavigationModeForWidth modeForWidth = modeFor`: Whether the places are tabs, buttons at the side or a list, for the width of the window.

Used with it: [`Win95Destination`](page.md), [`Win95Icon`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});

  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => Win95Scaffold.branches(
    header: const Text('Workspace'),
    destinations: const [
      Win95Destination(icon: Win95Icon(Win95Icons.home), label: 'Home'),
      Win95Destination(icon: Win95Icon(Win95Icons.search), label: 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const Center(child: Text('Home page')),
      (context) => const Center(child: Text('Search page')),
    ],
  );
}
```
