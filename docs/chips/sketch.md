# Chips in Sketch

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/sketch.md) for a label that only informs.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/sketch.md) when exactly one is always on.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/sketch.md) for labels chosen from a long list.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Filter saved items

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
      SketchChip(
        label: Text('Saved'),
        selected: savedOnly,
        onSelected: (next) => setState(() => savedOnly = next),
      ),
      const SizedBox(height: 12),
      Text(savedOnly ? 'Field notes' : 'Field notes · Reading list'),
    ],
  );
}

void main() => runApp(
  const SketchApp(
    home: Center(child: FilterSaved()),
  ),
);
```

## Parameters

- `label`: The label, usually a `Text`, on one line.
- `selected`: Whether it is selected.
- `onSelected`: Called with the new value; null disables it.
- `icon`: An icon before the label.
- `avatar`: A small widget before the label, about 14 wide, such as a `SketchPaletteSwatch`.
- `style`: The style; it overrides `SketchThemeData.chipStyle`.

API: [SketchChip](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchChip-class.html)

## Shared behaviour

- **Keyboard and focus.** Each chip is a Tab stop. Enter or Space chooses it, and a second press lets it go.
- **Screen readers.** A chip is read with its words and whether it is chosen. If it filters a list, say in words what is left of the list.
- **Direction and type.** The chips run from the reading start and wrap onto more lines.
