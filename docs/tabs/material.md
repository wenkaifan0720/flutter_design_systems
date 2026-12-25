# Tabs in Material (Flutter)

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/material.md) for another view of the same content.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/material.md) for the main places of an app.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/material.md) for sections people read one below the other.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Switch sections

```dart
import 'package:material_ui/material_ui.dart';

class DraftSections extends StatelessWidget {
  const DraftSections({super.key});

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 2,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 440),
      child: const Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          TabBar(
            tabs: [
              Tab(text: 'Overview'),
              Tab(text: 'Activity'),
            ],
          ),
          SizedBox(
            height: 64,
            child: TabBarView(
              children: [
                Center(child: Text('Private draft')),
                Center(child: Text('Created today')),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: DraftSections())),
  ),
);
```

## Parameters

- `tabs`: The tabs, usually Tab widgets with text or icons.
- `controller`: The TabController shared with the TabBarView; DefaultTabController provides one.
- `isScrollable`: Whether the tabs keep their own widths and scroll.
- `onTap`: Called with the index of a tapped tab.
- `indicatorSize`: Sizes the indicator to the tab or to its label.

API: [TabBar](https://pub.dev/documentation/material_ui/latest/material_ui/TabBar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the bar. In looks that use `RawTabBar`, one tab stop serves the bar and the horizontal arrows move selection in reading order.
- **Screen readers.** Each tab exposes its label and selected state. Read past the bar to reach the current section’s content.
- **Direction and type.** RTL reverses the horizontal direction. Labels inherit the text scale, so both directions can be tried with larger type.
