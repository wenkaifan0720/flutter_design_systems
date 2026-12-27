# Select in Northern Lights

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/northern_lights.md) for a few answers that can all be in view.
- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/northern_lights.md) for a list long enough to search.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/northern_lights.md) for several answers.

Package: [`northern_lights_ui`](https://pub.dev/packages/northern_lights_ui), added with `flutter pub add northern_lights_ui`. Setup, styles and palettes: [Northern Lights](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/northern_lights.md).

## Choose a paper size

The list opens below the field, or above it when there is more room. The chosen item has a check.

```dart
import 'package:northern_lights_ui/northern_lights_ui.dart';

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
        AuroraSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            AuroraSelectItem(value: 'A4', label: 'A4'),
            AuroraSelectItem(value: 'A5', label: 'A5'),
            AuroraSelectItem(value: 'Letter', label: 'Letter'),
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
  const AuroraApp(
    home: Center(child: ChoosePaper()),
  ),
);
```

## Parameters

- `items`: The choices. Each `AuroraSelectItem` has a value and a label.
- `value`: The chosen value.
- `onChanged`: Called with the chosen value. Null disables the field.
- `labelText`: The label above the field.
- `hintText`: The hint shown until something is chosen.
- `errorText`: An error message under the field. The outline turns red.

API: [AuroraSelect](https://pub.dev/documentation/northern_lights_ui/latest/northern_lights_ui/AuroraSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the select and open its list. Use the arrows and Enter to choose, or Escape to leave the previous value in place.
- **Screen readers.** Listen for the field name and current value. In the list, each paper size has a distinct name.
- **Direction and type.** The menu takes the page’s direction and text scale. Try opening it on a narrow page at 200%.
