# Icon button in Windows 95

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/windows_95.md) when the symbol alone could be misread.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/windows_95.md) for a whole set of tools.

Package: [`windows_95_ui`](https://pub.dev/packages/windows_95_ui), added with `flutter pub add windows_95_ui`. Setup, styles and palettes: [Windows 95](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/windows_95.md).

## Add a day

```dart
import 'package:windows_95_ui/windows_95_ui.dart';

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
      Win95IconButton(
        icon: const Win95Icon(Win95Icons.add),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}

void main() => runApp(
  const Win95App(
    home: Center(child: AddADay()),
  ),
);
```

## Parameters

- `onPressed`: Called when it is pressed; null disables it.
- `icon`: The icon, 16 pixels wide and high.
- `semanticLabel`: The name for a screen reader.

API: [Win95IconButton](https://pub.dev/documentation/windows_95_ui/latest/windows_95_ui/Win95IconButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches it, and Enter or Space presses it.
- **Screen readers.** Give it a name: the name is read, never the icon.
- **Direction and type.** An icon that points along the text, such as Back, has to point the other way in right-to-left text. A plus or a bin stays as it is.
