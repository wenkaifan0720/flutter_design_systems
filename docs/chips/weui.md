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

- `label`: The label.
- `selected`: Whether it is selected.
- `onSelected`: Called with the new value when pressed.
- `icon`: An icon before the label; null for none.
- `enabled`: Whether it can be used.
- `count`: A number after the label, such as how many results a filter has.
- `onPressed`: Called when pressed, for a chip that isn't on or off.
- `onDeleted`: Called when its delete button is pressed; null shows no button.
- `deleteLabel`: The name of the delete button for a screen reader; "Delete" and the label in the app's language when null.

API: [WeChip](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeChip-class.html)

## Shared behaviour

- **Keyboard and focus.** Each chip is a Tab stop. Enter or Space chooses it, and a second press lets it go.
- **Screen readers.** A chip is read with its words and whether it is chosen. If it filters a list, say in words what is left of the list.
- **Direction and type.** The chips run from the reading start and wrap onto more lines.
