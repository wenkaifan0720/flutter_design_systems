# App shell: `AuroraScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`AuroraNavigationBar`](navigation-bar.md) for the bar alone.
- [`AuroraNavigationRail`](navigation-rail.md) for the rail alone.
- [`AuroraTabBar`](tabs.md) for the sections of one page.

## How it is made

`AuroraScaffold(…)`

- `required List<AuroraDestination> destinations`: The destinations in their order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the chosen destination.
- `required Widget body`: The open page.
- `Widget? header`: What is above the destinations in the sidebar, such as the app's name.
- `Widget? footer`: What is at the bottom of the sidebar, such as the account.
- `bool showNavigation = true`: Whether the bar of a phone is shown.
- `RawNavigationModeForWidth modeForWidth = modeFor`: Decides which navigation is shown at a width.

`AuroraScaffold.branches(…)`: The `destinations`, each with a `Navigator` that starts with its page of `branches`. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `AuroraBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`.

Used with it: [`AuroraDestination`](page.md), [`AuroraIcon`](light.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => AuroraScaffold(
    header: const Text('Workspace'),
    destinations: const [
      AuroraDestination(icon: AuroraIcon(AuroraIcons.home), label: 'Home'),
      AuroraDestination(icon: AuroraIcon(AuroraIcons.search), label: 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    body: Center(child: Text(selected == 0 ? 'Home page' : 'Search page')),
  );
}
```
