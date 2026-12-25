# Chips: `FrostedChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`FrostedTag`](tag.md) for a label that only informs.
- [`FrostedSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`FrostedMultiSelect`](multi-select.md) for labels chosen from a long list.

## How it is made

`FrostedChip(label, …)`

- `Widget label`: Condition applied by the chip.
- `VoidCallback? onPressed`: Updates the filter when the reader activates the chip.
- `bool? selected`: Whether the saved-items filter is active.
- `VoidCallback? onDeleted`: Removes it; null draws no close.
- `String? deleteLabel`: The close's spoken name.
- `Widget? icon`: A glyph before the text.
- `bool isEnabled = true`: Whether it takes presses.
- `FocusNode? focusNode`
- `bool autofocus = false`

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
      FrostedChip(
        Text('Saved'),
        selected: savedOnly,
        onPressed: () => setState(() => savedOnly = !savedOnly),
      ),
      const SizedBox(height: 12),
      Text(savedOnly ? 'Field notes' : 'Field notes · Reading list'),
    ],
  );
}
```
