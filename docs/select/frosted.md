# Select in Frosted Glass

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/frosted.md) for a few answers that can all be in view.
- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/frosted.md) for a list long enough to search.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/frosted.md) for several answers.

Package: [`frosted_ui`](https://pub.dev/packages/frosted_ui), added with `flutter pub add frosted_ui`. Setup, styles and palettes: [Frosted Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/frosted.md).

## Choose a paper size

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
        FrostedSelect<String>(
          labelText: 'Paper size',
          value: paper,
          options: const [
            FrostedSelectOption('A4', Text('A4')),
            FrostedSelectOption('A5', Text('A5')),
            FrostedSelectOption('Letter', Text('Letter')),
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
  const FrostedApp(
    home: Center(child: ChoosePaper()),
  ),
);
```

## Parameters

- `labelText`: The label above the field.
- `options`: The options.
- `value`: The selected value; null shows the hint.
- `onChanged`: Called with the selected value; null disables it.

API: [FrostedSelect](https://pub.dev/documentation/frosted_ui/latest/frosted_ui/FrostedSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the list. Up and Down go through it, Enter chooses, and Escape leaves the answer as it was. In most design systems a letter goes to the next answer that begins with it.
- **Screen readers.** It is read with its label and its answer, and whether the list is open.
- **Direction and type.** The list opens at the field, over it where there is no room below.
