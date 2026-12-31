# Icon button: `PolariscopeIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`PolariscopeButton`](button.md) when the symbol alone could be misread.
- [`PolariscopeToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`PolariscopeIconButton(…)`

- `required Widget icon`: The icon.
- `required String semanticLabel`: The name for a screen reader.
- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `bool? selected`: Whether a button that switches something is on; null when it isn't one.
- `bool small = false`: Whether it is 32 across in place of 40.
- `bool flat = false`: Whether it has no edge, such as in a toolbar.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.

Used with it: [`PolariscopeIcon`](plastic.md).

## Add a day

Press the plus to make a loan one day longer. The number below shows for how many days it is now.

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopeIconButton(
        icon: const PolariscopeIcon(PolariscopeIcons.plus),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```
