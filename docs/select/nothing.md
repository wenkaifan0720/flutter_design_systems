# Select in Nothing OS

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/nothing.md) for a few answers that can all be in view.
- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/nothing.md) for a list long enough to search.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/nothing.md) for several answers.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Choose a paper size

`NothingSelect.pill` is a button instead of a field, for what a list shows or how it is sorted. The chosen item is a pill with a tick before its words.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
        NothingSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            NothingSelectItem(value: 'A4', label: 'A4'),
            NothingSelectItem(value: 'A5', label: 'A5'),
            NothingSelectItem(value: 'Letter', label: 'Letter'),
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
  const NothingApp(
    home: Center(child: ChoosePaper()),
  ),
);
```

## Parameters

- `items`: The choices. Each `NothingSelectItem` has a value and a label.
- `value`: The chosen value.
- `onChanged`: Called with the chosen value. Null disables the field.
- `labelText`: The label above the field.
- `hintText`: The hint shown until something is chosen.
- `errorText`: An error message under the field. The edge turns red.
- `helperText`: A line of help under the field.
- `required`: Whether a choice has to be made. The name gets a star.

API: [NothingSelect](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the select and open its list. Use the arrows and Enter to choose, or Escape to leave the previous value in place.
- **Screen readers.** Listen for the field name and current value. In the list, each paper size has a distinct name.
- **Direction and type.** The menu takes the page’s direction and text scale. Try opening it on a narrow page at 200%.
