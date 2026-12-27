# Select in Backlit

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/backlit.md) for a few answers that can all be in view.
- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/backlit.md) for a list long enough to search.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/backlit.md) for several answers.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Choose a paper size

The list opens over or under the field; the chosen row has a check.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
        BacklitSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            BacklitSelectItem(value: 'A4', label: 'A4'),
            BacklitSelectItem(value: 'A5', label: 'A5'),
            BacklitSelectItem(value: 'Letter', label: 'Letter'),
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
  const BacklitApp(
    home: Center(child: ChoosePaper()),
  ),
);
```

## Parameters

- `items`: The choices: each a `BacklitSelectItem` with a value and a label.
- `value`: The chosen value.
- `onChanged`: Receives the chosen value; null turns the field off.
- `labelText`: The field's name, over it.
- `hintText`: Words in the field while nothing is chosen.
- `errorText`: An error under the field, and a red line round it.
- `required`: Whether it has to be filled in.
- `helperText`: A line of help under it.

API: [BacklitSelect](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the select and open its list. Use the arrows and Enter to choose, or Escape to leave the previous value in place.
- **Screen readers.** Listen for the field name and current value. In the list, each paper size has a distinct name.
- **Direction and type.** The menu takes the page’s direction and text scale. Try opening it on a narrow page at 200%.
