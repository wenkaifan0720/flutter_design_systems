# Icon button in Cyberdeck

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/cyberdeck.md) when the symbol alone could be misread.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/cyberdeck.md) for a whole set of tools.

Package: [`cyberdeck_ui`](https://pub.dev/packages/cyberdeck_ui), added with `flutter pub add cyberdeck_ui`. Setup, styles and palettes: [Cyberdeck](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cyberdeck.md).

## Add a day

```dart
import 'package:cyberdeck_ui/cyberdeck_ui.dart';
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
      CyberdeckIconButton(
        icon: const Icon(LucideIcons.plus),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}

void main() => runApp(
  const CyberdeckApp(
    home: Center(child: AddADay()),
  ),
);
```

## Parameters

- `icon`: The icon.
- `semanticLabel`: What the button does, for a screen reader.
- `onPressed`: Called when it is pressed; null turns it off.
- `isSelected`: Whether it is latched on; null for a button that does not latch.
- `outlined`: Whether it is outlined in the line colour, as `CyberdeckButton` is.
- `style`: Overrides for this button, over `CyberdeckThemeData.iconButtonStyle`.
- `focusNode`: The button's focus node.
- `autofocus`: Whether it takes focus when it first appears.

API: [CyberdeckIconButton](https://pub.dev/documentation/cyberdeck_ui/latest/cyberdeck_ui/CyberdeckIconButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the plus and activate it with Enter or Space. You can press it again without leaving the control.
- **Screen readers.** The action is named “Add a day”. Read the text below it for the current loan period.
- **Direction and type.** The plus keeps its meaning in either direction. Its spoken name stays available even when the control shows just the icon.
