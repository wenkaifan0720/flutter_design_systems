# Select in Sketch

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/sketch.md) for a few answers that can all be in view.
- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/sketch.md) for a list long enough to search.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/sketch.md) for several answers.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Choose a paper size

```dart
import 'package:sketch_ui/sketch_ui.dart';

class ChoosePaper extends StatefulWidget {
  const ChoosePaper({super.key});

  @override
  State<ChoosePaper> createState() => _ChoosePaperState();
}

class _ChoosePaperState extends State<ChoosePaper> {
  String paper = 'A4';

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 360),
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SketchSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            SketchSelectItem(value: 'A4', label: 'A4'),
            SketchSelectItem(value: 'A5', label: 'A5'),
            SketchSelectItem(value: 'Letter', label: 'Letter'),
          ],
          onChanged: (value) => setState(() => paper = value),
        ),
        const SizedBox(height: 12),
        Text('Print on $paper'),
      ],
    ),
  );
}

void main() => runApp(
  const SketchApp(
    home: Center(child: ChoosePaper()),
  ),
);
```

## Parameters

- `items`: Its choices.
- `value`: The chosen value; null shows `hintText`.
- `onChanged`: Called with the value chosen; null turns it off.
- `labelText`: The label above it.
- `hintText`: Text shown while nothing is chosen.
- `helperText`: Help under it.
- `errorText`: What is wrong, under it.
- `semanticLabel`: Its name for a screen reader when there is no `labelText`.

API: [SketchSelect](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the select and open its list. Use the arrows and Enter to choose, or Escape to leave the previous value in place.
- **Screen readers.** Listen for the field name and current value. In the list, each paper size has a distinct name.
- **Direction and type.** The menu takes the page’s direction and text scale. Try opening it on a narrow page at 200%.
