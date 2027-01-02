# Select in Windows 95

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/windows_95.md) for a few answers that can all be in view.
- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/windows_95.md) for a list long enough to search.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/windows_95.md) for several answers.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Choose a paper size

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
        Win95Select<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            Win95SelectItem(value: 'A4', label: 'A4'),
            Win95SelectItem(value: 'A5', label: 'A5'),
            Win95SelectItem(value: 'Letter', label: 'Letter'),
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
  const Win95App(
    home: Center(child: ChoosePaper()),
  ),
);
```

## Parameters

- `items`: The options, in order.
- `value`: The chosen value.
- `onChanged`: Called with the new value; null disables it.
- `labelText`: The label above it.
- `helperText`: What helps to fill in the field, below it.
- `errorText`: What is wrong with the value, in red below the field instead of `helperText`.
- `semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `listStyle`: The style of its list, over `Win95ThemeData.listStyle`.

API: [Win95Select](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95Select-class.html)

## Parameters of Win95SelectItem

- `value`: The value.
- `label`: The text.
- `icon`: A picture before the text, 16 pixels wide and high.
- `enabled`: Whether it can be chosen.

API: [Win95SelectItem](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95SelectItem-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the list. Up and Down go through it, Enter chooses, and Escape leaves the answer as it was. In most design systems a letter goes to the next answer that begins with it.
- **Screen readers.** It is read with its label and its answer, and whether the list is open.
- **Direction and type.** The list opens at the field, over it where there is no room below.
