# App shell: `NothingScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`NothingNavigationBar`](navigation-bar.md) for the bar alone.
- [`NothingNavigationRail`](navigation-rail.md) for the rail alone.
- [`NothingTabBar`](tabs.md) for the sections of one page.

## How it is made

`NothingScaffold(…)`

- `required List<NothingDestination> destinations`: The destinations in their order.
- `required int selectedIndex`: The index of the selected destination.
- `required ValueChanged<int> onDestinationSelected`: Called with the index of the chosen destination.
- `required Widget body`: The open page.
- `Widget? action`: The button beside the bar of a phone.
- `Widget? header`: What is above the destinations in the sidebar, such as the app's name.
- `Widget? footer`: What is at the bottom of the sidebar, such as the account.
- `bool showNavigation = true`: Whether the bar of a phone is shown.
- `RawNavigationModeForWidth modeForWidth = modeFor`: Decides which navigation is shown at a width.

`NothingScaffold.branches(…)`: The `destinations`, each with a `Navigator` that starts with its page of `branches`. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `NothingBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Without `body`.

Used with it: [`NothingDestination`](page.md), [`NothingIcon`](icons-and-pictures.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

```dart
import 'package:nothing_ui/nothing_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => NothingScaffold(
    header: const Text('Workspace'),
    destinations: const [
      NothingDestination(icon: NothingIcon(NothingIcons.home), label: 'Home'),
      NothingDestination(
        icon: NothingIcon(NothingIcons.search),
        label: 'Search',
      ),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    body: Center(child: Text(selected == 0 ? 'Home page' : 'Search page')),
  );
}
```
