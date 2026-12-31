# Icon button: `BrutalIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`BrutalButton`](button.md) when the symbol alone could be misread.
- [`BrutalButtonGroup`](toolbar.md) for a whole set of tools.

## How it is made

`BrutalIconButton(…)`

- `required VoidCallback? onPressed`: Called when it is pressed; null disables the button.
- `required Widget icon`: The icon.
- `required String tooltip`: Its name, shown in a `BrutalTooltip` and read by a screen reader.
- `bool? isSelected`: Whether it is on; its colours are then the other way round.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

`BrutalIconButton.plain(…)`: An icon button without a border or a shadow.

## Add a day

Press the plus to make a loan one day longer. The number below shows for how many days it is now.

```dart
import 'package:brutal_ui/brutal_ui.dart';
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
      BrutalIconButton(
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
