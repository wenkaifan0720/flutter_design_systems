# Icon button in Cupertino (Flutter)

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/cupertino.md) when the symbol alone could be misread.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/cupertino.md) for a whole set of tools.

Package: [`cupertino_ui`](https://pub.dev/packages/cupertino_ui), added with `flutter pub add cupertino_ui`. Setup, styles and palettes: [Cupertino (Flutter)](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/cupertino.md).

## Add a day

```dart
import 'package:cupertino_ui/cupertino_ui.dart';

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
      CupertinoButton(
        onPressed: () => setState(() => days++),
        child: const Icon(
          CupertinoIcons.add_circled,
          size: 32,
          semanticLabel: 'Add a day',
        ),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}

void main() => runApp(
  const CupertinoApp(
    home: CupertinoPageScaffold(child: Center(child: AddADay())),
  ),
);
```

## Parameters

- `child`: The icon, an Icon with a semanticLabel for its name.
- `onPressed`: Called on a tap; null disables the button.
- `padding`: The space around the icon.
- `minimumSize`: The smallest tap target.
- `pressedOpacity`: How faint the icon turns while pressed.

API: [CupertinoButton](https://pub.dev/documentation/cupertino_ui/latest/cupertino_ui/CupertinoButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab reaches it, and Enter or Space presses it.
- **Screen readers.** Give it a name: the name is read, never the icon.
- **Direction and type.** An icon that points along the text, such as Back, has to point the other way in right-to-left text. A plus or a bin stays as it is.
