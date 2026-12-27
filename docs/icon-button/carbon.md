# Icon button in IBM Carbon

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/carbon.md) when the symbol alone could be misread.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/carbon.md) for a whole set of tools.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Add a day

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      CarbonIconButton(
        icon: const Icon(CarbonIcons.add),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}

void main() => runApp(
  const CarbonApp(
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
- `style`: Overrides, over `CarbonThemeData.iconButtonStyle`, for its state (selected while held down): its fill (`RawStyle.backgroundColor`), a frame (`RawStyle.side`, else `RawStyle.sideColor`), its outline (square unless `RawStyle.shape`, `RawStyle.borderRadius` or `RawStyle.corners` give another), `RawStyle.shadows`, its overlay (`RawStyle.overlayColor`), the icon's colour (`RawStyle.iconColor`, else `RawStyle.foregroundColor`) and size (`RawStyle.iconSize`), its side (`RawStyle.minimumSize`'s shortest; `RawStyle.fixedSize`, `RawStyle.maximumSize`), its target (`RawStyle.tapTargetSize`, never under a finger's), its pointer (`RawStyle.mouseCursor`), its motion (`RawStyle.motion`) and the layers under and over it (`RawStyle.backgroundBuilder`, `RawStyle.foregroundBuilder`).

API: [CarbonIconButton](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonIconButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the plus and activate it with Enter or Space. You can press it again without leaving the control.
- **Screen readers.** The action is named “Add a day”. Read the text below it for the current loan period.
- **Direction and type.** The plus keeps its meaning in either direction. Its spoken name stays available even when the control shows just the icon.
