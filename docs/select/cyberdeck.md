# Select in Cyberdeck

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/cyberdeck.md) for a few answers that can all be in view.
- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/cyberdeck.md) for a list long enough to search.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/cyberdeck.md) for several answers.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Choose a paper size

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';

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
        CyberdeckSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            CyberdeckSelectItem(value: 'A4', label: Text('A4')),
            CyberdeckSelectItem(value: 'A5', label: Text('A5')),
            CyberdeckSelectItem(value: 'Letter', label: Text('Letter')),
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
  const CyberdeckApp(
    home: Center(child: ChoosePaper()),
  ),
);
```

## Parameters

- `items`: Available options.
- `value`: Currently selected value, or null for none.
- `onChanged`: Called when an option is picked; null disables the select.
- `labelText`: Optional label above the select box.
- `hintText`: Placeholder text when `value` is null.
- `errorText`: Optional validation error message.
- `style`: Overrides, over `CyberdeckThemeData.selectStyle`.

API: [CyberdeckSelect](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the select and open its list. Use the arrows and Enter to choose, or Escape to leave the previous value in place.
- **Screen readers.** Listen for the field name and current value. In the list, each paper size has a distinct name.
- **Direction and type.** The menu takes the page’s direction and text scale. Try opening it on a narrow page at 200%.
