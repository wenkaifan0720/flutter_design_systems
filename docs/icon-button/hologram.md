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

- `icon`: The icon.
- `semanticLabel`: The name for a screen reader.
- `onPressed`: Called on a tap; null disables the button.
- `selected`: Whether it is on, for a button that switches something; null for all others.
- `outlined`: Whether it always shows a border.
- `style`: Its style, over `HologramThemeData.iconButtonStyle`.

API: [HologramIconButton](https://pub.dev/documentation/hologram_ui/latest/hologram_ui/HologramIconButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches it, and Enter or Space presses it.
- **Screen readers.** Give it a name: the name is read, never the icon.
- **Direction and type.** An icon that points along the text, such as Back, has to point the other way in right-to-left text. A plus or a bin stays as it is.
