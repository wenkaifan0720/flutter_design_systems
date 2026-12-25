# Select in Liquid Glass

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/liquid_glass.md) for a few answers that can all be in view.
- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/liquid_glass.md) for a list long enough to search.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/liquid_glass.md) for several answers.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Choose a paper size

```dart
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 8,
          children: [
            const Text('Paper size'),
            GlassMenuPicker<String>(
              semanticLabel: 'Paper size',
              value: paper,
              options: const ['A4', 'A5', 'Letter'],
              onChanged: (value) => setState(() => paper = value),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Text('Print on $paper'),
      ],
    ),
  );
}

void main() => runApp(
  const GlassApp(
    home: Center(child: ChoosePaper()),
  ),
);
```

## Parameters

- `value`: The option chosen.
- `options`: What can be chosen, in the menu's order.
- `onChanged`: Called with the option chosen.
- `labelOf`: An option's words, on the button and in the menu; its `toString` when null.
- `semanticLabel`: What a screen reader calls it, before the value.
- `glass`: Whether the button is glass, as in a toolbar or over a photo; off, as in a page's content, it is accent words on the page.
- `kind`: Regular or clear glass for the button, with `glass`.

API: [GlassMenuPicker](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassMenuPicker-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the select and open its list. Use the arrows and Enter to choose, or Escape to leave the previous value in place.
- **Screen readers.** Listen for the field name and current value. In the list, each paper size has a distinct name.
- **Direction and type.** The menu takes the page’s direction and text scale. Try opening it on a narrow page at 200%.
