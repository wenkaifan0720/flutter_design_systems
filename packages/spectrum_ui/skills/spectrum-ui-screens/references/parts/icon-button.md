# Icon button: `SpectrumActionButton.icon`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`SpectrumButton`](button.md) when the symbol alone could be misread.
- [`SpectrumToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`SpectrumActionButton.icon(…)`

- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `required Widget icon`: An icon before the label.
- `required String semanticLabel`: The name for a screen reader; the label when null.
- `VoidCallback? onLongPress`: Called on a long press.
- `bool? quiet`: Whether it has a background only on hover; when null, as in its group, or false without one.
- `SpectrumSize? size`: The size; when null, that of its group, or medium without one.
- `SpectrumStaticColor? staticColor`: White or black, for a button on a picture or a coloured background; when null, as in its group.
- `bool pending = false`: Whether the action is still running; presses are then ignored.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

Used with it: [`SpectrumIcon`](page.md).

## Add a day

Press the plus to make a loan one day longer. The number below shows for how many days it is now.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
      SpectrumActionButton.icon(
        icon: const SpectrumIcon(SpectrumIcons.add),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```
