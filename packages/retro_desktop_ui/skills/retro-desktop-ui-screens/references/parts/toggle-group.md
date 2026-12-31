# Toggle group: `RetroDesktopToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`RetroDesktopSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`RetroDesktopButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`RetroDesktopCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`RetroDesktopToggleGroup<T>(…)`

- `required List<T> values`: The options.
- `required Set<T> selected`: Those that are on.
- `required ValueChanged<Set<T>>? onChanged`: Called with the new set; null disables all.
- `required String Function(T) labelOf`: The label of an option.
- `Widget Function(BuildContext, T, Set<WidgetState>)? labelBuilder`: Builds a widget in place of the text of `labelOf`.
- `Widget? Function(T)? iconOf`: The icon of an option; null for none.
- `bool showLabels = true`: Whether the labels are shown; if false, only the icons are.
- `bool multiple = false`: Whether several can be on.
- `bool allowEmpty = false`: Whether the last one can be turned off.
- `bool Function(T)? isEnabled`: Whether an option can be used; null allows all.
- `String? semanticLabel`: The name for a screen reader.

Used with it: [`RetroDesktopSurface`](page.md).

## Choose a layout

Switch between List and Grid. The line below names the one that is on.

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
```
