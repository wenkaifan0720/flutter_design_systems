# Chips in Windows 95

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/windows_95.md) for a label that only informs.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/windows_95.md) when exactly one is always on.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/windows_95.md) for labels chosen from a long list.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Filter saved items

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
      Win95Chip(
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
  const Win95App(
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

API: [Win95Chip](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Chip-class.html)

## Shared behaviour

- **Keyboard and focus.** Each chip is a Tab stop. Enter or Space chooses it, and a second press lets it go.
- **Screen readers.** A chip is read with its label and whether it is chosen. If it filters a list, say in words what is left of the list.
- **Direction and type.** The chips run from the reading start and wrap onto more lines.
