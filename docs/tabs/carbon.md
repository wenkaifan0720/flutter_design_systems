# Tabs in IBM Carbon

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/carbon.md) for another view of the same content.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/carbon.md) for the main places of an app.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/carbon.md) for sections people read one below the other.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Switch sections

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      CarbonTabBar<int>(
        tabs: const [
          CarbonSegment(value: 0, label: 'Overview'),
          CarbonSegment(value: 1, label: 'Activity'),
        ],
        value: selected,
        onChanged: (index) => setState(() => selected = index),
      ),
      const SizedBox(height: 16),
      Text(selected == 0 ? 'Private draft' : 'Created today'),
    ],
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: DraftSections()),
  ),
);
```

## Parameters

- `tabs`: The tabs, in order.
- `value`: The chosen tab's value.
- `onChanged`: Called with a newly chosen tab's value; null turns the row off.
- `semanticLabel`: What a screen reader calls the row.
- `style`: Overrides, over `CarbonThemeData.tabStyle`, for each tab's state (selected for the chosen one): its text (`RawStyle.foregroundColor`, `RawStyle.textStyle`) and icon (`RawStyle.iconColor`, `RawStyle.iconSize`), the rule under the chosen one (`RawStyle.side`, else `RawStyle.sideColor`; the side's width its weight), its overlay (`RawStyle.overlayColor`), its padding (`RawStyle.padding`), its size (`RawStyle.minimumSize`, `RawStyle.maximumSize`, `RawStyle.fixedSize`) and the spring the rule comes on with (`RawStyle.motion`).

API: [CarbonTabBar](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonTabBar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the bar. In looks that use `RawTabBar`, one tab stop serves the bar and the horizontal arrows move selection in reading order.
- **Screen readers.** Each tab exposes its label and selected state. Read past the bar to reach the current section’s content.
- **Direction and type.** RTL reverses the horizontal direction. Labels inherit the text scale, so both directions can be tried with larger type.
