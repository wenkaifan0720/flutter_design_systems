# Chips in Nothing OS

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/nothing.md) for a label that only informs.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/nothing.md) when exactly one is always on.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/nothing.md) for labels chosen from a long list.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Filter saved items

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
      NothingChip(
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
  const NothingApp(
    home: Center(child: FilterSaved()),
  ),
);
```

## Parameters

- `label`: The text on the chip.
- `selected`: Whether the chip is on. A chip that is on is filled.
- `onSelected`: Called with the new value when the chip is pressed.
- `onPressed`: Called when the chip is pressed, for a chip that does something instead of being on or off.
- `onDeleted`: Shows a cross at the end of the chip. Called when the cross is pressed.
- `deleteLabel`: The name of the cross, for a screen reader. By default "Delete" and the text on the chip.
- `icon`: An icon before the text.
- `count`: A small number after the text: how many things a filter finds.
- `enabled`: Whether the chip can be used.

API: [NothingChip](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingChip-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Saved and activate it again to clear the filter.
- **Screen readers.** Read the chip’s name and selection state, then continue to the list to see which items remain.
- **Direction and type.** The chip precedes the items in both directions. Increase the text size to check the label alongside the results.
