# Select in Mac OS 9

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/mac_os_9.md) for a few answers that can all be in view.
- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/mac_os_9.md) for a list long enough to search.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/mac_os_9.md) for several answers.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Choose a paper size

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
        MacOs9Select<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            MacOs9SelectItem(value: 'A4', label: 'A4'),
            MacOs9SelectItem(value: 'A5', label: 'A5'),
            MacOs9SelectItem(value: 'Letter', label: 'Letter'),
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
  const MacOs9App(
    home: Center(child: ChoosePaper()),
  ),
);
```

## Parameters

- `items`: The options, in order.
- `value`: The chosen value.
- `onChanged`: Called with the new value; null disables it.
- `labelText`: The label.
- `labelWidth`: The width of the label before it, as in `MacOs9Field.labelWidth`; null puts it above.
- `helperText`: A note under it that helps.
- `errorText`: What is wrong, in place of `helperText`.
- `semanticLabel`: The name for a screen reader, when there is no `labelText`.

API: [MacOs9Select](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9Select-class.html)

## Parameters of MacOs9SelectItem

- `value`: The value.
- `label`: The text.
- `icon`: A picture before the text, 16 pixels large; null for none.
- `enabled`: Whether it can be chosen.

API: [MacOs9SelectItem](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9SelectItem-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the list. Up and Down go through it, Enter chooses, and Escape leaves the answer as it was. In most design systems a letter goes to the next answer that begins with it.
- **Screen readers.** It is read with its label and its answer, and whether the list is open.
- **Direction and type.** The list opens at the field, over it where there is no room below.
