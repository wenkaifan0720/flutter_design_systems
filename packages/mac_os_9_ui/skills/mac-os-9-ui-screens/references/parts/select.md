# Select: `MacOs9Select`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`MacOs9RadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`MacOs9Combobox`](combobox.md) for a list long enough to search.
- [`MacOs9TagInput`](multi-select.md) for several answers.

## How it is made

`MacOs9Select<T>(…)`

- `required List<MacOs9SelectItem<T>> items`: The options, in order.
- `required T? value`: The chosen value.
- `required ValueChanged<T>? onChanged`: Called with the new value; null disables it.
- `String? labelText`: The label.
- `int? labelWidth`: The width of the label before it, as in `MacOs9Field.labelWidth`; null puts it above.
- `String? helperText`: A note under it that helps.
- `String? errorText`: What is wrong, in place of `helperText`.
- `String? semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `FocusNode? focusNode`: The focus node; null creates one.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.
- `MacOs9Style? menuStyle`: The style of its menu, over `MacOs9ThemeData.menuStyle`.

## Its pieces

`MacOs9SelectItem<T>(…)`: An option of a `MacOs9Select`.

- `required T value`: The value.
- `required String label`: The text.
- `Widget? icon`: A picture before the text, 16 pixels large; null for none.
- `bool enabled = true`: Whether it can be chosen.

## Choose a paper size

Open Paper size and choose A5 or Letter. The line below names the paper that is chosen.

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
```
