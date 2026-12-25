# Select in Polariscope

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/polariscope.md) for a few answers that can all be in view.
- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/polariscope.md) for a list long enough to search.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/polariscope.md) for several answers.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Choose a paper size

The list drops on a raised plate; the chosen row is printed.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
        PolariscopeSelect<String>(
          label: 'Paper size',
          value: paper,
          items: const [
            PolariscopeSelectItem(value: 'A4', label: 'A4'),
            PolariscopeSelectItem(value: 'A5', label: 'A5'),
            PolariscopeSelectItem(value: 'Letter', label: 'Letter'),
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
  const PolariscopeApp(
    home: Center(child: ChoosePaper()),
  ),
);
```

## Parameters

- `items`: The choices: each a `PolariscopeSelectItem` with a value and a label.
- `value`: The chosen value.
- `onChanged`: Receives the chosen value; null turns the field off.
- `label`: The field's name, over its window.
- `hintText`: Words in the window while nothing is chosen.
- `errorText`: An error under the field; the window's rim takes a notch of stress where the label sits.

API: [PolariscopeSelect](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the select and open its list. Use the arrows and Enter to choose, or Escape to leave the previous value in place.
- **Screen readers.** Listen for the field name and current value. In the list, each paper size has a distinct name.
- **Direction and type.** The menu takes the page’s direction and text scale. Try opening it on a narrow page at 200%.
