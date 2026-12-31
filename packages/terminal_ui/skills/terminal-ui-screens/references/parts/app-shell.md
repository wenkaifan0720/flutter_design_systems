# App shell: `TermScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`TermNavigationBar`](navigation-bar.md) for the bar alone.
- [`TermNavigationRail`](navigation-rail.md) for the rail alone.
- [`TermTabBar`](tabs.md) for the sections of one page.

## How it is made

`TermScaffold(…)`

- `required Widget body`: The content; null with `branches`.
- `Widget? topBar`: What is above the content, usually a `TermTopBar`.
- `Widget? statusLine`: What is below the content, usually a `TermStatusLine`.
- `List<TermNavigationDestination> destinations = const []`: The app's pages; without any there is no navigation bar.
- `int selectedIndex = 0`: The open page.
- `ValueChanged<int>? onDestinationSelected`: Called with the page that is chosen.
- `Widget? title`: The title of the side bar on a wide window.

`TermScaffold.branches(…)`: A frame whose `destinations` each keep their own pages. Also takes `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `RawBranchBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`. Needs `destinations`, `selectedIndex`, `onDestinationSelected`. Without `body`.

## Its pieces

`RawBranchBackBehavior`: `firstDestination`, `history`, `none`

Used with it: [`TermNavigationDestination`](screen.md), [`TermScreen`](screen.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

```dart
import 'package:terminal_ui/terminal_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => TermScaffold.branches(
    title: Text('workspace'),
    destinations: const [
      TermNavigationDestination(label: Text('home'), glyph: Text('~')),
      TermNavigationDestination(label: Text('search'), glyph: Text('/')),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) =>
          const TermScreen(title: Text('home'), body: Text('home page')),
      (context) =>
          const TermScreen(title: Text('search'), body: Text('search page')),
    ],
  );
}
```
