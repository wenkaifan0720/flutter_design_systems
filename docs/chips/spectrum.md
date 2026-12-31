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

- `label`: The label.
- `selected`: Whether it is selected.
- `onSelected`: Called with the new value when pressed; null means it can't be selected.
- `onPressed`: Called when pressed, for a tag that does something else than being selected.
- `onRemoved`: Called when its remove button is pressed; null shows no button.
- `removeLabel`: The name of the remove button for a screen reader; "Delete" and the label when null.
- `icon`: An icon or a small avatar before the label.
- `emphasized`: Whether it has the accent colour while it is selected, instead of black.

API: [SpectrumTag](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumTag-class.html)

## Shared behaviour

- **Keyboard and focus.** Each chip is a Tab stop. Enter or Space chooses it, and a second press lets it go.
- **Screen readers.** A chip is read with its words and whether it is chosen. If it filters a list, say in words what is left of the list.
- **Direction and type.** The chips run from the reading start and wrap onto more lines.
