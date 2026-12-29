# App shell in Adobe Spectrum

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/spectrum.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/spectrum.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/spectrum.md) for the sections of one page.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Navigate a workspace

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});
  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => SpectrumScaffold(
    header: const Text('Workspace'),
    destinations: const [
      SpectrumDestination(
        icon: SpectrumIcon(SpectrumIcons.home),
        label: 'Home',
      ),
      SpectrumDestination(
        icon: SpectrumIcon(SpectrumIcons.search),
        label: 'Search',
      ),
    ],
    selectedIndex: selected,
    onDestinationSelected: (next) => setState(() => selected = next),
    body: Center(child: Text(selected == 0 ? 'Home page' : 'Search page')),
  );
}

void main() => runApp(
  const SpectrumApp(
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
- `branches`: With `SpectrumScaffold.branches`: the first page of each place. Each place keeps the pages opened in it while another shows.
- `backBehavior`: With `SpectrumScaffold.branches`: what going back does on the first page of a place. By default it goes to the first place.
- `hideBarOnPush`: With `SpectrumScaffold.branches`: whether the bar of a phone hides while a place has a second page open.

API: [SpectrumScaffold](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumScaffold-class.html)

## Shared behaviour

- **Keyboard and focus.** The places are one Tab stop, on the one that is open. The arrow keys go along them, Home and End to the ends, and Enter or Space opens one. F6 moves the focus between the navigation and the page.
- **Screen readers.** Each place is read as a tab, with its label, its place in the row, such as "Tab 1 of 3", and whether it is open. Give each a label, also where only its icon shows.
- **Direction and type.** A rail or a sidebar stands at the reading start. The width of the window decides between it and a bar.
