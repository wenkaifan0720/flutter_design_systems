# App shell in Cupertino (Flutter)

An app shell holds the main places of an app and shows the navigation that fits the window: a bar on a phone, a rail or a sidebar on a wider one.

**Use it** around the whole app, so that each place keeps its page while people move between them.

**Use instead:**

- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/cupertino.md) for the bar alone.
- [Navigation rail](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-rail/cupertino.md) for the rail alone.
- [Tabs](https://wenkaifan0720.github.io/flutter_design_systems/docs/tabs/cupertino.md) for the sections of one page.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Navigate a workspace

```dart
import 'package:cupertino_ui/cupertino_ui.dart';

class NavigateWorkspace extends StatelessWidget {
  const NavigateWorkspace({super.key});

  @override
  Widget build(BuildContext context) => CupertinoTabScaffold(
    tabBar: CupertinoTabBar(items: _items),
    tabBuilder: (context, index) => CupertinoPageScaffold(
      child: Center(child: Text(index == 0 ? 'Home page' : 'Search page')),
    ),
  );
}

const _items = [
  BottomNavigationBarItem(icon: Icon(CupertinoIcons.house), label: 'Home'),
  BottomNavigationBarItem(icon: Icon(CupertinoIcons.search), label: 'Search'),
];

void main() => runApp(
  const CupertinoApp(
    home: CupertinoPageScaffold(child: Center(child: NavigateWorkspace())),
  ),
);
```

## Parameters

- `tabBar`: The bar along the bottom, a CupertinoTabBar.
- `tabBuilder`: Builds the page for each tab.
- `controller`: Holds the current tab and switches it from code.
- `backgroundColor`: The screen's fill behind the pages.
- `resizeToAvoidBottomInset`: Whether the pages shrink above the keyboard.

API: [CupertinoTabScaffold](https://pub.dev/documentation/cupertino_ui/latest/cupertino_ui/CupertinoTabScaffold-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to a destination and activate it. The current page stays in the same shell while the content changes.
- **Screen readers.** Read the destinations and their selected state, then locate the content of the current page.
- **Direction and type.** Compare where navigation sits at phone and desktop widths. Try larger text and RTL while Search is selected.
