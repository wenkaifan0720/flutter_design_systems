# Icon button: `HologramIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`HologramButton`](button.md) when the symbol alone could be misread.
- [`HologramToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`HologramIconButton(…)`

- `required Widget icon`: The icon.
- `required String semanticLabel`: The name for a screen reader.
- `required VoidCallback? onPressed`: Called on a tap; null disables the button.
- `bool? selected`: Whether it is on, for a button that switches something; null for all others.
- `bool outlined = false`: Whether it always shows a border.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Add a day

Press the plus to make a loan one day longer. The number below shows for how many days it is now.

```dart
import 'package:hologram_ui/hologram_ui.dart';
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
      HologramIconButton(
        icon: const Icon(LucideIcons.plus),
        semanticLabel: 'Add a day',
        outlined: true,
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```
