# Chips in Civic

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/civic.md) for a label that only informs.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/civic.md) when exactly one is always on.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/civic.md) for labels chosen from a long list.

Package: [`civic_ui`](https://pub.dev/packages/civic_ui), added with `flutter pub add civic_ui`. Setup, styles and palettes: [Civic](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/civic.md).

## Filter saved items

```dart
import 'package:civic_ui/civic_ui.dart';

class FilterSaved extends StatefulWidget {
  const FilterSaved({super.key});
  @override
  State<FilterSaved> createState() => _FilterSavedState();
}

class _FilterSavedState extends State<FilterSaved> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    spacing: 16,
    children: [
      CivicChip(
        label: Text('Saved'),
        selected: saved,
        onSelected: (on) => setState(() => saved = on),
      ),
      Text(saved ? 'Field notes' : 'Field notes · Reading list'),
    ],
  );
}

void main() => runApp(
  const CivicApp(
    home: Center(child: FilterSaved()),
  ),
);
```

## Parameters

- `label`: Says what the chip filters by.
- `selected`: Whether the filter is on.
- `onSelected`: Receives the filter turned on or off.
- `icon`: An icon before the label.

API: [CivicChip](https://pub.dev/documentation/civic_ui/latest/civic_ui/CivicChip-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Saved and activate it again to clear the filter.
- **Screen readers.** Read the chip’s name and selection state, then continue to the list to see which items remain.
- **Direction and type.** The chip precedes the items in both directions. Increase the text size to check the label alongside the results.
