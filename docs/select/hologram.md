# Select in Hologram

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/hologram.md) for a few answers that can all be in view.
- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/hologram.md) for a list long enough to search.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/hologram.md) for several answers.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Choose a paper size

```dart
import 'package:hologram_ui/hologram_ui.dart';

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
        HologramSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            HologramSelectItem(value: 'A4', label: 'A4'),
            HologramSelectItem(value: 'A5', label: 'A5'),
            HologramSelectItem(value: 'Letter', label: 'Letter'),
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
  const HologramApp(
    home: Center(child: ChoosePaper()),
  ),
);
```

## Parameters

- `items`: The options: `HologramSelectItem`s, each a value and its words.
- `value`: The chosen value.
- `onChanged`: Called with the value chosen; null turns it off.
- `labelText`: The label over it.
- `hintText`: Words shown while nothing is chosen.
- `style`: Overrides for the control, over `HologramThemeData.selectStyle`.
- `menuStyle`: Overrides for the list, over `HologramThemeData.menuStyle`.

API: [HologramSelect](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the list. Up and Down go through it, a letter goes to the next answer that begins with it, Enter chooses, and Escape leaves the answer as it was.
- **Screen readers.** It is read with its label and its answer, and whether the list is open.
- **Direction and type.** The list opens at the field, over it where there is no room below.
