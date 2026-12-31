# Icon button: `LedgerIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`LedgerButton`](button.md) when the symbol alone could be misread.
- [`LedgerToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`LedgerIconButton(icon, …)`

- `Widget icon`: Its icon.
- `required String semanticLabel`: What the button does, as its name for a screen reader.
- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `LedgerIconButtonSize size = LedgerIconButtonSize.medium`: Its size.
- `bool showBadge = false`: Whether it has a green dot, for something new.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `AlignmentDirectional tapAlignment = AlignmentDirectional.center`: Where the button is in the area that can be pressed, when that is larger.
- `bool? selected`: Whether a button that switches something is on; null when it isn't one.

`LedgerIconButton.outlined(…)`: A button with a border.

## Its pieces

`LedgerIconButtonSize`: `small`, `medium`, `large`

## Add a day

Press the plus to make a loan one day longer. The number below shows for how many days it is now.

```dart
import 'package:ledger_ui/ledger_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
      LedgerIconButton(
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
