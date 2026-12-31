# Icon button: `ExpressiveIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`ExpressiveFilledButton`](button.md) when the symbol alone could be misread.
- [`ExpressiveFloatingToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`ExpressiveIconButton(icon, …)`

- `Widget icon`: The icon, such as an `Icon` with one of `ExpressiveSymbols`.
- `required VoidCallback? onPressed`: Called when pressed.
- `ExpressiveIconButtonSize size = ExpressiveIconButtonSize.small`: The size.
- `ExpressiveIconButtonWidth width = ExpressiveIconButtonWidth.uniform`: How wide it is for its height.
- `ExpressiveIconButtonShape shape = ExpressiveIconButtonShape.round`: The corners.
- `bool vibrant = false`: Whether the icon has the theme's colour for icons, and not the colour around it.
- `String? semanticLabel`: The name for a screen reader.
- `String? tooltip`: The text of its tooltip.
- `VoidCallback? onLongPress`: Called on a long press.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

`ExpressiveIconButton.filled(…)`: A button in the main colour. Without `vibrant`.

`ExpressiveIconButton.filledTonal(…)`: A button in a light secondary colour. Without `vibrant`.

`ExpressiveIconButton.outlined(…)`: A button with a border.

## Its pieces

`ExpressiveIconButtonShape`: `round`, `square`

`ExpressiveIconButtonSize`: `extraSmall`, `small`, `medium`, `large`, `extraLarge`

`ExpressiveIconButtonWidth`: `narrow`, `uniform`, `wide`

## Add a day

Press the plus to make a loan one day longer. The number below shows for how many days it is now.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
      ExpressiveIconButton(
        Icon(ExpressiveSymbols.add),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```
