# Tabs in Hologram

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/hologram.md) for another view of the same content.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/hologram.md) for the main places of an app.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/hologram.md) for sections people read one below the other.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Switch sections

The tabs are one tab stop: the arrow keys move the choice, Home and End go to the first and last.

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
      HologramTabs(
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
  const HologramApp(
    home: Center(child: DraftSections()),
  ),
);
```

## Parameters

- `tabs`: Each tab's words: a `Text`, whose words a screen reader says.
- `selectedIndex`: The chosen tab.
- `onChanged`: Called with the tab chosen; null turns them off.
- `isScrollable`: Whether the tabs take their own widths and scroll, rather than share the width.
- `semanticLabel`: What a screen reader calls the tabs.

API: [HologramTabs](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramTabs-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches the bar. In looks that use `RawTabBar`, one tab stop serves the bar and the horizontal arrows move selection in reading order.
- **Screen readers.** Each tab exposes its label and selected state. Read past the bar to reach the current section’s content.
- **Direction and type.** RTL reverses the horizontal direction. Labels inherit the text scale, so both directions can be tried with larger type.
