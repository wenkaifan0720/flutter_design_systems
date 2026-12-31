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

- `tabs`: The tabs, in order.
- `value`: The value of the selected tab.
- `onChanged`: Called with the value of the tab the user chose; null disables it.
- `expand`: Whether it fills the available width; null does so in a window under 600 wide.
- `semanticLabel`: What a screen reader calls the tabs.
- `style`: Its style, over `ApplianceThemeData.tabBarStyle` and `ApplianceThemeData.selectorStyle`.

API: [ApplianceTabBar](https://pub.dev/documentation/appliance_ui/latest/appliance_ui/ApplianceTabBar-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the bar is one Tab stop, on the open tab. The arrow keys go along it and round the ends, and Home and End to the first and the last tab.
- **Screen readers.** Each tab is read as a tab, with its label and whether it is open.
- **Direction and type.** The first tab is at the reading start, and Left and Right follow the reading direction.
