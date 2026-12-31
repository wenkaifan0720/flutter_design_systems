# Select in Terminal

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/terminal.md) for a few answers that can all be in view.
- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/terminal.md) for a list long enough to search.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/terminal.md) for several answers.

Package: [`terminal_ui`](https://pub.dev/packages/terminal_ui), added with `flutter pub add terminal_ui`. Setup, styles and palettes: [Terminal](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/terminal.md).

## Choose a paper size

```dart
import 'package:terminal_ui/terminal_ui.dart';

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
        TermSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            TermSelectItem(value: 'A4', label: 'A4'),
            TermSelectItem(value: 'A5', label: 'A5'),
            TermSelectItem(value: 'Letter', label: 'Letter'),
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
  const TermApp(
    home: Center(child: ChoosePaper()),
  ),
);
```

## Parameters

- `labelText`: The label, in the top of the frame.
- `items`: The options.
- `value`: The chosen value; null for none.
- `onChanged`: Called with the value that is chosen; null disables it.

API: [TermSelect](https://pub.dev/documentation/terminal_ui/latest/terminal_ui/TermSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the list. Up and Down go through it, Enter chooses, and Escape leaves the answer as it was. In most design systems a letter goes to the next answer that begins with it.
- **Screen readers.** It is read with its label and its answer, and whether the list is open.
- **Direction and type.** The list opens at the field, over it where there is no room below.
