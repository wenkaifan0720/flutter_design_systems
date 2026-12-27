# Chips in Northern Lights

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/northern_lights.md) for a label that only informs.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/northern_lights.md) when exactly one is always on.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/northern_lights.md) for labels chosen from a long list.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Filter saved items

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
      AuroraChip(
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
  const AuroraApp(
    home: Center(child: FilterSaved()),
  ),
);
```

## Parameters

- `label`: The text on the chip.
- `selected`: Whether the chip is on. A chip that is on lights up.
- `onSelected`: Called with the new value when the chip is pressed.
- `onPressed`: Called when the chip is pressed, for a chip that does something instead of being on or off.
- `onDeleted`: Shows a cross at the end of the chip. Called when the cross is pressed.
- `deleteLabel`: The name of the cross, for a screen reader. By default "Delete" and the text on the chip.
- `icon`: An icon before the text.

API: [AuroraChip](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraChip-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Saved and activate it again to clear the filter.
- **Screen readers.** Read the chip’s name and selection state, then continue to the list to see which items remain.
- **Direction and type.** The chip precedes the items in both directions. Increase the text size to check the label alongside the results.
