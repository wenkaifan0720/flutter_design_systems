# Icon button in Backlit

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/backlit.md) when the symbol alone could be misread.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/backlit.md) for a whole set of tools.

Package: [`backlit_ui`](https://pub.dev/packages/backlit_ui), added with `flutter pub add backlit_ui`. Setup, styles and palettes: [Backlit](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/backlit.md).

## Add a day

`BacklitIconButton.primary` glows; `BacklitIconButton.plain` shows no panel at rest.

```dart
import 'package:backlit_ui/backlit_ui.dart';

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
      BacklitIconButton(
        icon: const BacklitIcon(BacklitIcons.add),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}

void main() => runApp(
  const BacklitApp(
    home: Center(child: AddADay()),
  ),
);
```

## Parameters

- `icon`: The icon: usually a `BacklitIcon`.
- `semanticLabel`: What it does, for a screen reader.
- `onPressed`: Called when it is pressed; null turns it off.
- `isSelected`: Whether a toggle is on: it glows. Null when it is no toggle.
- `loading`: Whether work goes on: a light runs round its edge, and it takes no press.

API: [BacklitIconButton](https://pub.dev/documentation/backlit_ui/latest/backlit_ui/BacklitIconButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the plus and activate it with Enter or Space. You can press it again without leaving the control.
- **Screen readers.** The action is named “Add a day”. Read the text below it for the current loan period.
- **Direction and type.** The plus keeps its meaning in either direction. Its spoken name stays available even when the control shows just the icon.
