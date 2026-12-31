# Icon button: `HyperIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`HyperButton`](button.md) when the symbol alone could be misread.
- [`HyperToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`HyperIconButton(…)`

- `required Widget icon`: The icon.
- `required String semanticLabel`: The name for a screen reader.
- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `bool? isSelected`: Whether it is on; null for a button that is never on or off.
- `bool loading = false`: Whether the action is still running; presses are then ignored.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: Its states, to read or to set.

`HyperIconButton.primary(…)`: A main button, in the accent colour. Without `isSelected`.

`HyperIconButton.plain(…)`: A button without a background until it is used.

## Its pieces

`HyperIcon(icon, …)`: Shows a `HyperIconData` in the size and colour of the `IconTheme`.

- `HyperIconData icon`: The icon.
- `double? size`: Its size; null takes that of the `IconTheme`.
- `Color? color`: Its colour; null takes that of the `IconTheme`.
- `double? weight`: The width of its lines, in the units of its box; null takes 1.75, or less where a component shows it large.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the text size; null takes the setting of the `IconTheme`, which is yes in HyperOS.

## Add a day

Press the plus to make a loan one day longer. The number below shows for how many days it is now.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
      HyperIconButton(
        icon: const HyperIcon(HyperIcons.add),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```
