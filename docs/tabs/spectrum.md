# Tabs in Adobe Spectrum

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/spectrum.md) for another view of the same content.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/spectrum.md) for the main places of an app.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/spectrum.md) for sections people read one below the other.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Switch sections

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
      SpectrumTabs(
        tabs: const [
          SpectrumTab(label: 'Overview'),
          SpectrumTab(label: 'Activity'),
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
  const SpectrumApp(
    home: Center(child: DraftSections()),
  ),
);
```

## Parameters

- `tabs`: The tabs. Each `SpectrumTab` has a label.
- `selectedIndex`: The index of the chosen tab.
- `onChanged`: Called with the index of the chosen tab.
- `semanticLabel`: The name of the tabs, for a screen reader.
- `density`: Whether the tabs stand closer together.
- `direction`: In a row, or in a column at the side.

API: [SpectrumTabs](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumTabs-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the bar. In looks that use `RawTabBar`, one tab stop serves the bar and the horizontal arrows move selection in reading order.
- **Screen readers.** Each tab exposes its label and selected state. Read past the bar to reach the current section’s content.
- **Direction and type.** RTL reverses the horizontal direction. Labels inherit the text scale, so both directions can be tried with larger type.
