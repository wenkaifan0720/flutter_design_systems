# Icon button: `FrostedIconButton`

An icon button puts a familiar action in a toolbar or beside an item. Choose a symbol people recognise and give it a name that describes the action.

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
