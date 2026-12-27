# App shell in Claymorphism

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/clay.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/clay.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/clay.md) for the sections of one page.

Package: [`clay_ui`](https://pub.dev/packages/clay_ui), added with `flutter pub add clay_ui`. Setup, styles and palettes: [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/clay.md).

## Navigate a workspace

```dart
import 'package:clay_ui/clay_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => ClayScaffold.branches(
    destinations: const [
      ClayDestination(icon: Icon(LucideIcons.house), label: Text('Home')),
      ClayDestination(icon: Icon(LucideIcons.search), label: Text('Search')),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const ClayScreen(
        topBar: ClayTopBar(title: Text('Home')),
        body: Center(child: Text('Home page')),
      ),
      (context) => const ClayScreen(
        topBar: ClayTopBar(title: Text('Search')),
        body: Center(child: Text('Search page')),
      ),
    ],
  );
}

void main() => runApp(
  const ClayApp(
    home: Center(child: NavigateWorkspace()),
  ),
);
```

## Parameters

- `destinations`: The destinations, each an icon and a label, in reading order.
- `selectedIndex`: The place on screen.
- `onDestinationSelected`: Receives the place the reader chooses.
- `branches`: Builds each place’s first page; each place keeps its own pages, and choosing it again returns to its first.

API: [ClayScaffold](https://pub.dev/documentation/clay_ui/latest/clay_ui/ClayScaffold-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to a destination and activate it. The current page stays in the same shell while the content changes.
- **Screen readers.** Read the destinations and their selected state, then locate the content of the current page.
- **Direction and type.** Compare where navigation sits at phone and desktop widths. Try larger text and RTL while Search is selected.
