# Tabs in Keycap

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/keycap.md) for another view of the same content.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/keycap.md) for the main places of an app.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/keycap.md) for sections people read one below the other.

Package: [`keycap_ui`](https://pub.dev/packages/keycap_ui), added with `flutter pub add keycap_ui`. Setup, styles and palettes: [Keycap](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/keycap.md).

## Switch sections

```dart
import 'package:keycap_ui/keycap_ui.dart';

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
      KeycapTabBar<int>(
        tabs: const [
          KeycapSegment(value: 0, label: Text('Overview')),
          KeycapSegment(value: 1, label: Text('Activity')),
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
  const KeycapApp(
    home: Center(child: DraftSections()),
  ),
);
```

## Parameters

- `tabs`: The tabs, in order; at least two.
- `style`: The style; it overrides `KeycapThemeData.keyRowStyle`.
- `value`: The value of the selected tab.
- `onChanged`: Called with the value of the pressed tab; null disables the tabs.
- `tray`: Whether all tabs are on one recessed surface, where only the selected one looks like a button; null uses `KeycapThemeData.tabTray`.

API: [KeycapTabBar](https://pub.dev/documentation/keycap_ui/latest/keycap_ui/KeycapTabBar-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the bar is one Tab stop, on the open tab. The arrow keys go along it and round the ends, and Home and End to the first and the last tab.
- **Screen readers.** Each tab is read as a tab, with its label and whether it is open.
- **Direction and type.** The first tab is at the reading start, and Left and Right follow the reading direction.
