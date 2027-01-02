# Select: `Win95Select`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`Win95RadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`Win95Combobox`](combobox.md) for a list long enough to search.
- [`Win95TagInput`](multi-select.md) for several answers.

## How it is made

`Win95Select<T>(…)`

- `required List<Win95SelectItem<T>> items`: The options, in order.
- `required T? value`: The chosen value.
- `required ValueChanged<T>? onChanged`: Called with the new value; null disables it.
- `String? labelText`: The label above it.
- `String? helperText`: What helps to fill in the field, below it.
- `String? errorText`: What is wrong with the value, in red below the field instead of `helperText`.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `FocusNode? focusNode`: The focus node; null creates one.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.
- `Win95Style? listStyle`: The style of its list, over `Win95ThemeData.listStyle`.

## Its pieces

`Win95SelectItem<T>(…)`: An option of a `Win95Select`.

- `required T value`: The value.
- `required String label`: The text.
- `Widget? icon`: A picture before the text, 16 pixels wide and high.
- `bool enabled = true`: Whether it can be chosen.

## Choose a paper size

Open Paper size and choose A5 or Letter. The line below names the paper that is chosen.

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
```
