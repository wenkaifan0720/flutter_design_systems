# App shell in Ant Design

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/ant.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/ant.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/ant.md) for the sections of one page.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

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
        dark: true,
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

API: [AntLayout](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntLayout-class.html)

## Parameters of AntSider

- `child`: The menu.
- `collapsed`: Whether it is drawn in.
- `onCollapsed`: Called with whether it is to be drawn in: a bar at its foot when given.
- `width`: How wide it is.
- `dark`: Whether it is dark, in a light app too.
- `header`: What stands over the menu and does not scroll: the app's sign.
- `footer`: What stands under the menu and does not scroll.

API: [AntSider](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSider-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to a destination and activate it. The current page stays in the same shell while the content changes.
- **Screen readers.** Read the destinations and their selected state, then locate the content of the current page.
- **Direction and type.** Compare where navigation sits at phone and desktop widths. Try larger text and RTL while Search is selected.
