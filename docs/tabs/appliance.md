# Tabs in Appliance

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/appliance.md) for another view of the same content.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/appliance.md) for the main places of an app.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/appliance.md) for sections people read one below the other.

Package: [`appliance_ui`](https://pub.dev/packages/appliance_ui), added with `flutter pub add appliance_ui`. Setup, styles and palettes: [Appliance](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/appliance.md).

## Switch sections

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
      ApplianceTabBar<int>(
        tabs: const [
          ApplianceSegment(value: 0, label: Text('Overview')),
          ApplianceSegment(value: 1, label: Text('Activity')),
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
  const ApplianceApp(
    home: Center(child: DraftSections()),
  ),
);
```

## Parameters

- `tabs`: ApplianceSegment entries with a value and label.
- `value`: Value of the selected segment.
- `onChanged`: Receives the chosen value.
- `expand`: Controls how the tabs fill their row.
- `semanticLabel`: Supplies an accessible name.
- `style`: Overrides the component’s themed appearance.

API: [ApplianceTabBar](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceTabBar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the bar. In looks that use `RawTabBar`, one tab stop serves the bar and the horizontal arrows move selection in reading order.
- **Screen readers.** Each tab exposes its label and selected state. Read past the bar to reach the current section’s content.
- **Direction and type.** RTL reverses the horizontal direction. Labels inherit the text scale, so both directions can be tried with larger type.
