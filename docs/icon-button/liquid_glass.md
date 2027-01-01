# Icon button in Liquid Glass

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/liquid_glass.md) when the symbol alone could be misread.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/liquid_glass.md) for a whole set of tools.

Package: [`liquid_glass_design_ui`](https://pub.dev/packages/liquid_glass_design_ui), added with `flutter pub add liquid_glass_design_ui`. Setup, styles and palettes: [Liquid Glass](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/liquid_glass.md).

## Add a day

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

void main() => runApp(
  const GlassApp(
    home: Center(child: AddADay()),
  ),
);
```

## Parameters

- `icon`: Comes before the `child`.
- `semanticLabel`: What a screen reader calls it; the words on it when null.
- `onPressed`: What a tap, Enter or Space does.
- `onLongPress`: What a long press does.
- `diameter`: How large a round one is, at the usual size of text: 44 when null, or 36 where the parts have a Mac's sizes (`GlassDevice`); on a pane (`GlassButton.onGlass`) 36, or 28.
- `tint`: A colour to dye it in, for the one thing that matters most on a screen.
- `kind`: Regular or clear glass.
- `focusNode`: The focus node; null creates one.
- `autofocus`: Whether it takes the focus when it first appears.

API: [GlassButton.round](https://pub.dev/documentation/liquid_glass_design_ui/latest/liquid_glass_design_ui/GlassButton/GlassButton.round.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches it, and Enter or Space presses it.
- **Screen readers.** Give it a name: the name is read, never the icon.
- **Direction and type.** An icon that points along the text, such as Back, has to point the other way in right-to-left text. A plus or a bin stays as it is.
