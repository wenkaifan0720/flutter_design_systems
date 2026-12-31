# Icon button: `AntButton.icon`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`AntButton`](button.md) when the symbol alone could be misread.
- [`AntToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`AntButton.icon(…)`

- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `required Widget icon`: An icon beside the label.
- `required String semanticLabel`: What a screen reader reads instead of the text.
- `VoidCallback? onLongPress`: Called on a long press.
- `AntButtonType type = AntButtonType.standard`: The type.
- `bool danger = false`: Whether the action is destructive, such as deleting.
- `bool ghost = false`: Whether it has no background, such as on a picture or a coloured area.
- `AntButtonShape shape = AntButtonShape.standard`: The shape.
- `AntSize size = AntSize.middle`: The size.
- `bool loading = false`: Whether it shows a spinner and can't be pressed.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

## Its pieces

`AntIcon(icon, …)`: Shows an `AntIconData` in the size and colour of the `IconTheme`.

- `AntIconData icon`: The icon.
- `double? size`: The size; that of the `IconTheme` when null.
- `Color? color`: The colour; that of the `IconTheme` when null.
- `String? semanticLabel`: The name for a screen reader.
- `bool? applyTextScaling`: Whether it grows with the user's text size; when null, as in the `IconTheme`.

## Add a day

Press the plus to make a loan one day longer. The number below shows for how many days it is now.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      AntButton.icon(
        icon: const AntIcon(AntIcons.plusOutlined),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```
