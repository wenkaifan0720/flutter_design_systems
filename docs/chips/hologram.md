# Chips in Hologram

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/hologram.md) for a label that only informs.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/hologram.md) when exactly one is always on.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/hologram.md) for labels chosen from a long list.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Filter saved items

```dart
import 'package:hologram_ui/hologram_ui.dart';

class FilterSaved extends StatefulWidget {
  const FilterSaved({super.key});

  @override
  State<FilterSaved> createState() => _FilterSavedState();
}

class _FilterSavedState extends State<FilterSaved> {
  bool savedOnly = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      HologramChip(
        label: const Text('Saved'),
        selected: savedOnly,
        onSelected: (next) => setState(() => savedOnly = next),
      ),
      const SizedBox(height: 12),
      Text(savedOnly ? 'Field notes' : 'Field notes · Reading list'),
    ],
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: FilterSaved()),
  ),
);
```

## Parameters

- `label`: The words.
- `icon`: A glyph before the words.
- `selected`: Whether a filter chip is on.
- `onSelected`: Called with the next value; null for a tag.
- `tone`: A status a tag speaks in.
- `style`: Overrides, over `HologramThemeData.chipStyle`.

API: [HologramChip](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramChip-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Saved and activate it again to clear the filter.
- **Screen readers.** Read the chip’s name and selection state, then continue to the list to see which items remain.
- **Direction and type.** The chip precedes the items in both directions. Increase the text size to check the label alongside the results.
