# Icon button: `FrostedIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`FrostedButton`](button.md) when the symbol alone could be misread.
- [`FrostedButtonGroup`](toolbar.md) for a whole set of tools.

## How it is made

`FrostedIconButton(icon, …)`

- `Widget icon`: Plus symbol for extending the loan.
- `required String semanticLabel`: Accessible name for the icon-only action.
- `VoidCallback? onPressed`: Adds one day to the current loan period.
- `bool? selected`: Whether a toggle is on; null for a plain act.
- `FrostedIconButtonSize size = FrostedIconButtonSize.regular`: How large the disc stands.
- `bool badge = false`: Whether the dot of something unread stands at its top right (the bell with unread notifications).
- `FocusNode? focusNode`
- `bool autofocus = false`

## Its pieces

`FrostedIconButtonSize`: `regular`, `small`, `large`

## Add a day

Activate the plus to extend a loan by one day. The number below it shows the new loan period.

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
