# Chips: `WeChip`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`WeTag`](tag.md) for a label that only informs.
- [`WeSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`WeTagInput`](multi-select.md) for labels chosen from a long list.

## How it is made

`WeChip(…)`

- `required Widget label`: The label.
- `String? count`: A number after the label, such as how many results a filter has.
- `bool selected = false`: Whether it is selected.
- `ValueChanged<bool>? onSelected`: Called with the new value when pressed.
- `VoidCallback? onPressed`: Called when pressed, for a chip that isn't on or off.
- `VoidCallback? onDeleted`: Called when its delete button is pressed; null shows no button.
- `String? deleteLabel`: The name of the delete button for a screen reader; "Delete" and the label in the app's language when null.
- `Widget? icon`: An icon before the label; null for none.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node; null creates one.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

Has to be true: `onSelected == null || onPressed == null`.

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      WeChip(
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
