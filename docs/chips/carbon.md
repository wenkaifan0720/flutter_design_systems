# Chips in IBM Carbon

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/carbon.md) for a label that only informs.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/carbon.md) when exactly one is always on.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/carbon.md) for labels chosen from a long list.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Filter saved items

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      CarbonChip(
        label: Text('Saved'),
        selected: savedOnly,
        onSelected: (next) => setState(() => savedOnly = next),
      ),
      const SizedBox(height: 12),
      Text(savedOnly ? 'Field notes' : 'Field notes · Reading list'),
    ],
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: FilterSaved()),
  ),
);
```

## Parameters

- `label`: Its text, on one line (a `Text` takes the label style and fades at the line's end).
- `selected`: Whether it is chosen.
- `onSelected`: Called with the next value; null turns it off.
- `icon`: A 16 icon before its text (Carbon's `renderIcon`).
- `avatar`: A small picture before its text (a palette's swatch), 16 across; it replaces `icon`.
- `semanticLabel`: Its name to a screen reader; null: `label`'s text.
- `style`: Overrides, over `CarbonThemeData.chipStyle`, for its state (selected while chosen): its background (`RawStyle.backgroundColor`), a frame (`RawStyle.side`, else `RawStyle.sideColor`), its outline (`RawStyle.shape`, `RawStyle.borderRadius` or `RawStyle.corners`, each corner's step), `RawStyle.shadows`, its overlay (`RawStyle.overlayColor`), its text (`RawStyle.foregroundColor`, `RawStyle.textStyle`), the tick and icon (`RawStyle.iconColor`, `RawStyle.iconSize`) and the tick's spring (`RawStyle.motion`), its padding (`RawStyle.padding`), its size (`RawStyle.minimumSize`, `RawStyle.maximumSize`, `RawStyle.fixedSize`), its target (`RawStyle.tapTargetSize`), its pointer (`RawStyle.mouseCursor`) and the layers under and over it (`RawStyle.backgroundBuilder`, `RawStyle.foregroundBuilder`).

API: [CarbonChip](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonChip-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Saved and activate it again to clear the filter.
- **Screen readers.** Read the chip’s name and selection state, then continue to the list to see which items remain.
- **Direction and type.** The chip precedes the items in both directions. Increase the text size to check the label alongside the results.
