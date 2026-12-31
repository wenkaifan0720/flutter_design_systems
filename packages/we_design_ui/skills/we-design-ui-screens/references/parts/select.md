# Select: `WeSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`WeRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`WeCombobox`](combobox.md) for a list long enough to search.
- [`WeTagInput`](multi-select.md) for several answers.

## How it is made

`WeSelect<T>(…)`

- `required List<WeSelectItem<T>> items`: The options, in order.
- `required T? value`: The selected value; null for none.
- `required ValueChanged<T>? onChanged`: Called with the new value; null disables it.
- `String? labelText`: The label.
- `String? hintText`: Shown while nothing is selected.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `bool required = false`: Whether it must be filled in.
- `FocusNode? focusNode`: The focus node; null creates one.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.
- `WeStyle? menuStyle`: The style of the menu, over `WeThemeData.menuStyle`.

`WeSelect<T>.pill(…)`: A small button that shows the selected option and opens a menu, such as to sort a list. Also takes `String? semanticLabel`. Without `labelText`, `helperText`, `errorText`, `required`.

## Its pieces

`WeSelectItem<T>(…)`: An option of a `WeSelect`.

- `required T value`: The value.
- `required String label`: The label.
- `bool enabled = true`: Whether it can be selected.

## Choose a paper size

Open Paper size and choose A5 or Letter. The line below names the paper that is chosen.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        WeSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            WeSelectItem(value: 'A4', label: 'A4'),
            WeSelectItem(value: 'A5', label: 'A5'),
            WeSelectItem(value: 'Letter', label: 'Letter'),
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
