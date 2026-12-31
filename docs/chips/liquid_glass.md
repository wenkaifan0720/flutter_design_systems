# Chips in Liquid Glass

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/liquid_glass.md) for a label that only informs.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/liquid_glass.md) when exactly one is always on.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/liquid_glass.md) for labels chosen from a long list.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Filter saved items

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
      GlassChip(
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
  const GlassApp(
    home: Center(child: FilterSaved()),
  ),
);
```

## Parameters

- `label`: The label.
- `icon`: Comes before the `label`.
- `selected`: Whether it is chosen.
- `onSelected`: Called with the other of `selected` after a tap, Enter or Space.
- `tint`: The colour of the glass when it is chosen; the page's accent (`GlassScope.accentOf`) when null.
- `color`: The colour of the `label` and the `icon` when it is chosen; when null, white, or black where a `tint` that lets light through leaves the glass too light for it.
- `GlassChips`: Chips in rows that wrap, 8 points apart, each with room for a finger.

API: [GlassChip](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassChip-class.html)

## Shared behaviour

- **Keyboard and focus.** Each chip is a Tab stop. Enter or Space chooses it, and a second press lets it go.
- **Screen readers.** A chip is read with its label and whether it is chosen. If it filters a list, say in words what is left of the list.
- **Direction and type.** The chips run from the reading start and wrap onto more lines.
