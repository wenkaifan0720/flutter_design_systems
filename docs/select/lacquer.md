# Select in Art Deco

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/lacquer.md) for a few answers that can all be in view.
- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/lacquer.md) for a list long enough to search.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/lacquer.md) for several answers.

Package: [`lacquer_ui`](https://pub.dev/packages/lacquer_ui), added with `flutter pub add lacquer_ui`. Setup, styles and palettes: [Art Deco](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/lacquer.md).

## Choose a paper size

```dart
import 'package:lacquer_ui/lacquer_ui.dart';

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
        LacquerSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            LacquerSelectItem(value: 'A4', label: Text('A4')),
            LacquerSelectItem(value: 'A5', label: Text('A5')),
            LacquerSelectItem(value: 'Letter', label: Text('Letter')),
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
  const LacquerApp(
    home: Center(child: ChoosePaper()),
  ),
);
```

## Parameters

- `items`: The options, in order.
- `value`: The value of the chosen option; null when there is none.
- `onChanged`: Called with the new value; null disables it.
- `labelText`: The label above it.
- `semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `hintText`: Shown while nothing is selected.
- `helperText`: The help text under it.
- `errorText`: The error text under it.
- `focusNode`: The focus node; null creates one.
- `style`: Its style, over `LacquerThemeData.selectStyle`.

API: [LacquerSelect](https://pub.dev/documentation/lacquer_ui/latest/lacquer_ui/LacquerSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the list. Up and Down go through it, Enter chooses, and Escape leaves the answer as it was. In most design systems a letter goes to the next answer that begins with it.
- **Screen readers.** It is read with its label and its answer, and whether the list is open.
- **Direction and type.** The list opens at the field, over it where there is no room below.
