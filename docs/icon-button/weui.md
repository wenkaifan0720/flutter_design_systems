# Icon button in WeUI

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/weui.md) when the symbol alone could be misread.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/weui.md) for a whole set of tools.

Package: [`we_design_ui`](https://pub.dev/packages/we_design_ui), added with `flutter pub add we_design_ui`. Setup, styles and palettes: [WeUI](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/weui.md).

## Add a day

`WeIconButton.filled` stands on grey, `WeIconButton.primary` on green.

```dart
import 'package:we_design_ui/we_design_ui.dart';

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
      WeIconButton(
        icon: const WeIcon(WeIcons.add),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}

void main() => runApp(
  const WeApp(
    home: Center(child: AddADay()),
  ),
);
```

## Parameters

- `icon`: The icon.
- `semanticLabel`: What it does, for a screen reader.
- `onPressed`: Called on a press; null turns it off.
- `isSelected`: Whether it is on, for one that toggles; null for one that acts.
- `loading`: Whether its work goes on.

API: [WeIconButton](https://pub.dev/documentation/we_design_ui/latest/we_design_ui/WeIconButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the plus and activate it with Enter or Space. You can press it again without leaving the control.
- **Screen readers.** The action is named “Add a day”. Read the text below it for the current loan period.
- **Direction and type.** The plus keeps its meaning in either direction. Its spoken name stays available even when the control shows just the icon.
