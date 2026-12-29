# App shell in HyperOS

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/hyper.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/hyper.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/hyper.md) for the sections of one page.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Navigate a workspace

In a window at least 760 wide the pages stand in a list at the side. When the list is put away, they stand in a small bar at the top.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

// A picture of the app's own: here the colours of an evening sky.
const evening = HyperBackdrop(
  shade: Color(0xFF3C4A80),
  picture: DecoratedBox(
    decoration: BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [Color(0xFF2B4380), Color(0xFF8A6A9E), Color(0xFFE3A07E)],
      ),
    ),
  ),
);

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0, notes = 0;

  @override
  Widget build(BuildContext context) => HyperScaffold(
    backdrop: evening,
    destinations: const [
      HyperDestination(icon: HyperIcon(HyperIcons.home), label: 'Home'),
      HyperDestination(icon: HyperIcon(HyperIcons.search), label: 'Search'),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    floatingAction: HyperFloatingActionButton(
      icon: const HyperIcon(HyperIcons.add),
      semanticLabel: 'Add a note',
      onPressed: () => setState(() => notes++),
    ),
    body: Column(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 12,
      children: [
        Text(selected == 0 ? 'Home page' : 'Search page'),
        HyperCard(child: Text('Notes: $notes')),
      ],
    ),
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: NavigateWorkspace()),
  ),
);
```

## Parameters

- `destinations`: The pages to switch between, each with an icon and a label, and a short count in `badge`.
- `selectedIndex`: The index of the page shown.
- `onDestinationSelected`: Called with the index of the chosen page.
- `floatingAction`: The app's main action, the round button beside a phone's bar.
- `sideActions`: Buttons at the top of the list at the side.
- `sideChildren`: What stands under the pages in that list, such as the app's projects.
- `showNavigation`: Whether a phone's bar shows; it goes away while a page is open over the place.
- `bar`: Whether a phone's bar floats over the page (`HyperBarPlace.floating`) or stands at its foot from side to side (`HyperBarPlace.fixed`).
- `backdrop`: A picture behind the page. The bar, the cards and the list at the side are glass over it.
- `body`: The content of the chosen page.
- `branches`: With `HyperScaffold.branches`: the first page of each place. Each place keeps the pages opened in it while another shows. A press on the open place goes back to its first page.
- `navigatorKeys`: With `HyperScaffold.branches`: a key for the navigator of each place, to open a page in one from outside.
- `backBehavior`: With `HyperScaffold.branches`: what going back does on the first page of a place. By default it goes to the first place.
- `hideBarOnPush`: With `HyperScaffold.branches`: whether the bar of a phone hides while a place has a second page open.
- `style`: The feel for the bar and the rail: `corners: 0` makes them square, `lift` is how strong their shadow is, and `glass` what shows through them.

API: [HyperScaffold](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperScaffold-class.html)

## Shared behaviour

- **Keyboard and focus.** The places are one Tab stop, on the one that is open. The arrow keys go along them, Home and End to the ends, and Enter or Space opens one. F6 moves the focus between the navigation and the page.
- **Screen readers.** Each place is read as a tab, with its label, its place in the row, such as "Tab 1 of 3", and whether it is open. Give each a label, also where only its icon shows.
- **Direction and type.** A rail or a sidebar stands at the reading start. The width of the window decides between it and a bar.
