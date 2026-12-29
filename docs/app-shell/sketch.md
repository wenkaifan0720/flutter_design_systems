# App shell in Sketch

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/sketch.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/sketch.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/sketch.md) for the sections of one page.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Navigate a workspace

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

void main() => runApp(
  const SketchApp(
    home: Center(child: NavigateWorkspace()),
  ),
);
```

## Parameters

- `destinations`: The destinations.
- `selectedIndex`: The current place.
- `onDestinationSelected`: Called with the place chosen.
- `body`: The app's own pages (`SketchScaffold`); null for `SketchScaffold.branches`.
- `header`: The side column's header (from 1024): the app's name.
- `action`: A key over the rail's destinations (600 to 1024): the main action.
- `wideAction`: The same action as a button with a label, under the side column's header.
- `sideFooter`: The side column's foot.
- `showNavigation`: Whether the navigation bar shows on a phone.
- `modeForWidth`: How the destinations show at the shell's width: `modeFor` by default.

API: [SketchScaffold](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchScaffold-class.html)

## Shared behaviour

- **Keyboard and focus.** The places are one Tab stop, on the one that is open. The arrow keys go along them, Home and End to the ends, and Enter or Space opens one. F6 moves the focus between the navigation and the page.
- **Screen readers.** Each place is read as a tab, with its label, its place in the row, such as "Tab 1 of 3", and whether it is open. Give each a label, also where only its icon shows.
- **Direction and type.** A rail or a sidebar stands at the reading start. The width of the window decides between it and a bar.
