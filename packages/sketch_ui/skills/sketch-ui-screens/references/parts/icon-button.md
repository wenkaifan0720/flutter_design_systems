# Icon button: `SketchIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`SketchButton`](button.md) when the symbol alone could be misread.
- [`SketchToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`SketchIconButton(…)`

- `required Widget icon`: The icon.
- `required String semanticLabel`: The name for a screen reader.
- `required VoidCallback? onPressed`: Called when it is pressed; null disables it.
- `bool? selected`: Whether it is on; null for a button that can't be on or off.
- `FocusNode? focusNode`: The focus node; null creates one.

Used with it: [`SketchIcon`](drawn-by-hand.md).

## Add a day

Press the plus to make a loan one day longer. The number below shows for how many days it is now.

```dart
import 'package:sketch_ui/sketch_ui.dart';

class AddADay extends StatefulWidget {
  const AddADay({super.key});

  @override
  State<AddADay> createState() => _AddADayState();
}

class _AddADayState extends State<AddADay> {
  int days = 7;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      SketchIconButton(
        icon: const SketchIcon(SketchIcons.plus),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```
