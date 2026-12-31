# Chips: `ExpressiveChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`ExpressiveTag`](tag.md) for a label that only informs.
- [`ExpressiveSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`ExpressiveMultiSelect`](multi-select.md) for labels chosen from a long list.

## How it is made

`ExpressiveChip(label, …)`

- `Widget label`: The label.
- `VoidCallback? onPressed`: Called when pressed; null disables it.
- `bool? selected`: Whether it is on.
- `VoidCallback? onDeleted`: Called when its button to remove it is pressed; null shows none.
- `String? deleteLabel`: The name of that button for a screen reader; when null, "Remove" with the `label`.
- `Widget? icon`: An icon before the label.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

`ExpressiveChip.assist(…)`: A chip that does something, such as adding an event to the calendar. Also takes `Widget? trailingIcon`, `bool elevated = false`. Without `selected`, `onDeleted`, `deleteLabel`.

`ExpressiveChip.filter(…)`: A chip that is on or off. Also takes `Widget? trailingIcon`, `bool elevated = false`, `bool morph = false`. Needs `selected`. Without `onDeleted`, `deleteLabel`.

`ExpressiveChip.input(…)`: A chip for something the user has entered, such as a person. Also takes `Widget? avatar`, `bool morph = false`.

`ExpressiveChip.suggestion(…)`: A chip that offers something, such as a short answer. Also takes `bool elevated = false`. Without `selected`, `onDeleted`, `deleteLabel`.

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
      ExpressiveChip.filter(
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
