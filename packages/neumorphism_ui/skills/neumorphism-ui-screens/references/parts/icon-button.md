# Icon button: `NeumorphicIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`NeumorphicButton`](button.md) when the symbol alone could be misread.
- [`NeumorphicToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`NeumorphicIconButton(icon, …)`

- `Widget icon`: The icon.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `required String semanticLabel`: The name for a screen reader.
- `VoidCallback? onPressed`: Called when it is pressed; null disables it.
- `double size = 44`: The width and height.
- `double? iconSize`: The size of the icon; null uses one that fits `size`.
- `Widget? badge`: A small number or text at its corner, on the accent colour.
- `String? badgeLabel`: What a screen reader reads for the `badge`, such as "3 new".
- `bool selected = false`: Whether it is on.

Has to be true: `size > 0`; `(iconSize ?? 1) > 0`.

## Add a day

Press the plus to make a loan one day longer. The number below shows for how many days it is now.

```dart
import 'package:neumorphism_ui/neumorphism_ui.dart';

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
      NeumorphicIconButton(
        Icon(NeumorphicGlyphs.plus),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```
