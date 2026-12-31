# Toggle group: `SpectrumToggleButtonGroup`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`SpectrumSegmentedControl`](segmented-control.md) when exactly one is always on.
- [`SpectrumActionButtonGroup`](button-group.md) for actions, which don’t stay on.
- [`SpectrumCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`SpectrumToggleButtonGroup<T>(…)`

- `required List<SpectrumToggleOption<T>> options`: The options, in order.
- `required Set<T> selected`: The values that are on.
- `required ValueChanged<Set<T>>? onSelectionChanged`: Called with all the values that are on after a press; null disables it.
- `bool multiSelectionEnabled = true`: Whether several can be on.
- `bool emptySelectionAllowed = true`: Whether all of them can be off.
- `bool iconsOnly = false`: Whether options with an icon show only the icon.
- `SpectrumSize size = SpectrumSize.m`: The size.
- `SpectrumGroupDensity density = SpectrumGroupDensity.regular`: The space between the buttons.
- `Axis direction = Axis.horizontal`: Whether the buttons are in a row or in a column.
- `bool quiet = false`: Whether a button that is off has a background only on hover.
- `bool emphasized = false`: Whether a button that is on has the accent colour instead of black.
- `bool justified = false`: Whether the buttons share the whole width.
- `SpectrumStaticColor? staticColor`: White or black, for a button on a picture or a coloured background.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`SpectrumGroupDensity`: `regular`, `compact`

`SpectrumSize`: `xs`, `s`, `m`, `l`, `xl`

`SpectrumStaticColor`: `white`, `black`

`SpectrumToggleOption<T>(…)`: An option of a `SpectrumToggleButtonGroup`.

- `required T value`: The value it stands for.
- `required String label`: The label.
- `Widget? icon`: An icon before the label.
- `bool enabled = true`: Whether it can be selected.

## Choose a layout

Switch between List and Grid. The line below names the one that is on.

```dart
import 'package:spectrum_ui/spectrum_ui.dart';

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
      SpectrumToggleButtonGroup<String>(
        semanticLabel: 'Layout',
        options: const [
          SpectrumToggleOption(value: 'List', label: 'List'),
          SpectrumToggleOption(value: 'Grid', label: 'Grid'),
        ],
        selected: layout,
        multiSelectionEnabled: false,
        emptySelectionAllowed: false,
        onSelectionChanged: (next) => setState(() => layout = next),
      ),
      const SizedBox(height: 12),
      Text('Layout: ${layout.single}'),
    ],
  );
}
```
