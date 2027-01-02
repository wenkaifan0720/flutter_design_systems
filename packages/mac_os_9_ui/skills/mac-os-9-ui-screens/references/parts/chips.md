# Chips: `MacOs9Chip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`MacOs9Tag`](tag.md) for a label that only informs.
- [`MacOs9SegmentedControl`](segmented-control.md) when exactly one is always on.
- [`MacOs9TagInput`](multi-select.md) for labels chosen from a long list.

## How it is made

`MacOs9Chip(…)`

- `required Widget label`: The label.
- `bool selected = false`: Whether it is on.
- `ValueChanged<bool>? onSelected`: Called with the new value.
- `VoidCallback? onPressed`: Called when it is pressed, for a chip that is a button.
- `VoidCallback? onDeleted`: Called by its cross; null shows none.
- `String? deleteLabel`: The name of the cross for a screen reader; null is "Delete" with the label, in the app's language.
- `Widget? icon`: An icon before the label, 16 pixels wide and high.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node; null creates one.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

Has to be true: `onSelected == null || onPressed == null`.

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
      MacOs9Chip(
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
