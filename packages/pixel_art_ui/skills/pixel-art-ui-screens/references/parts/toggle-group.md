# Toggle group: `PixelToggleGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`PixelSegmentedButton`](segmented-control.md) when exactly one is always on.
- [`PixelButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`PixelCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`PixelToggleGroup<T>(…)`

- `required List<PixelToggleOption<T>> options`: The toggles, in order.
- `required Set<T> selected`: The values that are on.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with all the values that are on after a press; null disables it.
- `bool multiSelectionEnabled = true`: Whether several can be on; false allows one.
- `bool emptySelectionAllowed = true`: Whether all of them can be off.
- `bool iconsOnly = false`: Whether options with an icon show only the icon.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`PixelToggleOption<T>(…)`: An option of a `PixelToggleGroup` or a `PixelSegmentedButton`.

- `required T value`: The value.
- `required String label`: The label.
- `Widget? icon`: An icon before the label.
- `bool enabled = true`: Whether it can be chosen.

Used with it: [`PixelGapY`](page.md).

## Choose a layout

Switch between List and Grid. The line below names the one that is on.

```dart
import 'package:pixel_art_ui/pixel_art_ui.dart';

class ChooseLayout extends StatefulWidget {
  const ChooseLayout({super.key});

  @override
  State<ChooseLayout> createState() => _ChooseLayoutState();
}

class _ChooseLayoutState extends State<ChooseLayout> {
  Set<String> layout = {'List'};

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      PixelToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          PixelToggleOption(value: 'List', label: 'List'),
          PixelToggleOption(value: 'Grid', label: 'Grid'),
        ],
        selected: layout,
        multiSelectionEnabled: false,
        emptySelectionAllowed: false,
        onSelectionChanged: (next) => setState(() => layout = next),
      ),
      const PixelGapY(6),
      Text('Layout: ${layout.single}'),
    ],
  );
}
```
