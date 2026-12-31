# Select in Fluent

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/fluent2.md) for a few answers that can all be in view.
- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/fluent2.md) for a list long enough to search.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/fluent2.md) for several answers.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Choose a paper size

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
        Fluent2Select<String>(
          semanticLabel: 'Paper size',
          value: paper,
          options: const [
            Fluent2Option('A4', 'A4'),
            Fluent2Option('A5', 'A5'),
            Fluent2Option('Letter', 'Letter'),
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
  const Fluent2App(
    home: Center(child: ChoosePaper()),
  ),
);
```

## Parameters

- `semanticLabel`: The name for a screen reader and the title of the sheet on a phone; when null, the label of the form field around it.
- `options`: The options, in order.
- `value`: The value of the chosen option; null shows the `prompt`.
- `onChanged`: Called with the value of the chosen option; null disables it.

API: [Fluent2Select](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2Select-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the list. Up and Down go through it, Enter chooses, and Escape leaves the answer as it was. In most design systems a letter goes to the next answer that begins with it.
- **Screen readers.** It is read with its label and its answer, and whether the list is open.
- **Direction and type.** The list opens at the field, over it where there is no room below.
