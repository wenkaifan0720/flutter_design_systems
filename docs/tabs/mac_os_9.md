# Tabs in Mac OS 9

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/mac_os_9.md) for another view of the same content.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/mac_os_9.md) for the main places of an app.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/mac_os_9.md) for sections people read one below the other.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Switch sections

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
    child: MacOs9Tabs(
      tabs: const [
        MacOs9Tab(label: 'Overview'),
        MacOs9Tab(label: 'Activity'),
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
  const MacOs9App(
    home: Center(child: DraftSections()),
  ),
);
```

## Parameters

- `tabs`: The tabs, in order.
- `selectedIndex`: The index of the chosen tab.
- `onChanged`: Called with the index of the pressed tab; null disables all of them.
- `semanticLabel`: The name for a screen reader.
- `child`: The page of the chosen tab, as wide as there is room.

API: [MacOs9Tabs](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Tabs-class.html)

## Parameters of MacOs9Tab

- `label`: The label.
- `enabled`: Whether it can be chosen.

API: [MacOs9Tab](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Tab-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the bar is one Tab stop, on the open tab. The arrow keys go along it and round the ends, and Home and End to the first and the last tab.
- **Screen readers.** Each tab is read as a tab, with its label and whether it is open.
- **Direction and type.** The first tab is at the reading start, and Left and Right follow the reading direction.
