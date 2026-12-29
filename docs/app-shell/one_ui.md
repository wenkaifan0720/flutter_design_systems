# App shell in One UI

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/one_ui.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/one_ui.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/one_ui.md) for the sections of one page.

Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui), added with `flutter pub add one_design_ui`. Setup, styles and palettes: [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui.md).

## Navigate a workspace

```dart
import 'package:one_design_ui/one_design_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => OneScaffold(
    destinations: const [
      OneDestination(icon: OneIcon(OneIcons.home), label: 'Home'),
      OneDestination(icon: OneIcon(OneIcons.search), label: 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    body: Center(child: Text(selected == 0 ? 'Home page' : 'Search page')),
  );
}

void main() => runApp(
  const OneApp(
    home: Center(child: NavigateWorkspace()),
  ),
);
```

## Parameters

- `destinations`: The pages to switch between, each with an icon and a label, and `selectedIcon` for the page that is open.
- `selectedIndex`: The index of the page shown.
- `onDestinationSelected`: Called with the index of the chosen page.
- `floatingAction`: The app's main action, beside a phone's bar.
- `sideActions`: Buttons at the top of the list at the side.
- `sideChildren`: What stands under the pages in that list, such as the app's projects.
- `showNavigation`: Whether a phone's bar shows; it goes away while a page is open over the place.
- `bar`: Whether a phone's bar floats or stands at the foot.
- `body`: The content of the chosen page.
- `branches`: With `OneScaffold.branches`: the first page of each place. Each place keeps the pages opened in it while another shows. A press on the open place goes back to its first page.
- `navigatorKeys`: With `OneScaffold.branches`: a key for the navigator of each place, to open a page in one from outside.
- `backBehavior`: With `OneScaffold.branches`: what going back does on the first page of a place. By default it goes to the first place.
- `hideBarOnPush`: With `OneScaffold.branches`: whether the bar of a phone hides while a place has a second page open.

API: [OneScaffold](https://pub.dev/documentation/one_design_ui/latest/one_design_ui/OneScaffold-class.html)

## Shared behaviour

- **Keyboard and focus.** The places are one Tab stop, on the one that is open. The arrow keys go along them, Home and End to the ends, and Enter or Space opens one. F6 moves the focus between the navigation and the page.
- **Screen readers.** Each place is read as a tab, with its label, its place in the row, such as "Tab 1 of 3", and whether it is open. Give each a label, also where only its icon shows.
- **Direction and type.** A rail or a sidebar stands at the reading start. The width of the window decides between it and a bar.
