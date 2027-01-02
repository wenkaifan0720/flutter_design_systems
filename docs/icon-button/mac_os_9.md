# Icon button in Mac OS 9

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/mac_os_9.md) when the symbol alone could be misread.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/mac_os_9.md) for a whole set of tools.

Package: [`mac_os_9_ui`](https://pub.dev/packages/mac_os_9_ui), added with `flutter pub add mac_os_9_ui`. Setup, styles and palettes: [Mac OS 9](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/mac_os_9.md).

## Add a day

```dart
import 'package:mac_os_9_ui/mac_os_9_ui.dart';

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
      MacOs9IconButton(
        icon: const MacOs9Icon(MacOs9Icons.add),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}

void main() => runApp(
  const MacOs9App(
    home: Center(child: AddADay()),
  ),
);
```

## Parameters

- `onPressed`: Called when it is pressed; null disables it.
- `icon`: The icon, 16 pixels wide and high.
- `semanticLabel`: The name for a screen reader.
- `isSelected`: As `MacOs9BevelButton.isSelected`.

API: [MacOs9IconButton](https://pub.dev/documentation/mac_os_9_ui/latest/mac_os_9_ui/MacOs9IconButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches it, and Enter or Space presses it.
- **Screen readers.** Give it a name: the name is read, never the icon.
- **Direction and type.** An icon that points along the text, such as Back, has to point the other way in right-to-left text. A plus or a bin stays as it is.
