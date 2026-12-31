# Select: `CyberdeckSelect`

A select holds one answer from a fixed list that opens when it is pressed.

**Use it** for more answers than there is room to show, such as paper sizes.

**Use instead:**

- [`CyberdeckRadioGroup`](radio-group.md) for a few answers that can all be in view.
- [`CyberdeckCombobox`](combobox.md) for a list long enough to search.
- [`CyberdeckTagInput`](multi-select.md) for several answers.

## How it is made

`CyberdeckSelect<T>(…)`

- `required List<CyberdeckSelectItem<T>> items`: The options in their order.
- `required T? value`: The chosen option; null for none.
- `required ValueChanged<T>? onChanged`: Called with the new option; null disables it.
- `String? labelText`: The label above it.
- `String? hintText`: Shown while there is no `value`.
- `String? errorText`: The error text under it.
- `Widget? label`: A widget above it, in place of `labelText`.
- `Widget? hint`: A widget that is shown while there is no `value`, in place of `hintText`.
- `Widget? error`: A widget under it for an error, in place of `errorText`.
- `Widget Function(BuildContext, CyberdeckSelectItem<T>, Set<WidgetState>)? itemBuilder`: Builds what is in a row of the list.
- `CyberdeckStyle? menuStyle`: The style of its list, over `CyberdeckThemeData.menuStyle`, as `CyberdeckMenu.style`.

## Its pieces

`CyberdeckSelectItem<T>(…)`: An option of a `CyberdeckSelect`.

- `required T value`: The value it stands for.
- `required Widget label`: Its label.
- `String? semanticLabel`: The name for a screen reader; null reads the `label`.
- `Widget? leading`: What is before the label, such as an icon.

## Choose a paper size

Open Paper size and choose A5 or Letter. The line below names the paper that is chosen.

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
```
