# Icon button: `ClayIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`ClayButton`](button.md) when the symbol alone could be misread.
- [`ClayButtonGroup`](toolbar.md) for a whole set of tools.

## How it is made

`ClayIconButton(…)`

- `required VoidCallback? onPressed`: Called when it is pressed; null disables it.
- `required Widget icon`: The icon.
- `required String tooltip`: What the button does, shown in a `ClayTooltip`.
- `bool? isSelected`: Whether it is on; null for a button that isn't switched on and off.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

`ClayIconButton.filled(…)`: A round button in the accent colour, for the one main action on a screen. Without `isSelected`.

`ClayIconButton.plain(…)`: An icon without a surface, for a bar or beside a field.

## Add a day

Press the plus to make a loan one day longer. The number below shows for how many days it is now.

```dart
import 'package:clay_ui/clay_ui.dart';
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
      ClayIconButton(
        icon: const Icon(LucideIcons.plus),
        tooltip: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```
