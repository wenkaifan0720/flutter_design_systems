# Tabs in Material Expressive

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/material_expressive.md) for another view of the same content.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/material_expressive.md) for the main places of an app.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/material_expressive.md) for sections people read one below the other.

Package: [`material_expressive_ui`](https://pub.dev/packages/material_expressive_ui), added with `flutter pub add material_expressive_ui`. Setup, styles and palettes: [Material Expressive](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material_expressive.md).

## Switch sections

In Material Expressive, use Tab or Shift+Tab to move between tabs. Press Enter or Space to select the focused tab.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
      ExpressiveTabBar(
        tabs: const [
          ExpressiveTab(label: Text('Overview')),
          ExpressiveTab(label: Text('Activity')),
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
  const ExpressiveApp(
    home: Center(child: DraftSections()),
  ),
);
```

## Parameters

- `tabs`: ExpressiveTab entries with a label, icon or both.
- `selectedIndex`: Index of the current section.
- `onChanged`: Receives the chosen index.
- `scrollable`: Lets tabs scroll horizontally.
- `variant`: Selects the primary or secondary tab bar treatment.
- `edgePadding`: Insets both ends of a scrollable tab row.
- `style`: Overrides the component’s themed appearance.

API: [ExpressiveTabBar](https://pub.dev/documentation/material_expressive_ui/latest/material_expressive_ui/ExpressiveTabBar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the bar. In looks that use `RawTabBar`, one tab stop serves the bar and the horizontal arrows move selection in reading order.
- **Screen readers.** Each tab exposes its label and selected state. Read past the bar to reach the current section’s content.
- **Direction and type.** RTL reverses the horizontal direction. Labels inherit the text scale, so both directions can be tried with larger type.
