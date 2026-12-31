# Tabs: `PixelTabBar`

Tabs switch between the sections of one page.

**Use them** for sections people look at one at a time, each with content of its own.

**Use instead:**

- [`PixelSegmentedButton`](segmented-control.md) for another view of the same content.
- [`PixelNavigationBar`](navigation-bar.md) for the main places of an app.
- [`PixelAccordion`](accordion.md) for sections people read one below the other.

## How it is made

`PixelTabBar(…)`

- `required List<PixelTab> tabs`: The tabs, in order.
- `required int selectedIndex`: The index of the selected tab.
- `required ValueChanged<int>? onChanged`: Called with the index of the pressed tab; null disables all of them.
- `bool expand = false`: Whether the tabs share the full width.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`PixelTab(…)`: A tab of a `PixelTabBar`.

- `required Widget label`: The label.
- `Widget? badge`: Something after the label, such as a `PixelBadge` with a number.
- `bool enabled = true`: Whether it can be selected.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

Used with it: [`PixelGapY`](page.md).

## Switch sections

Select Overview or Activity to change the content below the tab bar.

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
```
