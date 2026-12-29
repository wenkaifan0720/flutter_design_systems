# Select in One UI

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/one_ui.md) for a few answers that can all be in view.
- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/one_ui.md) for a list long enough to search.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/one_ui.md) for several answers.

Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui), added with `flutter pub add one_design_ui`. Setup, styles and palettes: [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui.md).

## Choose a paper size

The list opens below the field, or above it when there is more room. The chosen item has a check.

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
        OneSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            OneSelectItem(value: 'A4', label: 'A4'),
            OneSelectItem(value: 'A5', label: 'A5'),
            OneSelectItem(value: 'Letter', label: 'Letter'),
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
  const OneApp(
    home: Center(child: ChoosePaper()),
  ),
);
```

## Parameters

- `items`: The choices. Each `OneSelectItem` has a value and a label.
- `value`: The chosen value.
- `onChanged`: Called with the chosen value. Null disables the field.
- `labelText`: The label above the field.
- `hintText`: The hint shown until something is chosen.
- `errorText`: An error message under the field. The line under the field turns red.

API: [OneSelect](https://pub.dev/documentation/one_design_ui/latest/one_design_ui/OneSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the list. Up and Down go through it, a letter goes to the next answer that begins with it, Enter chooses, and Escape leaves the answer as it was.
- **Screen readers.** It is read with its label and its answer, and whether the list is open.
- **Direction and type.** The list opens at the field, over it where there is no room below.
