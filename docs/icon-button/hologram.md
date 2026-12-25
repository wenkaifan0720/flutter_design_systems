# Icon button in Hologram

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/hologram.md) when the symbol alone could be misread.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/hologram.md) for a whole set of tools.

Package: [`hologram_ui`](https://pub.dev/packages/hologram_ui), added with `flutter pub add hologram_ui`. Setup, styles and palettes: [Hologram](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hologram.md).

## Add a day

```dart
import 'package:hologram_ui/hologram_ui.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';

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
      HologramIconButton(
        icon: const Icon(LucideIcons.plus),
        semanticLabel: 'Add a day',
        outlined: true,
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}

void main() => runApp(
  const HologramApp(
    home: Center(child: AddADay()),
  ),
);
```

## Parameters

- `icon`: The glyph.
- `semanticLabel`: What the button does, for a screen reader.
- `onPressed`: Called on a tap; null turns it off.
- `selected`: Whether a toggle is on; null when it is not a toggle.
- `outlined`: Whether it shows a control's edge at rest.
- `style`: Overrides, over `HologramThemeData.iconButtonStyle`.

API: [HologramIconButton](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramIconButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the plus and activate it with Enter or Space. You can press it again without leaving the control.
- **Screen readers.** The action is named “Add a day”. Read the text below it for the current loan period.
- **Direction and type.** The plus keeps its meaning in either direction. Its spoken name stays available even when the control shows just the icon.
