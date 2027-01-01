# Icon button: `GlassButton.round`

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [`GlassButton`](button.md) when the symbol alone could be misread.
- [`GlassToolbar`](toolbar.md) for a whole set of tools.

## How it is made

`GlassButton.round(…)`

- `required VoidCallback? onPressed`: What a tap, Enter or Space does.
- `VoidCallback? onLongPress`: What a long press does.
- `bool repeats = false`: Whether it does `onPressed` again and again while it is held, as SwiftUI's `buttonRepeatBehavior(.enabled)`: for steps through pages, frames or numbers.
- `double? diameter`: How large a round one is, at the usual size of text: 44 when null, or 36 where the parts have a Mac's sizes (`GlassDevice`); on a pane (`GlassButton.onGlass`) 36, or 28.
- `GlassKind kind = GlassKind.regular`: Regular or clear glass.
- `Brightness? brightness`: Light or dark glass; the platform's when null.
- `Color? tint`: A colour to dye it in, for the one thing that matters most on a screen.
- `Color? color`: The colour of what is on it, while it is on; when null it goes by the glass and the `tint`.
- `bool shown = true`: Whether it is there: see `Glass.shown`.
- `Key? from`: The glass it comes out of and goes back into, by its key: see `Glass.from`.
- `Object? union`: The glass it is drawn as one with in its `GlassGroup`: see `Glass.union`.
- `FocusNode? focusNode`: The focus node; null creates one.
- `bool autofocus = false`: Whether it takes the focus when it first appears.
- `bool isDefaultAction = false`: Whether Return presses it wherever the keyboard is in the `GlassSheet` or `GlassPopover` it lies in, as the default button on a Mac and on an iPad with a keyboard.
- `required String? semanticLabel`: What a screen reader calls it; the words on it when null.
- `bool? expanded`: Whether what it opens is open, for a screen reader (a button that shows more); null leaves it out.
- `required Widget icon`: Comes before the `child`.

Has to be true: `!repeats || onLongPress == null`.

## Add a day

Press the plus to make a loan one day longer. The number below shows for how many days it is now.

```dart
import 'package:cupertino_ui/cupertino_ui.dart' show CupertinoIcons;
import 'package:flutter/widgets.dart';
import 'package:liquid_glass_design_ui/liquid_glass_design_ui.dart';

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
      GlassButton.round(
        icon: const Icon(CupertinoIcons.add),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}
```
