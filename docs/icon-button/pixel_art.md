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

- `icon`: The glyph: usually a `PixelIcon`.
- `onPressed`: Called when the key is pressed; null turns it off.
- `semanticLabel`: What the key does, for a screen reader.
- `isSelected`: Whether a toggle is on: the key stays latched half down. Null when it is no toggle.
- `flat`: Whether it shows no key at rest, as a bar's quiet action.

API: [PixelIconButton](https://pub.dev/documentation/pixel_art_ui/latest/pixel_art_ui/PixelIconButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the plus and activate it with Enter or Space. You can press it again without leaving the control.
- **Screen readers.** The action is named “Add a day”. Read the text below it for the current loan period.
- **Direction and type.** The plus keeps its meaning in either direction. Its spoken name stays available even when the control shows just the icon.
