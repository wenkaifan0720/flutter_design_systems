# Icon button in One UI

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/one_ui.md) when the symbol alone could be misread.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/one_ui.md) for a whole set of tools.

Package: [`one_design_ui`](https://pub.dev/packages/one_design_ui), added with `flutter pub add one_design_ui`. Setup, styles and palettes: [One UI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/one_ui.md).

## Add a day

```dart
import 'package:one_design_ui/one_design_ui.dart';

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
      OneIconButton(
        icon: const OneIcon(OneIcons.add),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}

void main() => runApp(
  const OneApp(
    home: Center(child: AddADay()),
  ),
);
```

## Parameters

- `icon`: The icon, usually an `OneIcon`.
- `semanticLabel`: What the button does, for a screen reader.
- `onPressed`: Called when the button is pressed. Null disables it.
- `isSelected`: Whether a toggle is on. A toggle that is on has the accent. Null makes it a plain button.

API: [OneIconButton](https://pub.dev/documentation/one_design_ui/latest/one_design_ui/OneIconButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the plus and activate it with Enter or Space. You can press it again without leaving the control.
- **Screen readers.** The action is named “Add a day”. Read the text below it for the current loan period.
- **Direction and type.** The plus keeps its meaning in either direction. Its spoken name stays available even when the control shows just the icon.
