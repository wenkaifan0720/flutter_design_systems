# Select in IBM Carbon

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [Radio group](https://wenkaifan0720.github.io/flutter_design_systems/docs/radio-group/carbon.md) for a few answers that can all be in view.
- [Combobox](https://wenkaifan0720.github.io/flutter_design_systems/docs/combobox/carbon.md) for a list long enough to search.
- [Multi-select](https://wenkaifan0720.github.io/flutter_design_systems/docs/multi-select/carbon.md) for several answers.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Choose a paper size

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
        CarbonSelect<String>(
          labelText: 'Paper size',
          value: paper,
          items: const [
            CarbonSelectItem(value: 'A4', label: 'A4'),
            CarbonSelectItem(value: 'A5', label: 'A5'),
            CarbonSelectItem(value: 'Letter', label: 'Letter'),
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
  const CarbonApp(
    home: Center(child: ChoosePaper()),
  ),
);
```

## Parameters

- `items`: Its choices.
- `value`: The chosen value; null shows `hintText`.
- `onChanged`: Called with the value chosen; null turns it off.
- `labelText`: The label above it.
- `label`: What the field is, drawn over it in place of `labelText`.
- `hintText`: Text shown while nothing is chosen.
- `hint`: Shown while it is empty, in place of `hintText`.
- `helperText`: Help under it.
- `helper`: Help under it, in place of `helperText`.
- `errorText`: What is wrong, under it.
- `error`: What is wrong, under it, in place of `errorText`; given, the field is wrong.
- `semanticLabel`: Its name for a screen reader when there is no `labelText`.
- `style`: Overrides for the field, over `CarbonThemeData.selectStyle` (then `CarbonThemeData.textFieldStyle`), for its state: its fill, overlay, line, outline, shadows, padding and size, as `CarbonTextField.style` reads them; its text (`RawStyle.foregroundColor`, `RawStyle.textStyle`), its chevron (`RawStyle.iconColor`, `RawStyle.iconSize`), its cursor and its target (`RawStyle.tapTargetSize`).
- `menuStyle`: Overrides for the list it opens, over `CarbonThemeData.menuStyle`: the panel's fill, line, outline, shadows and size (a `RawStyle.maximumSize` height its tallest, 360 of its own); each row's overlay, text, icons, padding and height, for the row's state.

API: [CarbonSelect](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonSelect-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the select and open its list. Use the arrows and Enter to choose, or Escape to leave the previous value in place.
- **Screen readers.** Listen for the field name and current value. In the list, each paper size has a distinct name.
- **Direction and type.** The menu takes the page’s direction and text scale. Try opening it on a narrow page at 200%.
