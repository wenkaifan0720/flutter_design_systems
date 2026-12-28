# Select in Ant Design

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/ant.md) for a few answers that can all be in view.
- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/ant.md) for a list long enough to search.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/ant.md) for several answers.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Choose a paper size

On a computer the list opens at the field, on a phone the choices are on a wheel.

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

void main() => runApp(
  const AntApp(
    home: Center(child: ChoosePaper()),
  ),
);
```

## Parameters

- `options`: The choices, in order.
- `value`: The one chosen; null for none yet.
- `onChanged`: Called with the choice made; null turns it off.
- `labelText`: Its name, over it.
- `hintText`: What stands in it while nothing is chosen.
- `helperText`: A line of help under it.
- `errorText`: What is wrong, in place of `helperText`.
- `prefix`: What stands before the choice: an icon, a word.
- `popupMatchesWidth`: Whether the list is as wide as the field; as wide as its longest row otherwise.
- `size`: How large it is; its form's size when null, and the middle one outside one.
- `variant`: How its box looks; as its form says when null.

API: [AntSelect](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the select and open its list. Use the arrows and Enter to choose, or Escape to leave the previous value in place.
- **Screen readers.** Listen for the field name and current value. In the list, each paper size has a distinct name.
- **Direction and type.** The menu takes the page’s direction and text scale. Try opening it on a narrow page at 200%.
