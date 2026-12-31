# Icon button: `WeIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`WeButton`](button.md) when the symbol alone could be misread.
- [`WeToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`WeIconButton(…)`

- `required Widget icon`: The icon.
- `required String semanticLabel`: The name for a screen reader.
- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `bool? isSelected`: Whether it is on, for a button that is on or off; null for another one.
- `bool loading = false`: Whether it is busy: it shows a spinner, and a press does nothing.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

`WeIconButton.filled(…)`: A button with a grey background.

`WeIconButton.primary(…)`: A green button, for the main button of a page. Without `isSelected`.

Used with it: [`WeIcon`](page.md).

## Add a day

Press the plus to make a loan one day longer. The number below shows for how many days it is now.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      WeIconButton(
        icon: const WeIcon(WeIcons.add),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```
