# Icon button: `StreamlineIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`StreamlineButton`](button.md) when the symbol alone could be misread.
- [`StreamlineToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`StreamlineIconButton(…)`

- `required Widget icon`: The icon, usually a `StreamlineIcon`.
- `required VoidCallback? onPressed`: Called when pressed; null disables the button.
- `String? semanticLabel`: The name for a screen reader.
- `VoidCallback? onLongPress`: Called on a long press.
- `bool primary = false`: Whether it has the accent colour.
- `bool flat = false`: Whether it has no surface of its own.
- `bool small = false`: Whether it is 36 instead of 44 across.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: The button's states, to read or to set.

Used with it: [`StreamlineIcon`](instruments.md).

## Add a day

Press the plus to make a loan one day longer. The number below shows for how many days it is now.

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlineIconButton(
        icon: const StreamlineIcon(StreamlineIcons.plus),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```
