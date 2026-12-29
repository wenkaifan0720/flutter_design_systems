# Tabs in Polariscope

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/polariscope.md) for another view of the same content.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/polariscope.md) for the main places of an app.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/polariscope.md) for sections people read one below the other.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Switch sections

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

class DraftSections extends StatefulWidget {
  const DraftSections({super.key});
  @override
  State<DraftSections> createState() => _DraftSectionsState();
}

class _DraftSectionsState extends State<DraftSections> {
  int selected = 0;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      PolariscopeTabBar(
        tabs: const [
          PolariscopeTab(label: 'Overview'),
          PolariscopeTab(label: 'Activity'),
        ],
        selectedIndex: selected,
        onChanged: (index) => setState(() => selected = index),
      ),
      const SizedBox(height: 16),
      Text(selected == 0 ? 'Private draft' : 'Created today'),
    ],
  );
}

void main() => runApp(
  const PolariscopeApp(
    home: Center(child: DraftSections()),
  ),
);
```

## Parameters

- `tabs`: The sections, each a `PolariscopeTab` with a label.
- `selectedIndex`: The section shown.
- `onChanged`: Receives the chosen section's index.
- `semanticLabel`: Names the tab list for a screen reader.

API: [PolariscopeTabBar](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeTabBar-class.html)

## Shared behaviour

- **Keyboard and focus.** The bar is one Tab stop, on the open tab. The arrow keys go along it and round the ends, and Home and End to the first and the last tab.
- **Screen readers.** Each tab is read as a tab, with its words and whether it is open.
- **Direction and type.** The first tab stands at the reading start, and Left and Right follow the reading direction.
