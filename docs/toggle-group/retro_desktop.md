# Toggle group in Retro Desktop

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/retro_desktop.md) when exactly one is always on.
- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/retro_desktop.md) for actions, which don’t stay on.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/retro_desktop.md) for an answer in a form.

Package: [`retro_desktop_ui`](https://pub.dev/packages/retro_desktop_ui), added with `flutter pub add retro_desktop_ui`. Setup, styles and palettes: [Retro Desktop](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/retro_desktop.md).

## Choose a layout

```dart
import 'package:retro_desktop_ui/retro_desktop_ui.dart';

class ChooseLayout extends StatefulWidget {
  const ChooseLayout({super.key});

  @override
  State<ChooseLayout> createState() => _ChooseLayoutState();
}

class _ChooseLayoutState extends State<ChooseLayout> {
  Set<String> layout = {'List'};

  @override
  Widget build(BuildContext context) => RetroDesktopSurface(
    child: Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        RetroDesktopToggleGroup<String>(
          semanticLabel: 'Layout',
          values: const ['List', 'Grid'],
          labelOf: (layout) => layout,
          selected: layout,
          onChanged: (next) => setState(() => layout = next),
        ),
        const SizedBox(height: 12),
        Text('Layout: ${layout.single}'),
      ],
    ),
  );
}

void main() => runApp(
  const RetroDesktopApp(
    home: Center(child: ChooseLayout()),
  ),
);
```

## Parameters

- `semanticLabel`: The name for a screen reader.
- `values`: The options.
- `selected`: Those that are on.
- `onChanged`: Called with the new set; null disables all.

API: [RetroDesktopToggleGroup](https://pub.dev/documentation/retro_desktop_ui/latest/retro_desktop_ui/RetroDesktopToggleGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the group is one Tab stop: the arrow keys go from button to button, and Space or Enter presses one.
- **Screen readers.** Each button is read with its name and whether it is on.
- **Direction and type.** The buttons run from the reading start.
