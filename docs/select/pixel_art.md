# Select in Pixel

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/pixel_art.md) for a few answers that can all be in view.
- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/pixel_art.md) for a list long enough to search.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/pixel_art.md) for several answers.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Choose a paper size

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
        PixelSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            PixelSelectItem(value: 'A4', label: 'A4'),
            PixelSelectItem(value: 'A5', label: 'A5'),
            PixelSelectItem(value: 'Letter', label: 'Letter'),
          ],
          onChanged: (value) => setState(() => paper = value),
        ),
        const PixelGapY(6),
        PixelText('Print on $paper'),
      ],
    ),
  );
}

void main() => runApp(
  const PixelApp(
    home: Center(child: ChoosePaper()),
  ),
);
```

## Parameters

- `labelText`: The words over the well.
- `items`: The choices.
- `value`: The chosen value; null shows hintText.
- `onChanged`: Called with a new choice; null turns the select off.
- `hintText`: The words in the well when nothing is chosen.

API: [PixelSelect](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the list. Up and Down go through it, a letter goes to the next answer that begins with it, Enter chooses, and Escape leaves the answer as it was.
- **Screen readers.** It is read with its label and its answer, and whether the list is open.
- **Direction and type.** The list opens at the field, over it where there is no room below.
