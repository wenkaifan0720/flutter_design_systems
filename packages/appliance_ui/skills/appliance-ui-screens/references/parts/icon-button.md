# Icon button: `ApplianceIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`ApplianceButton`](button.md) when the symbol alone could be misread.
- [`ApplianceToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`ApplianceIconButton(…)`

- `required Widget icon`: The icon.
- `required String semanticLabel`: What it does, for a screen reader.
- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `bool? selected`: Whether it stays down; null for a button that can't.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

## Add a day

Press the plus to make a loan one day longer. The number below shows for how many days it is now.

```dart
import 'package:appliance_ui/appliance_ui.dart';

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
      ApplianceIconButton(
        icon: const Icon(LucideIcons.plus),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```
