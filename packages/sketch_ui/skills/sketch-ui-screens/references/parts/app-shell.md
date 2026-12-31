# App shell: `SketchScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`SketchNavigationBar`](navigation-bar.md) for the bar alone.
- [`SketchNavigationRail`](navigation-rail.md) for the rail alone.
- [`SketchTabBar`](tabs.md) for the sections of one page.

## How it is made

`SketchScaffold(…)`

- `required List<SketchDestination> destinations`: The destinations, in order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the pressed destination.
- `required Widget body`: The content; null with `SketchScaffold.branches`.
- `Widget? header`: The app's name or logo at the top of the side navigation, on one line, such as `Text('Shelf')`.
- `Widget? action`: A button for the app's main action, above the destinations in the rail and the side navigation.
- `Widget? wideAction`: The same button for the side navigation, where there is space for a label; null uses `action`.
- `Widget? sideFooter`: A widget at the bottom of the side navigation, such as the user's account.
- `bool showNavigation = true`: Whether the bar of a phone shows.
- `RawNavigationModeForWidth modeForWidth = SketchScaffold.modeFor`: Chooses a bar, a rail or a side navigation for a width; `modeFor` by default.

`SketchScaffold.branches(…)`: The navigation with a navigator for each destination, which begins with its page in `branches`. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`.

## Its pieces

`RawBranchBackBehavior`: `firstDestination`, `history`, `none`

Used with it: [`SketchDestination`](page.md), [`SketchIcon`](drawn-by-hand.md), [`SketchScreen`](page.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

```dart
import 'package:sketch_ui/sketch_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => SketchScaffold.branches(
    header: const Text('Workspace'),
    destinations: const [
      SketchDestination(icon: SketchIcon(SketchIcons.house), label: 'Home'),
      SketchDestination(icon: SketchIcon(SketchIcons.search), label: 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const SketchScreen(body: Center(child: Text('Home page'))),
      (context) => const SketchScreen(body: Center(child: Text('Search page'))),
    ],
  );
}
```
