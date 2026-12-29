# Chips in Pixel

Chips are small labels that each turn a filter on or off.

**Use them** above a list, for a few filters people switch often.

**Use instead:**

- [Tag](https://wenkaifan0720.github.io/flutter_design_systems/docs/tag/pixel_art.md) for a label that only informs.
- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/pixel_art.md) when exactly one is always on.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/pixel_art.md) for labels chosen from a long list.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Filter saved items

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
      PixelChip(
        label: const Text('Saved'),
        selected: savedOnly,
        onSelected: (next) => setState(() => savedOnly = next),
      ),
      const PixelGapY(6),
      PixelText(savedOnly ? 'Field notes' : 'Field notes · Reading list'),
    ],
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: FilterSaved()),
  ),
);
```

## Parameters

- `label`: Its words.
- `selected`: Whether it is chosen: the fill colour and a check.
- `onSelected`: Called with its next state when pressed; null shows a plain tag.
- `icon`: A glyph before the words when not chosen.

API: [PixelChip](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelChip-class.html)

## Shared behaviour

- **Keyboard and focus.** Each chip is a Tab stop. Enter or Space chooses it, and a second press lets it go.
- **Screen readers.** A chip is read with its words and whether it is chosen. If it filters a list, say in words what is left of the list.
- **Direction and type.** The chips run from the reading start and wrap onto more lines.
