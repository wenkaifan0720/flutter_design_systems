# Tabs in Windows 95

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/windows_95.md) for another view of the same content.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/windows_95.md) for the main places of an app.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/windows_95.md) for sections people read one below the other.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Switch sections

Tabs that don't fit in one row stand in several. Ctrl and Tab go to the next page.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

class DraftSections extends StatefulWidget {
  const DraftSections({super.key});
  @override
  State<DraftSections> createState() => _DraftSectionsState();
}

class _DraftSectionsState extends State<DraftSections> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: Win95Tabs(
      tabs: const [
        Win95Tab(label: 'Overview'),
        Win95Tab(label: 'Activity'),
      ],
      selectedIndex: selected,
      onChanged: (index) => setState(() => selected = index),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Text(selected == 0 ? 'Private draft' : 'Created today'),
      ),
    ),
  );
}

void main() => runApp(
  const Win95App(
    home: Center(child: DraftSections()),
  ),
);
```

## Parameters

- `tabs`: The tabs, in order.
- `selectedIndex`: The index of the chosen tab.
- `onChanged`: Called with the index of the pressed tab; null disables all of them.
- `semanticLabel`: The name for a screen reader.
- `child`: The page of the chosen tab, on a raised surface that is as wide as there is room; null shows the tabs alone.

API: [Win95Tabs](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Tabs-class.html)

## Parameters of Win95Tab

- `label`: The label.
- `semanticLabel`: The name for a screen reader, in place of the label.
- `enabled`: Whether it can be chosen.

API: [Win95Tab](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Tab-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the bar is one Tab stop, on the open tab. The arrow keys go along it and round the ends, and Home and End to the first and the last tab.
- **Screen readers.** Each tab is read as a tab, with its label and whether it is open.
- **Direction and type.** The first tab is at the reading start, and Left and Right follow the reading direction.
