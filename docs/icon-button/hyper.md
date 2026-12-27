# Icon button in HyperOS

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/hyper.md) when the symbol alone could be misread.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/hyper.md) for a whole set of tools.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Add a day

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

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
      HyperIconButton(
        icon: const HyperIcon(HyperIcons.add),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: AddADay()),
  ),
);
```

## Parameters

- `icon`: The icon, usually a `HyperIcon`.
- `semanticLabel`: What the button does, for a screen reader.
- `onPressed`: Called when the button is pressed. Null disables it.
- `isSelected`: Whether a toggle is on. A toggle that is on has the accent. Null makes it a plain button.
- `style`: The levers for this button: `accent` colours it when it is selected, `corners` is how round it is, and `press` how dark it gets under a finger.

API: [HyperIconButton](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperIconButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the plus and activate it with Enter or Space. You can press it again without leaving the control.
- **Screen readers.** The action is named “Add a day”. Read the text below it for the current loan period.
- **Direction and type.** The plus keeps its meaning in either direction. Its spoken name stays available even when the control shows just the icon.
