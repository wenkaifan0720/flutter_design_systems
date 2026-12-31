# App shell: `LacquerScaffold`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`LacquerNavigationBar`](navigation-bar.md) for the bar alone.
- [`LacquerNavigationRail`](navigation-rail.md) for the rail alone.
- [`LacquerTabBar`](tabs.md) for the sections of one page.

## How it is made

With the constructors and parameters on the page [Navigation drawer](navigation-drawer.md): it is the same component.

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

```dart
import 'package:lacquer_ui/lacquer_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => LacquerScaffold.branches(
    header: const Text('Workspace'),
    destinations: const [
      LacquerDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
      LacquerDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const LacquerScreen(body: Center(child: Text('Home page'))),
      (context) =>
          const LacquerScreen(body: Center(child: Text('Search page'))),
    ],
  );
}
```
