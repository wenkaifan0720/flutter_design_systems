# Icon button: `ComicIconButton`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`ComicButton`](button.md) when the symbol alone could be misread.
- [`ComicButtonGroup`](toolbar.md) for a whole set of tools.

## How it is made

`ComicIconButton(icon, …)`

- `Widget icon`: The icon.
- `required String semanticLabel`: The name for a screen reader.
- `VoidCallback? onPressed`: Called when pressed; null disables it.
- `double size = 40`: Its width and height.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool isSelected = false`: Whether it is on, for a button that switches something on and off.
- `int? badge`: A number at its corner; one above 99 is shown as "99+".
- `String? badgeLabel`: What a screen reader reads for the `badge` or the `dot`.
- `bool dot = false`: Whether it has a dot at its corner, such as for something new.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `AlignmentGeometry targetAlignment = AlignmentDirectional.center`: Where the button is in its tap target, when that is larger; in the middle by default.

## Add a day

Press the plus to make a loan one day longer. The number below shows for how many days it is now.

```dart
import 'package:comic_ui/comic_ui.dart';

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
      ComicIconButton(
        Icon(ComicGlyphs.plus),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```
