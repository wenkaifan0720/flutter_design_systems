# Chips: `ComicChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`ComicTag`](tag.md) for a label that only informs.
- [`ComicSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`ComicMultiSelect`](multi-select.md) for labels chosen from a long list.

## How it is made

`ComicChip(label, …)`

- `Widget label`: The label, also the name for a screen reader.
- `VoidCallback? onPressed`: Called when pressed; null disables it.
- `bool selected = false`: Whether it is selected.
- `VoidCallback? onDeleted`: Called by a button at the end that removes the chip; null shows no button.
- `String? deleteButtonTooltipMessage`: The name of the button that removes the chip, for a screen reader; in the app's language when null.
- `Widget? icon`: An icon before the label.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

`ComicChip.filter(…)`: A chip that is switched on and off, such as a filter. Also takes `required ValueChanged<bool>? onSelected`. Needs `selected`. Without `onPressed`, `onDeleted`, `deleteButtonTooltipMessage`.

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:comic_ui/comic_ui.dart';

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
      ComicChip.filter(
        Text('Saved'),
        selected: savedOnly,
        onSelected: (next) => setState(() => savedOnly = next),
      ),
      const SizedBox(height: 12),
      Text(savedOnly ? 'Field notes' : 'Field notes · Reading list'),
    ],
  );
}
```
