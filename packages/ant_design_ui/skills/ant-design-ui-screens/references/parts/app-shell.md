# App shell: `AntLayout`

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [`AntTabBar`](navigation-bar.md) for the bar alone.
- [`AntSider`](navigation-rail.md) for the rail alone.
- [`AntTabs`](tabs.md) for the sections of one page.

## How it is made

`AntLayout(…)`

- `Widget? header`: What is above the page on a desktop, at least 64 high.
- `Widget? sider`: The side menu on a desktop, usually an `AntSider`.
- `Widget? footer`: What is below the page on a desktop.
- `Widget? navBar`: The bar above the page on a phone, usually an `AntNavBar`.
- `Widget? tabBar`: The bar below the page on a phone, usually an `AntTabBar`.
- `required Widget child`: The current page; null with `branches`.

`AntLayout.branches(…)`: A frame in which each destination keeps its own open pages. Also takes `required List<AntTabBarItem> items`, `required int selectedIndex`, `required ValueChanged<int>? onChanged`, `required List<Widget Function(BuildContext)> branches`, `List<GlobalKey<NavigatorState>>? navigatorKeys`, `AntBackBehavior backBehavior = RawBranchBackBehavior.firstDestination`, `bool hideBarOnPush = true`, `bool showBack = true`. Without `navBar`, `tabBar`, `child`.

## Its pieces

`AntIcon(icon, …)`: Shows an `AntIconData` in the size and colour of the `IconTheme`.

- `AntIconData icon`: The icon.
- `double? size`: The size; that of the `IconTheme` when null.
- `Color? color`: The colour; that of the `IconTheme` when null.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the user's text size; when null, as in the `IconTheme`.

`AntMenuItem<T>(…)`: An item of an `AntMenu`: a page, a submenu or a group with a title.

- `required T? value`: The value it stands for.
- `required String label`: The label.
- `Widget? icon`: An icon before the label.
- `Widget? extra`: What is at the end of the row, usually a number.
- `bool danger = false`: Whether the item is destructive, such as deleting.
- `bool enabled = true`: Whether it can be selected.
- `List<AntMenuItem<T>>? children`: The items in the submenu or the group.

`AntMenuItem<T>.group(…)`: A title above `children`. Needs `children`. Without `value`, `icon`, `extra`, `danger`, `enabled`.

`AntTabBarItem(…)`: A tab of an `AntTabBar`.

- `required String label`: The label.
- `Widget? icon`: The icon above the label.
- `Widget? activeIcon`: The icon when it is selected; `icon` when null.
- `Widget? badge`: What is at the corner of the icon, usually an `AntBadge`.
- `String? semanticLabel`: The name for a screen reader, such as "Today, 3 questions"; the `badge` and the `label` when null.
- `bool enabled = true`: Whether it can be selected.

Used with it: [`AntMenu`](page.md), [`AntNavBar`](app-bar.md), [`AntSider`](navigation-rail.md), [`AntTabBar`](navigation-bar.md).

## Navigate a workspace

Choose Search, then switch between phone and desktop. See where the design system puts the navigation, and that the page stays open.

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
```
