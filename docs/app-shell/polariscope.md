# App shell in Polariscope

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/polariscope.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/polariscope.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/polariscope.md) for the sections of one page.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Navigate a workspace

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => PolariscopeScaffold.branches(
    header: const Text('Workspace'),
    destinations: const [
      PolariscopeDestination(
        icon: PolariscopeIcon(PolariscopeIcons.home),
        label: 'Home',
      ),
      PolariscopeDestination(
        icon: PolariscopeIcon(PolariscopeIcons.search),
        label: 'Search',
      ),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    branches: [
      (context) => const Center(child: Text('Home page')),
      (context) => const Center(child: Text('Search page')),
    ],
  );
}

void main() => runApp(
  const PolariscopeApp(
    home: Center(child: NavigateWorkspace()),
  ),
);
```

## Parameters

- `destinations`: The places, each a glyph and a label.
- `selectedIndex`: The place shown.
- `onDestinationSelected`: Receives the chosen place's index.
- `branches`: With `PolariscopeScaffold.branches`: a builder per place, each on a navigator of its own that keeps its history.
- `header`: The app's name over the rail or sidebar.
- `action`: A key over the places.
- `modeForWidth`: Which navigation a width gets: a bar under 600 px, a rail under 1024 px, then a sidebar.

API: [PolariscopeScaffold](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeScaffold-class.html)

## Shared behaviour

- **Keyboard and focus.** The places are one Tab stop, on the one that is open. The arrow keys go along them, Home and End to the ends, and Enter or Space opens one. F6 moves the focus between the navigation and the page.
- **Screen readers.** Each place is read as a tab, with its label, its place in the row, such as "Tab 1 of 3", and whether it is open. Give each a label, also where only its icon shows.
- **Direction and type.** A rail or a sidebar stands at the reading start. The width of the window decides between it and a bar.
