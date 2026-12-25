# Icon button in Sketch

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/sketch.md) when the symbol alone could be misread.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/sketch.md) for a whole set of tools.

Package: [`sketch_ui`](https://pub.dev/packages/sketch_ui), added with `flutter pub add sketch_ui`. Setup, styles and palettes: [Sketch](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/sketch.md).

## Add a day

```dart
import 'package:sketch_ui/sketch_ui.dart';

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
      SketchIconButton(
        icon: const SketchIcon(SketchIcons.plus),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}

void main() => runApp(
  const SketchApp(
    home: Center(child: AddADay()),
  ),
);
```

## Parameters

- `icon`: The icon.
- `semanticLabel`: What a screen reader calls it.
- `onPressed`: Called on a press; null turns it off.
- `selected`: Whether it is held down (a toggle), or null when it is not a toggle.
- `focusNode`: Its focus node.
- `style`: Overrides, over `SketchThemeData.iconButtonStyle`: `RawStyle.foregroundColor` the icon's colour, `RawStyle.minimumSize` its side, `RawStyle.iconSize`.

API: [SketchIconButton](https://pub.dev/documentation/sketch_ui/latest/sketch_ui/SketchIconButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the plus and activate it with Enter or Space. You can press it again without leaving the control.
- **Screen readers.** The action is named “Add a day”. Read the text below it for the current loan period.
- **Direction and type.** The plus keeps its meaning in either direction. Its spoken name stays available even when the control shows just the icon.
