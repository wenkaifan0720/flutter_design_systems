# Icon button: `PixelIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`PixelButton`](button.md) when the symbol alone could be misread.
- [`PixelToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`PixelIconButton(…)`

- `required Widget icon`: The icon, usually a `PixelIcon`.
- `required String semanticLabel`: The name for a screen reader.
- `required VoidCallback? onPressed`: Called when pressed; null disables it.
- `bool? isSelected`: Whether it is on, for a button that switches something on and off; null for any other.
- `bool flat = false`: Whether it has no surface of its own until the pointer is on it or it is pressed, such as in a bar.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `WidgetStatesController? statesController`: The states it shows; null creates a controller.

Used with it: [`PixelGapY`](page.md), [`PixelIcon`](drawn-in-pixels.md), [`PixelText`](drawn-in-pixels.md).

## Add a day

Press the plus to make a loan one day longer. The number below shows for how many days it is now.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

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
      PixelIconButton(
        icon: const PixelIcon(PixelIcons.add),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const PixelGapY(6),
      PixelText('Loan period: $days days'),
    ],
  );
}
```
