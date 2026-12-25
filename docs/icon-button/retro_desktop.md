# Icon button in Retro Desktop

An icon button is a button with a symbol in place of words.

**Use it** for a familiar action in a bar or beside an item, such as search, close or delete.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/retro_desktop.md) when the symbol alone could be misread.
- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/retro_desktop.md) for a whole set of tools.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Add a day

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class AddADay extends StatefulWidget {
  const AddADay({super.key});

  @override
  State<AddADay> createState() => _AddADayState();
}

class _AddADayState extends State<AddADay> {
  int days = 7;

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RetroDesktopIconButton(
          Icon(RetroDesktopGlyphs.plus),
          semanticLabel: 'Add a day',
          onPressed: () => setState(() => days++),
        ),
        const SizedBox(height: 12),
        Text('Loan period: $days days'),
      ],
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: AddADay()),
  ),
);
```

## Parameters

- `icon`: Plus symbol for extending the loan.
- `semanticLabel`: Accessible name for the icon-only action.
- `onPressed`: Adds one day to the current loan period.

API: [RetroDesktopIconButton](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopIconButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Tab to the plus and activate it with Enter or Space. You can press it again without leaving the control.
- **Screen readers.** The action is named “Add a day”. Read the text below it for the current loan period.
- **Direction and type.** The plus keeps its meaning in either direction. Its spoken name stays available even when the control shows just the icon.
