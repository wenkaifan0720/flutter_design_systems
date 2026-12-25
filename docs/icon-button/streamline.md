# Icon button in Streamline

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/streamline.md) when the symbol alone could be misread.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/streamline.md) for a whole set of tools.

Package: [`streamline_ui`](https://pub.dev/packages/streamline_ui), added with `flutter pub add streamline_ui`. Setup, styles and palettes: [Streamline](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/streamline.md).

## Add a day

```dart
import 'package:streamline_ui/streamline_ui.dart';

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
      StreamlineIconButton(
        icon: const StreamlineIcon(StreamlineIcons.plus),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}

void main() => runApp(
  const StreamlineApp(
    home: Center(child: AddADay()),
  ),
);
```

## Parameters

- `icon`: The glyph: usually a `StreamlineIcon`.
- `semanticLabel`: What the key does, for a screen reader.
- `onPressed`: Called when the key is pressed; null turns it off.
- `primary`: Whether it is a catalin key in the accent.
- `flat`: Whether it shows no key at rest, as a bar's quiet action.
- `small`: The compact size.

API: [StreamlineIconButton](https://pub.dev/documentation/streamline_ui/latest/streamline_ui/StreamlineIconButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the plus and activate it with Enter or Space. You can press it again without leaving the control.
- **Screen readers.** The action is named “Add a day”. Read the text below it for the current loan period.
- **Direction and type.** The plus keeps its meaning in either direction. Its spoken name stays available even when the control shows just the icon.
