# Chips: `AuroraChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`AuroraTag`](tag.md) for a label that only informs.
- [`AuroraSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`AuroraTagInput`](multi-select.md) for labels chosen from a long list.

## How it is made

`AuroraChip(…)`

- `required Widget label`: The label.
- `bool selected = false`: Whether it is on.
- `ValueChanged<bool>? onSelected`: Called with the new value.
- `VoidCallback? onPressed`: Called when pressed, for a chip that is a button.
- `VoidCallback? onDeleted`: Called by its remove button; null shows none.
- `String? deleteLabel`: The name of the remove button for a screen reader; null is "Delete" in the app's language with the label.
- `Widget? icon`: The icon before the label.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node; null creates one.
- `WidgetStatesController? statesController`: Its states, to read or to set.

Has to be true: `onSelected == null || onPressed == null`.

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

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
```
