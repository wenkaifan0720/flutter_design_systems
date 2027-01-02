# Chips in Mac OS 9

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/mac_os_9.md) for a label that only informs.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/mac_os_9.md) when exactly one is always on.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/mac_os_9.md) for labels chosen from a long list.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Filter saved items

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

void main() => runApp(
  const MacOs9App(
    home: Center(child: FilterSaved()),
  ),
);
```

## Parameters

- `label`: The label.
- `selected`: Whether it is on.
- `onSelected`: Called with the new value.
- `onPressed`: Called when it is pressed, for a chip that is a button.
- `onDeleted`: Called by its cross; null shows none.
- `deleteLabel`: The name of the cross for a screen reader; null is "Delete" with the label, in the app's language.
- `icon`: An icon before the label, 16 pixels wide and high.
- `enabled`: Whether it can be used.

API: [MacOs9Chip](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Chip-class.html)

## Shared behaviour

- **Keyboard and focus.** Each chip is a Tab stop. Enter or Space chooses it, and a second press lets it go.
- **Screen readers.** A chip is read with its label and whether it is chosen. If it filters a list, say in words what is left of the list.
- **Direction and type.** The chips run from the reading start and wrap onto more lines.
