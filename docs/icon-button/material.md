# Icon button in Material (Flutter)

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/material.md) when the symbol alone could be misread.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/material.md) for a whole set of tools.

Package: [`material_ui`](https://pub.dev/packages/material_ui), added with `flutter pub add material_ui`. Setup, styles and palettes: [Material (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/material.md).

## Add a day

```dart
import 'package:material_ui/material_ui.dart';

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
      IconButton.filledTonal(
        tooltip: 'Add a day',
        icon: const Icon(Icons.add),
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}

void main() => runApp(
  const MaterialApp(
    home: Scaffold(body: Center(child: AddADay())),
  ),
);
```

## Parameters

- `icon`: The icon, usually an Icon.
- `onPressed`: Called on a tap; null disables the button.
- `tooltip`: The hint shown on a long press or hover, and the accessible name.
- `isSelected`: Whether a toggle button is on; shows selectedIcon when it is.
- `style`: This button's own ButtonStyle, over the theme's IconButtonThemeData.

API: [IconButton](https://pub.dev/documentation/material_ui/latest/material_ui/IconButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the plus and activate it with Enter or Space. You can press it again without leaving the control.
- **Screen readers.** The action is named “Add a day”. Read the text below it for the current loan period.
- **Direction and type.** The plus keeps its meaning in either direction. Its spoken name stays available even when the control shows just the icon.
