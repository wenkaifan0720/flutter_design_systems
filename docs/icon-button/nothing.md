# Icon button in Nothing OS

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/nothing.md) when the symbol alone could be misread.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/nothing.md) for a whole set of tools.

Package: [`nothing_ui`](https://pub.dev/packages/nothing_ui), added with `flutter pub add nothing_ui`. Setup, styles and palettes: [Nothing OS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/nothing.md).

## Add a day

```dart
import 'package:nothing_ui/nothing_ui.dart';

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
      NothingIconButton(
        icon: const NothingIcon(NothingIcons.add),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}

void main() => runApp(
  const NothingApp(
    home: Center(child: AddADay()),
  ),
);
```

## Parameters

- `icon`: The icon, usually a `NothingIcon`.
- `semanticLabel`: What the button does, for a screen reader.
- `onPressed`: Called when the button is pressed. Null disables it.
- `isSelected`: Whether a toggle is on. A toggle that is on is filled. Null makes it a plain button.
- `loading`: Whether the action is still running. Dots take the icon's place, and presses are ignored.

API: [NothingIconButton](https://pub.dev/documentation/nothing_ui/latest/nothing_ui/NothingIconButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the plus and activate it with Enter or Space. You can press it again without leaving the control.
- **Screen readers.** The action is named “Add a day”. Read the text below it for the current loan period.
- **Direction and type.** The plus keeps its meaning in either direction. Its spoken name stays available even when the control shows just the icon.
