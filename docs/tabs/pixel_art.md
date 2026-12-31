# Tabs in Pixel

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/pixel_art.md) for another view of the same content.
- [Bottom navigation bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/navigation-bar/pixel_art.md) for the main places of an app.
- [Accordion](https://wenkaifan0720.github.io/flutter_design_systems/docs/accordion/pixel_art.md) for sections people read one below the other.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Switch sections

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
      PixelTabBar(
        tabs: const [
          PixelTab(label: Text('Overview')),
          PixelTab(label: Text('Activity')),
        ],
        selectedIndex: selected,
        onChanged: (index) => setState(() => selected = index),
      ),
      const PixelGapY(8),
      Text(selected == 0 ? 'Private draft' : 'Created today'),
    ],
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: DraftSections()),
  ),
);
```

## Parameters

- `tabs`: The tabs, in order.
- `selectedIndex`: The index of the selected tab.
- `onChanged`: Called with the index of the pressed tab; null disables all of them.
- `expand`: Whether the tabs share the full width.
- `semanticLabel`: The name for a screen reader.

API: [PixelTabBar](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelTabBar-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the bar is one Tab stop, on the open tab. The arrow keys go along it and round the ends, and Home and End to the first and the last tab.
- **Screen readers.** Each tab is read as a tab, with its label and whether it is open.
- **Direction and type.** The first tab is at the reading start, and Left and Right follow the reading direction.
