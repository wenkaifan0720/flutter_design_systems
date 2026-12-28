# Chips in Adobe Spectrum

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/spectrum.md) for a label that only informs.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/spectrum.md) when exactly one is always on.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/spectrum.md) for labels chosen from a long list.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Filter saved items

Put several in a `SpectrumTagGroup`, which gives them a label and lets them wrap.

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

void main() => runApp(
  const SpectrumApp(
    home: Center(child: FilterSaved()),
  ),
);
```

## Parameters

- `label`: The text of the tag.
- `selected`: Whether the tag is on.
- `onSelected`: Called with the new value when the tag is pressed.
- `onPressed`: Called when the tag is pressed, for one that does something instead of being on or off.
- `onRemoved`: Shows a cross at the end of the tag. Called when the cross is pressed.
- `removeLabel`: The name of the cross, for a screen reader. By default "Delete" and the text of the tag.
- `icon`: An icon before the text.
- `emphasized`: Whether a tag that is on is blue and not black.

API: [SpectrumTag](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumTag-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to Saved and activate it again to clear the filter.
- **Screen readers.** Read the chip’s name and selection state, then continue to the list to see which items remain.
- **Direction and type.** The chip precedes the items in both directions. Increase the text size to check the label alongside the results.
