# App shell

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs.md) for the sections of one page.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/keycap.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/terminal.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/cupertino.md).

## Navigate a workspace

In a wide window it has the header and the list at its side, on a phone the two bars.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class NavigateWorkspace extends StatefulWidget {
  const NavigateWorkspace({super.key});

  @override
  State<NavigateWorkspace> createState() => _NavigateWorkspaceState();
}

class _NavigateWorkspaceState extends State<NavigateWorkspace> {
  static const pages = [
    ('Home', AntIcon(AntIcons.homeOutlined)),
    ('Search', AntIcon(AntIcons.searchOutlined)),
  ];
  int selected = 0;

  void open(int page) => setState(() => selected = page);

  // A narrow window has the bars, a wider one the list at its side.
  @override
  Widget build(BuildContext context) => AntLayout(
    navBar: const AntNavBar(title: Text('Workspace')),
    sider: AntSider(
      child: AntMenu<int>(
        value: selected,
        onChanged: open,
        items: [
          for (final (i, (name, icon)) in pages.indexed)
            AntMenuItem(value: i, label: name, icon: icon),
        ],
      ),
    ),
    tabBar: AntTabBar(
      selectedIndex: selected,
      onChanged: open,
      items: [
        for (final (name, icon) in pages)
          AntTabBarItem(label: name, icon: icon),
      ],
    ),
    child: Center(child: Text('${pages[selected].$1} page')),
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: NavigateWorkspace()),
  ),
);
```

## Parameters

- `header`: What stands over the page on a computer, 64 high or as high as it needs.
- `sider`: What stands beside it on a computer: an `AntSider`.
- `footer`: What stands under it on a computer.
- `navBar`: What stands over the page on a phone: an `AntNavBar`.
- `tabBar`: What stands under it on a phone: an `AntTabBar`.
- `child`: The page.
- `items`: With `AntLayout.branches`: the places, for the bar of a phone and the menu at the side.
- `selectedIndex`: With `AntLayout.branches`: the index of the place that shows.
- `onChanged`: With `AntLayout.branches`: called with the index of the chosen place.
- `branches`: With `AntLayout.branches`: the first page of each place. Each place keeps the pages opened in it while another shows.
- `backBehavior`: With `AntLayout.branches`: what going back does on the first page of a place. By default it goes to the first place.
- `hideBarOnPush`: With `AntLayout.branches`: whether the bar of a phone hides while a place has a second page open.
- `showBack`: With `AntLayout.branches`: whether a second page has a way back at its head on a computer. An `AntNavBar` or an `AntBreadcrumb` on the page takes its place.

API: [AntLayout](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntLayout-class.html)

## Parameters of AntSider

- `child`: The menu.
- `collapsed`: Whether it is drawn in.
- `onCollapsed`: Called with whether it is to be drawn in: a bar at its foot when given.
- `width`: How wide it is.
- `dark`: Whether its words are white, in a light app too. When null, its ground says it.
- `header`: What stands over the menu and does not scroll: the app's sign.
- `footer`: What stands under the menu and does not scroll.

API: [AntSider](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSider-class.html)

## Shared behaviour

- **Keyboard and focus.** The places are one Tab stop, on the one that is open. The arrow keys go along them, Home and End to the ends, and Enter or Space opens one. F6 moves the focus between the navigation and the page.
- **Screen readers.** Each place is read as a tab, with its label, its place in the row, such as "Tab 1 of 3", and whether it is open. Give each a label, also where only its icon shows.
- **Direction and type.** A rail or a sidebar stands at the reading start. The width of the window decides between it and a bar.
