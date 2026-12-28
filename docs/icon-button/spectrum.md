# Icon button in Adobe Spectrum

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/spectrum.md) when the symbol alone could be misread.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/spectrum.md) for a whole set of tools.

Package: [`spectrum_ui`](https://pub.dev/packages/spectrum_ui), added with `flutter pub add spectrum_ui`. Setup, styles and palettes: [Adobe Spectrum](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/spectrum.md).

## Add a day

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
      SpectrumActionButton.icon(
        icon: const SpectrumIcon(SpectrumIcons.add),
        semanticLabel: 'Add a day',
        onPressed: () => setState(() => days++),
      ),
      const SizedBox(height: 12),
      Text('Loan period: $days days'),
    ],
  );
}

void main() => runApp(
  const SpectrumApp(
    home: Center(child: AddADay()),
  ),
);
```

## Parameters

- `icon`: The icon, usually a `SpectrumIcon`.
- `semanticLabel`: What the button does, for a screen reader.
- `onPressed`: Called when the button is pressed. Null disables it.
- `quiet`: Whether it has no background until you point at it.
- `size`: How large it is, from `SpectrumSize.xs` to `SpectrumSize.xl`.

API: [SpectrumActionButton.icon](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumActionButton/icon.html)

## Parameters of SpectrumToggleButton.icon

- `isSelected`: Whether it is on.
- `onChanged`: Called with the new value.

API: [SpectrumToggleButton.icon](https://pub.dev/documentation/spectrum_ui/latest/spectrum_ui/SpectrumToggleButton/icon.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the plus and activate it with Enter or Space. You can press it again without leaving the control.
- **Screen readers.** The action is named “Add a day”. Read the text below it for the current loan period.
- **Direction and type.** The plus keeps its meaning in either direction. Its spoken name stays available even when the control shows just the icon.
