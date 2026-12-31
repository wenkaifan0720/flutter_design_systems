# Select in IBM Carbon

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/carbon.md) for a few answers that can all be in view.
- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/carbon.md) for a list long enough to search.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/carbon.md) for several answers.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Choose a paper size

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            CarbonSelectItem(value: 'A4', label: 'A4'),
            CarbonSelectItem(value: 'A5', label: 'A5'),
            CarbonSelectItem(value: 'Letter', label: 'Letter'),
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
  const CarbonApp(
    home: Center(child: ChoosePaper()),
  ),
);
```

## Parameters

- `items`: The options.
- `value`: The value of the chosen option; null when there is none.
- `onChanged`: Called with the value that is chosen; null disables it.
- `labelText`: The label above it.
- `label`: The label above it, in place of `labelText`.
- `hintText`: Shown while nothing is chosen.
- `hint`: Shown while nothing is chosen, in place of `hintText`.
- `helperText`: The help text under it.
- `helper`: The help text under it, in place of `helperText`.
- `errorText`: The error text under it.
- `error`: The error text under it, in place of `errorText`.
- `semanticLabel`: The name for a screen reader, when there is no `labelText`.
- `style`: The style of the field, over `CarbonThemeData.selectStyle` and `CarbonThemeData.textFieldStyle`, as `CarbonTextField.style`.
- `menuStyle`: The style of the list, over `CarbonThemeData.menuStyle`, as `CarbonMenu.style`.

API: [CarbonSelect](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the list. Up and Down go through it, Enter chooses, and Escape leaves the answer as it was. In most design systems a letter goes to the next answer that begins with it.
- **Screen readers.** It is read with its label and its answer, and whether the list is open.
- **Direction and type.** The list opens at the field, over it where there is no room below.
