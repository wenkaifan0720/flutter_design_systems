# Select in Studio

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/studio.md) for a few answers that can all be in view.
- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/studio.md) for a list long enough to search.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/studio.md) for several answers.

Package: [`studio_ui`](https://pub.dev/packages/studio_ui), added with `flutter pub add studio_ui`. Setup, styles and palettes: [Studio](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/studio.md).

## Choose a paper size

```dart
import 'package:studio_ui/studio_ui.dart';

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
        StudioSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            StudioSelectItem(value: 'A4', label: 'A4'),
            StudioSelectItem(value: 'A5', label: 'A5'),
            StudioSelectItem(value: 'Letter', label: 'Letter'),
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
  const StudioApp(
    home: Center(child: ChoosePaper()),
  ),
);
```

## Parameters

- `labelText`: The label above it.
- `items`: The options, in order.
- `value`: The value of the chosen option; null when none is.
- `onChanged`: Called with the value the user chose; null disables it.

API: [StudioSelect](https://pub.dev/documentation/studio_ui/latest/studio_ui/StudioSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space opens the list. Up and Down go through it, Enter chooses, and Escape leaves the answer as it was. In most design systems a letter goes to the next answer that begins with it.
- **Screen readers.** It is read with its label and its answer, and whether the list is open.
- **Direction and type.** The list opens at the field, over it where there is no room below.
