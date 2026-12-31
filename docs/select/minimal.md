# Select in Minimal

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/minimal.md) for a few answers that can all be in view.
- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/minimal.md) for a list long enough to search.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/minimal.md) for several answers.

Package: [`minimal_ui`](https://pub.dev/packages/minimal_ui), added with `flutter pub add minimal_ui`. Setup, styles and palettes: [Minimal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/minimal.md).

## Choose a paper size

```dart
import 'package:minimal_ui/minimal_ui.dart';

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
        MinimalSelect<String>(
          labelText: 'Paper size',
          value: paper,
          options: const [
            MinimalSelectOption('A4', 'A4'),
            MinimalSelectOption('A5', 'A5'),
            MinimalSelectOption('Letter', 'Letter'),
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
  const MinimalApp(
    home: Center(child: ChoosePaper()),
  ),
);
```

## Parameters

- `labelText`: The label, also the title of the sheet.
- `options`: The options.
- `value`: The selected value; null shows `hintText`.
- `onChanged`: Called with the value that is selected; null disables it, and so does an empty `options`.

API: [MinimalSelect](https://pub.dev/documentation/minimal_ui/latest/minimal_ui/MinimalSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the list. Up and Down go through it, Enter chooses, and Escape leaves the answer as it was. In most design systems a letter goes to the next answer that begins with it.
- **Screen readers.** It is read with its label and its answer, and whether the list is open.
- **Direction and type.** The list opens at the field, over it where there is no room below.
