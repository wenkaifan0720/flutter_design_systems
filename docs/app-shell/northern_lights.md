# App shell in Northern Lights

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/northern_lights.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/northern_lights.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/northern_lights.md) for the sections of one page.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Navigate a workspace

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

void main() => runApp(
  const AuroraApp(
    home: Center(child: NavigateWorkspace()),
  ),
);
```

## Parameters

- `destinations`: The pages to switch between, each with an icon and a label.
- `selectedIndex`: The index of the page shown.
- `onDestinationSelected`: Called with the index of the chosen page.
- `header`: The app's name, above the rail or the sidebar.
- `modeForWidth`: Which navigation shows at a given width: a bar on a phone, then a rail, then a sidebar.
- `body`: The content of the chosen page.
- `branches`: With `AuroraScaffold.branches`: the first page of each place. Each place keeps the pages opened in it while another shows.
- `backBehavior`: With `AuroraScaffold.branches`: what going back does on the first page of a place. By default it goes to the first place.
- `hideBarOnPush`: With `AuroraScaffold.branches`: whether the bar of a phone hides while a place has a second page open.

API: [AuroraScaffold](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraScaffold-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to a destination and activate it. The current page stays in the same shell while the content changes.
- **Screen readers.** Read the destinations and their selected state, then locate the content of the current page.
- **Direction and type.** Compare where navigation sits at phone and desktop widths. Try larger text and RTL while Search is selected.
