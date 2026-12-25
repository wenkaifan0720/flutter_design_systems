# Tabs in Fluent 2

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/fluent2.md) for another view of the same content.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/fluent2.md) for the main places of an app.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/fluent2.md) for sections people read one below the other.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent 2](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Switch sections

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      Fluent2TabList(
        tabs: const [Text('Overview'), Text('Activity')],
        selectedIndex: selected,
        onChanged: (index) => setState(() => selected = index),
      ),
      const SizedBox(height: 16),
      Text(selected == 0 ? 'Private draft' : 'Created today'),
    ],
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: DraftSections()),
  ),
);
```

## Parameters

- `tabs`: Labels in reading order.
- `selectedIndex`: Index of the selected tab.
- `onChanged`: Receives the chosen index.
- `vertical`: Lays tabs out in a column.
- `appearance`: Selects the visual appearance of the tabs.
- `size`: Selects the component’s size.
- `semanticLabel`: Provides an accessible name for the tab list.
- `style`: Overrides the component’s themed appearance.

API: [Fluent2TabList](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2TabList-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the bar. In looks that use `RawTabBar`, one tab stop serves the bar and the horizontal arrows move selection in reading order.
- **Screen readers.** Each tab exposes its label and selected state. Read past the bar to reach the current section’s content.
- **Direction and type.** RTL reverses the horizontal direction. Labels inherit the text scale, so both directions can be tried with larger type.
