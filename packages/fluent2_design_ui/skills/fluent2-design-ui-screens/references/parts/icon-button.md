# Icon button: `Fluent2IconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`Fluent2Button`](button.md) when the symbol alone could be misread.
- [`Fluent2Toolbar`](toolbar.md) for a whole set of tools.

## How it is made

`Fluent2IconButton(icon, …)`

- `Widget icon`: The icon.
- `required String semanticLabel`: The name for a screen reader.
- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `Fluent2ButtonAppearance appearance = Fluent2ButtonAppearance.subtle`: How strongly it stands out.
- `Fluent2ButtonSize size = Fluent2ButtonSize.medium`: The size.
- `Fluent2ButtonShape? shape`: The corners; when null, those of `style` or the theme, or else `Fluent2ButtonShape.rounded`.
- `bool? selected`: Whether a toggle button is on; null when it isn't one.
- `Widget? filled`: The icon while `selected`; when null, `icon` is drawn filled.
- `Color? color`: The icon's colour, over the style's and the theme's.
- `Widget? badge`: Shown at the top end corner, such as a counter badge.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`Fluent2ButtonAppearance`: `secondary`, `primary`, `outline`, `subtle`, `transparent`

`Fluent2ButtonShape`: `rounded`, `circular`, `square`

`Fluent2ButtonSize`: `small`, `medium`, `large`

## Add a day

Press the plus to make a loan one day longer. The number below shows for how many days it is now.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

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
      Fluent2IconButton(
        Icon(Fluent2Icons.add),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```
