# Icon button in Pixel

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/pixel_art.md) when the symbol alone could be misread.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/pixel_art.md) for a whole set of tools.

Package: [`pixel_art_ui`](https://pub.dev/packages/pixel_art_ui), added with `flutter pub add pixel_art_ui`. Setup, styles and palettes: [Pixel](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/pixel_art.md).

## Add a day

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

void main() => runApp(
  const PixelApp(
    home: Center(child: AddADay()),
  ),
);
```

## Parameters

- `icon`: The icon, usually a `PixelIcon`.
- `onPressed`: Called when pressed; null disables it.
- `semanticLabel`: The name for a screen reader.
- `isSelected`: Whether it is on, for a button that switches something on and off; null for any other.
- `flat`: Whether it has no surface of its own until the pointer is on it or it is pressed, such as in a bar.

API: [PixelIconButton](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelIconButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches it, and Enter or Space presses it.
- **Screen readers.** Give it a name: the name is read, never the icon.
- **Direction and type.** An icon that points along the text, such as Back, has to point the other way in right-to-left text. A plus or a bin stays as it is.
