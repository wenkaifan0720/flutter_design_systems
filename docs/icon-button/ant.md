# Icon button in Ant Design

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/ant.md) when the symbol alone could be misread.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/ant.md) for a whole set of tools.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Add a day

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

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
      AntButton.icon(
        icon: const AntIcon(AntIcons.plusOutlined),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}

void main() => runApp(
  const AntApp(
    home: Center(child: AddADay()),
  ),
);
```

## Parameters

- `icon`: An icon beside them.
- `semanticLabel`: What a screen reader says in place of the words.
- `onPressed`: Called on a press; null turns the button off.
- `type`: How much it stands out.
- `shape`: Its outline.
- `size`: How large it is.
- `danger`: Whether it destroys something.
- `loading`: Whether its work goes on.

API: [AntButton.icon](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntButton/icon.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the plus and activate it with Enter or Space. You can press it again without leaving the control.
- **Screen readers.** The action is named “Add a day”. Read the text below it for the current loan period.
- **Direction and type.** The plus keeps its meaning in either direction. Its spoken name stays available even when the control shows just the icon.
