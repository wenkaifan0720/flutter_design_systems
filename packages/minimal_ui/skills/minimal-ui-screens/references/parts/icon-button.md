# Icon button: `MinimalIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`MinimalButton`](button.md) when the symbol alone could be misread.
- [`MinimalToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`MinimalIconButton(icon, …)`

- `Widget icon`: The icon.
- `VoidCallback? onPressed`: Called when pressed; null disables the button.
- `MinimalIconButtonVariant? variant`: How it looks.
- `String? semanticLabel`: What the button does, as its name for a screen reader.
- `MinimalButtonSize size = MinimalButtonSize.medium`: Its width and height.
- `bool? selected`: Whether a button that switches something is on; null when it isn't one.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Its pieces

`MinimalButtonSize`: `small`, `medium`, `large`

`MinimalIconButtonVariant`: `outline`, `ghost`, `secondary`, `primary`

## Add a day

Press the plus to make a loan one day longer. The number below shows for how many days it is now.

```dart
import 'package:lucide_icons_flutter/lucide_icons.dart';
import 'package:minimal_ui/minimal_ui.dart';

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
      MinimalIconButton(
        Icon(LucideIcons.plus),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```
