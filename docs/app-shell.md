# App shell

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs.md) for the sections of one page.

The code and the parameters below are those of [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md), package [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. The same page in another design system: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/spectrum.md), [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/fluent2.md), [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/frosted.md), [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/hyper.md), [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/carbon.md), [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/liquid_glass.md), [Material 3 Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/material_expressive.md), [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/minimal.md), [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/nothing.md), [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/one_ui.md), [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/weui.md), [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/appliance.md), [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/lacquer.md), [Brutalism](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/brutal.md), [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/civic.md), [Claymorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/clay.md), [Gloss](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/gloss.md), [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/ledger.md), [Neumorphism](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/neumorphism.md), [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/northern_lights.md), [Comic](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/comic.md), [Cyberpunk](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/cyberdeck.md), [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/hologram.md), [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/keycap.md), [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/mac_os_9.md), [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/pixel_art.md), [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/polariscope.md), [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/retro_desktop.md), [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/sketch.md), [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/streamline.md), [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/studio.md), [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/terminal.md), [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/windows_95.md), [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/material.md), [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/app-shell/cupertino.md).

## Navigate a workspace

In a wide window it has the header and the menu at the side, on a phone the two bars.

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

- `header`: What is above the page on a desktop, at least 64 high.
- `sider`: The side menu on a desktop, usually an `AntSider`.
- `footer`: What is below the page on a desktop.
- `navBar`: The bar above the page on a phone, usually an `AntNavBar`.
- `tabBar`: The bar below the page on a phone, usually an `AntTabBar`.
- `child`: The current page; null with `branches`.
- `items`: The destinations, in order; null without `branches`.
- `selectedIndex`: The index of the current destination.
- `onChanged`: Called with the index of the pressed destination; null disables them.
- `branches`: Builds the first page of each destination.
- `backBehavior`: What the back button does on the first page of a destination.
- `hideBarOnPush`: Whether the bar at the bottom of a phone is hidden while a page is open over the first one.
- `showBack`: Whether a page that is open over the first one has a back button at the top, on a desktop.

API: [AntLayout](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntLayout-class.html)

## Parameters of AntSider

- `child`: The menu.
- `collapsed`: Whether it has the `collapsedWidth`.
- `onCollapsed`: Called with the new value for `collapsed` when the button at the bottom is pressed; null shows no button.
- `width`: The width.
- `dark`: Whether it has white text on `AntColors.sider`, also in light mode, or with false dark text on `AntColors.container`.
- `header`: What is above the menu and doesn't scroll, such as the logo.
- `footer`: What is below the menu and doesn't scroll.

API: [AntSider](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSider-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the places are one Tab stop, on the one that is open. The arrow keys go along them, Home and End to the ends, and Enter or Space opens one. In most design systems F6 moves the focus between the navigation and the page.
- **Screen readers.** Each place is read with its label and whether it is open, in most design systems as a tab, such as "Tab 1 of 3". Give each a label, also where only its icon shows.
- **Direction and type.** A rail or a sidebar is at the reading start. The width of the window decides between it and a bar.
