# Select in WeUI

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/weui.md) for a few answers that can all be in view.
- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/weui.md) for a list long enough to search.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/weui.md) for several answers.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Choose a paper size

On a phone the choices come up in a sheet, in a wide window in a menu under the field.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
        WeSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            WeSelectItem(value: 'A4', label: 'A4'),
            WeSelectItem(value: 'A5', label: 'A5'),
            WeSelectItem(value: 'Letter', label: 'Letter'),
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
  const WeApp(
    home: Center(child: ChoosePaper()),
  ),
);
```

## Parameters

- `items`: The choices, in order.
- `value`: The one chosen; null for none yet.
- `onChanged`: Called with the choice made; null turns it off.
- `labelText`: Its name, before what is chosen.
- `hintText`: What stands in it while nothing is chosen.
- `errorText`: What is wrong, in place of `helperText`.
- `required`: Whether a choice has to be made.
- `helperText`: A line of help under it.
- `menuStyle`: The menu's look over `WeThemeData.menuStyle`.

API: [WeSelect](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the select and open its list. Use the arrows and Enter to choose, or Escape to leave the previous value in place.
- **Screen readers.** Listen for the field name and current value. In the list, each paper size has a distinct name.
- **Direction and type.** The menu takes the page’s direction and text scale. Try opening it on a narrow page at 200%.
