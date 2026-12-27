# Tabs in HyperOS

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/hyper.md) for another view of the same content.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/hyper.md) for the main places of an app.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/hyper.md) for sections people read one below the other.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Switch sections

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
      HyperTabBar(
        tabs: const [
          HyperTab(label: 'Overview'),
          HyperTab(label: 'Activity'),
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
  const HyperApp(
    home: Center(child: DraftSections()),
  ),
);
```

## Parameters

- `tabs`: The tabs. Each `HyperTab` has a label.
- `selectedIndex`: The index of the chosen tab.
- `onChanged`: Called with the index of the chosen tab.
- `semanticLabel`: The name of the tabs, for a screen reader.
- `style`: The levers for the tabs: `corners` is how round they are. `backgroundColor` for the selected state is the colour of the current one.

API: [HyperTabBar](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperTabBar-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the bar. In looks that use `RawTabBar`, one tab stop serves the bar and the horizontal arrows move selection in reading order.
- **Screen readers.** Each tab exposes its label and selected state. Read past the bar to reach the current section’s content.
- **Direction and type.** RTL reverses the horizontal direction. Labels inherit the text scale, so both directions can be tried with larger type.
