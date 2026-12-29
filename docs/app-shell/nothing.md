# App shell in Nothing OS

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/nothing.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/nothing.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/nothing.md) for the sections of one page.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Navigate a workspace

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

void main() => runApp(
  const NothingApp(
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
- `branches`: With `NothingScaffold.branches`: the first page of each place. Each place keeps the pages opened in it while another shows.
- `backBehavior`: With `NothingScaffold.branches`: what going back does on the first page of a place. By default it goes to the first place.
- `hideBarOnPush`: With `NothingScaffold.branches`: whether the bar of a phone hides while a place has a second page open.
- `action`: The round button beside the bar of a phone, for the main action of a page. A wide window does not show it.
- `footer`: What stands at the foot of the sidebar, for example who is signed in.
- `showNavigation`: Whether the bar of a phone shows. It slides out of the window when this turns false.
- `navigatorKeys`: With `NothingScaffold.branches`: a key for the navigator of each place, to open a page in one from outside.

API: [NothingScaffold](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingScaffold-class.html)

## Shared behaviour

- **Keyboard and focus.** The places are one Tab stop, on the one that is open. The arrow keys go along them, Home and End to the ends, and Enter or Space opens one. F6 moves the focus between the navigation and the page.
- **Screen readers.** Each place is read as a tab, with its label, its place in the row, such as "Tab 1 of 3", and whether it is open. Give each a label, also where only its icon shows.
- **Direction and type.** A rail or a sidebar stands at the reading start. The width of the window decides between it and a bar.
