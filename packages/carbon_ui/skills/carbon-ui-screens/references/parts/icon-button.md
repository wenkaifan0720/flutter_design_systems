# Icon button: `CarbonIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`CarbonButton`](button.md) when the symbol alone could be misread.
- [`CarbonToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`CarbonIconButton(…)`

- `required Widget icon`: The icon.
- `required String semanticLabel`: What the button does, as its name for a screen reader.
- `required VoidCallback? onPressed`: Called when pressed; null disables the button.
- `bool? selected`: Whether a button that switches something is on; null when it isn't one.
- `FocusNode? focusNode`: The focus node; null creates one.

## Add a day

Press the plus to make a loan one day longer. The number below shows for how many days it is now.

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      CarbonIconButton(
        icon: const Icon(CarbonIcons.add),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```
