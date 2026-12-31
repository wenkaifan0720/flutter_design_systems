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

- `label`: The text.
- `icon`: An icon before the text.
- `selected`: Whether the filter is on.
- `onSelected`: Called with the new value; null for a tag.
- `tone`: The status whose colour the tag has.
- `style`: Its style, over `HologramThemeData.chipStyle`.

API: [HologramChip](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramChip-class.html)

## Shared behaviour

- **Keyboard and focus.** Each chip is a Tab stop. Enter or Space chooses it, and a second press lets it go.
- **Screen readers.** A chip is read with its label and whether it is chosen. If it filters a list, say in words what is left of the list.
- **Direction and type.** The chips run from the reading start and wrap onto more lines.
