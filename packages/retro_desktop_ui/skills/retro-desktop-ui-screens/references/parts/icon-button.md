# Icon button: `RetroDesktopIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`RetroDesktopButton`](button.md) when the symbol alone could be misread.
- [`RetroDesktopToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`RetroDesktopIconButton(icon, …)`

- `Widget? icon`: The icon; null shows the `triangle`.
- `required String semanticLabel`: The name for a screen reader.
- `VoidCallback? onPressed`: Called when pressed; null disables it.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool? selected`: Whether it is on; null for a button that can't be.
- `String? badgeLabel`: A number or a state that a screen reader adds to the name.
- `RetroDesktopButtonSize size = RetroDesktopButtonSize.medium`: Its size.

`RetroDesktopIconButton.triangle(…)`: A button with a triangle that points to `triangle`. Also takes `AxisDirection triangle`. Without `icon`.

## Its pieces

`RetroDesktopButtonSize`: `small`, `medium`, `large`

Used with it: [`RetroDesktopSurface`](page.md).

## Add a day

Press the plus to make a loan one day longer. The number below shows for how many days it is now.

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class AddADay extends StatefulWidget {
  const AddADay({super.key});

  @override
  State<AddADay> createState() => _AddADayState();
}

class _AddADayState extends State<AddADay> {
  int days = 7;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RetroDesktopIconButton(
          Icon(RetroDesktopGlyphs.plus),
          semanticLabel: 'Add a day',
          onPressed: () => setState(() => days++),
        ),
        const SizedBox(height: 12),
        Text('Loan period: $days days'),
      ],
    ),
  );
}
```
