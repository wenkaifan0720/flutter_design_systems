# Select in Material (Flutter)

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/material.md) for a few answers that can all be in view.
- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/material.md) for a list long enough to search.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/material.md) for several answers.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Choose a paper size

```dart
import 'package:material_ui/material_ui.dart';

class ChoosePaper extends StatefulWidget {
  const ChoosePaper({super.key});
  @override
  State<ChoosePaper> createState() => _ChoosePaperState();
}

class _ChoosePaperState extends State<ChoosePaper> {
  String paper = 'A4';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      DropdownMenu<String>(
        label: const Text('Paper size'),
        initialSelection: paper,
        onSelected: (value) {
          if (value != null) setState(() => paper = value);
        },
        dropdownMenuEntries: const [
          DropdownMenuEntry(value: 'A4', label: 'A4'),
          DropdownMenuEntry(value: 'A5', label: 'A5'),
          DropdownMenuEntry(value: 'Letter', label: 'Letter'),
        ],
      ),
      const SizedBox(height: 12),
      Text('Print on $paper'),
    ],
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: ChoosePaper())),
  ),
);
```

## Parameters

- `dropdownMenuEntries`: The options, as DropdownMenuEntry values with labels.
- `initialSelection`: The option chosen when the menu is first built.
- `onSelected`: Called with the chosen value.
- `label`: The field's name.
- `enableFilter`: Whether typing narrows the options.
- `width`: The field's width; by default it fits the widest option.

API: [DropdownMenu](https://pub.dev/documentation/material_ui/latest/material_ui/DropdownMenu-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the select and open its list. Use the arrows and Enter to choose, or Escape to leave the previous value in place.
- **Screen readers.** Listen for the field name and current value. In the list, each paper size has a distinct name.
- **Direction and type.** The menu takes the page’s direction and text scale. Try opening it on a narrow page at 200%.
