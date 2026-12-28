# Chips in WeUI

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/weui.md) for a label that only informs.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/weui.md) when exactly one is always on.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/weui.md) for labels chosen from a long list.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Filter saved items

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

void main() => runApp(
  const WeApp(
    home: Center(child: FilterSaved()),
  ),
);
```

## Parameters

- `label`: Its words.
- `selected`: Whether it is on.
- `onSelected`: Called with the value a press asks for. Without it and `onPressed` the chip only says something.
- `icon`: An icon before the words.
- `enabled`: Whether it can be used.
- `count`: How many it finds, small after its words.
- `onPressed`: Called on a press, for a chip that acts.
- `onDeleted`: Called by the cross at its end; without it there is no cross.
- `deleteLabel`: What a screen reader says for the cross; the localized "Delete" and the chip's words when null.

API: [WeChip](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeChip-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Saved and activate it again to clear the filter.
- **Screen readers.** Read the chip’s name and selection state, then continue to the list to see which items remain.
- **Direction and type.** The chip precedes the items in both directions. Increase the text size to check the label alongside the results.
