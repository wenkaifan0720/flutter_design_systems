# Select in Retro Desktop

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/retro_desktop.md) for a few answers that can all be in view.
- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/retro_desktop.md) for a list long enough to search.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/retro_desktop.md) for several answers.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Choose a paper size

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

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
    child: RetroDesktopSurface(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          RetroDesktopSelect<String>(
            labelText: 'Paper size',
            value: paper,
            options: const [
              RetroDesktopOption('A4', 'A4'),
              RetroDesktopOption('A5', 'A5'),
              RetroDesktopOption('Letter', 'Letter'),
            ],
            onChanged: (value) => setState(() => paper = value),
          ),
          const SizedBox(height: 12),
          Text('Print on $paper'),
        ],
      ),
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: ChoosePaper()),
  ),
);
```

## Parameters

- `labelText`: Visible name of the selection field.
- `options`: Paper sizes in menu order.
- `value`: Currently committed paper size.
- `onChanged`: Runs when the reader chooses a paper size.

API: [RetroDesktopSelect](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the select and open its list. Use the arrows and Enter to choose, or Escape to leave the previous value in place.
- **Screen readers.** Listen for the field name and current value. In the list, each paper size has a distinct name.
- **Direction and type.** The menu takes the page’s direction and text scale. Try opening it on a narrow page at 200%.
