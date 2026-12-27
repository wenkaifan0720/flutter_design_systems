# Select in HyperOS

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/hyper.md) for a few answers that can all be in view.
- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/hyper.md) for a list long enough to search.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/hyper.md) for several answers.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Choose a paper size

The list opens below the field, or above it when there is more room. The chosen item has a check.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
        HyperSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            HyperSelectItem(value: 'A4', label: 'A4'),
            HyperSelectItem(value: 'A5', label: 'A5'),
            HyperSelectItem(value: 'Letter', label: 'Letter'),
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
  const HyperApp(
    home: Center(child: ChoosePaper()),
  ),
);
```

## Parameters

- `items`: The choices. Each `HyperSelectItem` has a value and a label.
- `value`: The chosen value.
- `onChanged`: Called with the chosen value. Null disables the field.
- `labelText`: The label above the field.
- `hintText`: The hint shown until something is chosen.
- `errorText`: An error message under the field, which gets a red outline.
- `style`: The levers for this field: `corners` is how round it is, and `press` how dark it gets under a finger. `menuStyle` is for the list that opens.

API: [HyperSelect](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the select and open its list. Use the arrows and Enter to choose, or Escape to leave the previous value in place.
- **Screen readers.** Listen for the field name and current value. In the list, each paper size has a distinct name.
- **Direction and type.** The menu takes the page’s direction and text scale. Try opening it on a narrow page at 200%.
