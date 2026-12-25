# Icon button in Polariscope

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/polariscope.md) when the symbol alone could be misread.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/polariscope.md) for a whole set of tools.

Package: [`polariscope_ui`](https://pub.dev/packages/polariscope_ui), added with `flutter pub add polariscope_ui`. Setup, styles and palettes: [Polariscope](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/polariscope.md).

## Add a day

```dart
import 'package:polariscope_ui/polariscope_ui.dart';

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
      PolariscopeIconButton(
        icon: const PolariscopeIcon(PolariscopeIcons.plus),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}

void main() => runApp(
  const PolariscopeApp(
    home: Center(child: AddADay()),
  ),
);
```

## Parameters

- `icon`: The glyph: usually a `PolariscopeIcon`.
- `semanticLabel`: What the key does, for a screen reader.
- `onPressed`: Called when the key is pressed; null turns it off.
- `selected`: Whether a toggle is on: its face is printed. Null when it is no toggle.
- `flat`: Whether it shows no key at rest, as a bar's quiet action.
- `small`: The compact size.

API: [PolariscopeIconButton](https://pub.dev/documentation/polariscope_ui/latest/polariscope_ui/PolariscopeIconButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the plus and activate it with Enter or Space. You can press it again without leaving the control.
- **Screen readers.** The action is named “Add a day”. Read the text below it for the current loan period.
- **Direction and type.** The plus keeps its meaning in either direction. Its spoken name stays available even when the control shows just the icon.
