# Icon button: `FrostedIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`FrostedButton`](button.md) when the symbol alone could be misread.
- [`FrostedButtonGroup`](toolbar.md) for a whole set of tools.

## How it is made

`FrostedIconButton(icon, …)`

- `Widget icon`: The icon.
- `required String semanticLabel`: Its name for a screen reader.
- `VoidCallback? onPressed`: Called when it is pressed; null disables it.
- `bool? selected`: Whether it is on; null for a button that can't be.
- `FrostedIconButtonSize size = FrostedIconButtonSize.regular`: Its size.
- `bool badge = false`: Whether it has the dot for something unread.
- `FocusNode? focusNode`: The focus node; null uses its own.
- `bool autofocus = false`: Whether it gets the focus when it first appears.

## Its pieces

`FrostedIconButtonSize`: `regular`, `small`, `large`

## Add a day

Press the plus to make a loan one day longer. The number below shows for how many days it is now.

```dart
import 'package:frosted_ui/frosted_ui.dart';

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
      FrostedIconButton(
        Icon(FrostedGlyphs.add),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```
