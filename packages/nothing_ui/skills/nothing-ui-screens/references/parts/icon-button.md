# Icon button: `NothingIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`NothingButton`](button.md) when the symbol alone could be misread.
- [`NothingToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`NothingIconButton(…)`

- `required Widget icon`: The icon.
- `required String semanticLabel`: The name for a screen reader.
- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `bool? isSelected`: Whether it is on; null for a button that is never on or off.
- `bool loading = false`: Whether the action is still running; presses are then ignored.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: Its states, to read or to set.

`NothingIconButton.primary(…)`: A main button, which is filled. Without `isSelected`.

`NothingIconButton.accent(…)`: A button in the accent colour, for the one thing that matters most. Without `isSelected`.

`NothingIconButton.plain(…)`: A button without a background until it is used.

Used with it: [`NothingIcon`](icons-and-pictures.md).

## Add a day

Press the plus to make a loan one day longer. The number below shows for how many days it is now.

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
      NothingIconButton(
        icon: const NothingIcon(NothingIcons.add),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```
