# Chips in Ant Design

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/ant.md) for a label that only informs.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/ant.md) when exactly one is always on.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/ant.md) for labels chosen from a long list.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Filter saved items

Put several in a `Wrap`. On a phone a chosen one has a tick in its corner.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      AntCheckableTag(
        checked: savedOnly,
        onChanged: (next) => setState(() => savedOnly = next),
        child: const Text('Saved'),
      ),
      const SizedBox(height: 12),
      Text(savedOnly ? 'Field notes' : 'Field notes · Reading list'),
    ],
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: FilterSaved()),
  ),
);
```

## Parameters

- `checked`: Whether it is on.
- `onChanged`: Called with whether it is on; null turns it off for good.
- `child`: The word.
- `icon`: An icon before the word.
- `semanticLabel`: What a screen reader says in place of the word.

API: [AntCheckableTag](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntCheckableTag-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Saved and activate it again to clear the filter.
- **Screen readers.** Read the chip’s name and selection state, then continue to the list to see which items remain.
- **Direction and type.** The chip precedes the items in both directions. Increase the text size to check the label alongside the results.
