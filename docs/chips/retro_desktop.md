# Chips in Retro Desktop

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/retro_desktop.md) for a label that only informs.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/retro_desktop.md) when exactly one is always on.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/retro_desktop.md) for labels chosen from a long list.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Filter saved items

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class FilterSaved extends StatefulWidget {
  const FilterSaved({super.key});
  @override
  State<FilterSaved> createState() => _FilterSavedState();
}

class _FilterSavedState extends State<FilterSaved> {
  bool savedOnly = false;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RetroDesktopChip(
          Text('Saved'),
          selected: savedOnly,
          onPressed: () => setState(() => savedOnly = !savedOnly),
        ),
        const SizedBox(height: 12),
        Text(savedOnly ? 'Field notes' : 'Field notes · Reading list'),
      ],
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: FilterSaved()),
  ),
);
```

## Parameters

- `label`: Condition applied by the chip.
- `selected`: Whether the saved-items filter is active.
- `onPressed`: Updates the filter when the reader activates the chip.

API: [RetroDesktopChip](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopChip-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Saved and activate it again to clear the filter.
- **Screen readers.** Read the chip’s name and selection state, then continue to the list to see which items remain.
- **Direction and type.** The chip precedes the items in both directions. Increase the text size to check the label alongside the results.
