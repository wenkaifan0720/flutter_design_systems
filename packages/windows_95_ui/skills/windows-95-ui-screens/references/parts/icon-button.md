# Icon button: `Win95IconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`Win95Button`](button.md) when the symbol alone could be misread.
- [`Win95Toolbar`](toolbar.md) for a whole set of tools.

## How it is made

`Win95IconButton(…)`

- `required VoidCallback? onPressed`: Called when it is pressed; null disables it.
- `required Widget icon`: The icon, 16 pixels wide and high.
- `required String semanticLabel`: The name for a screen reader.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

Used with it: [`Win95Icon`](page.md).

## Add a day

Press the plus to make a loan one day longer. The number below shows for how many days it is now.

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
      Win95IconButton(
        icon: const Win95Icon(Win95Icons.add),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```
