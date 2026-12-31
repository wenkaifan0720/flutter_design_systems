# Select: `AntSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`AntRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`AntAutoComplete`](combobox.md) for a list long enough to search.
- [`AntMultiSelect`](multi-select.md) for several answers.

## How it is made

`AntSelect<T>(…)`

- `required List<AntSelectOption<T>> options`: The options, in order.
- `required T? value`: The selected value; null for none.
- `required ValueChanged<T>? onChanged`: Called with the new value; null disables it.
- `String? labelText`: The label.
- `String? hintText`: Shown while nothing is selected.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `bool required = false`: Whether it must be filled in.
- `Widget? prefix`: What is before the selected option, such as an icon.
- `AntSize? size`: The size; when null, that of its form, or `AntSize.middle` without one.
- `AntFieldVariant? variant`: How the field looks; when null, as in its form.
- `bool popupMatchesWidth = true`: Whether the list is as wide as the field; when false, it is as wide as its longest option.
- `String? semanticLabel`: The name for a screen reader; `labelText` when null.
- `FocusNode? focusNode`: The focus node; null creates one.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.
- `AntStyle? popupStyle`: The style of the list, over `AntThemeData.dropdownStyle`.

## Its pieces

`AntFieldVariant`: `outlined`, `filled`, `borderless`, `underlined`

`AntSelectOption<T>(…)`: An option of an `AntSelect`.

- `required T value`: The value it stands for.
- `required String label`: The label.
- `String? description`: A second line below the label in the list.
- `Widget? icon`: An icon before the label.
- `bool enabled = true`: Whether it can be selected.

`AntSize`: `small`, `middle`, `large`

## Choose a paper size

Open Paper size and choose A5 or Letter. The line below names the paper that is chosen.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
        AntSelect<String>(
          labelText: 'Paper size',
          value: paper,
          options: const [
            AntSelectOption(value: 'A4', label: 'A4'),
            AntSelectOption(value: 'A5', label: 'A5'),
            AntSelectOption(value: 'Letter', label: 'Letter'),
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
