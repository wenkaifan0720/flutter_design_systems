# Chips: `SpectrumTag`

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [`SpectrumBadge`](tag.md) for a label that only informs.
- [`SpectrumSegmentedControl`](segmented-control.md) when exactly one is always on.
- [`SpectrumTagInput`](multi-select.md) for labels chosen from a long list.

## How it is made

`SpectrumTag(…)`

- `required Widget label`: The label.
- `Widget? icon`: An icon or a small avatar before the label.
- `bool selected = false`: Whether it is selected.
- `ValueChanged<bool>? onSelected`: Called with the new value when pressed; null means it can't be selected.
- `VoidCallback? onPressed`: Called when pressed, for a tag that does something else than being selected.
- `VoidCallback? onRemoved`: Called when its remove button is pressed; null shows no button.
- `String? removeLabel`: The name of the remove button for a screen reader; "Delete" and the label when null.
- `bool emphasized = false`: Whether it has the accent colour while it is selected, instead of black.
- `SpectrumSize? size`: The size; when null, that of its form, or medium without one.
- `bool enabled = true`: Whether it can be used.
- `FocusNode? focusNode`: The focus node of a tag that can be pressed; null creates one.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

Has to be true: `onSelected == null || onPressed == null`.

## Its pieces

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

## Filter saved items

Turn Saved on to see the saved item, then turn it off to restore both items.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
      SpectrumTag(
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
