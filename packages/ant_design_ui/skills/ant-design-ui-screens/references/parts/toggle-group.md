# Toggle group: `AntRadioGroup.buttons`

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [`AntSegmented`](segmented-control.md) when exactly one is always on.
- [`AntCompact`](button-group.md) for actions, which don’t stay on.
- [`AntCheckboxGroup`](checkbox-group.md) for an answer in a form.

## How it is made

`AntRadioGroup.buttons(…)`

- `required List<T> options`: The options, in order.
- `required T? groupValue`: The selected option; null for none.
- `required String Function(T) labelOf`: The label of an option.
- `required ValueChanged<T>? onChanged`: Called with the new value; null disables all of them.
- `Widget Function(BuildContext, T)? itemBuilder`: Builds the label of an option, instead of `labelOf`.
- `bool Function(T)? isEnabled`: Whether an option can be selected; all can when null.
- `bool solid = false`: Whether the selected button has a coloured background.
- `AntSize? size`: The size of the buttons; when null, that of the form, or `AntSize.middle` without one.
- `bool required = false`: Whether one must be selected.
- `String? labelText`: The label.
- `String? helperText`: The help text under it.
- `String? errorText`: The error text, shown instead of `helperText`; null when there is no error.
- `String? semanticLabel`: The name for a screen reader; `labelText` when null.

## Choose a layout

Switch between List and Grid. The line below names the one that is on.

```dart
import 'package:ant_design_ui/ant_design_ui.dart';

class ChooseLayout extends StatefulWidget {
  const ChooseLayout({super.key});

  @override
  State<ChooseLayout> createState() => _ChooseLayoutState();
}

class _ChooseLayoutState extends State<ChooseLayout> {
  String layout = 'List';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      AntRadioGroup<String>.buttons(
        semanticLabel: 'Layout',
        options: const ['List', 'Grid'],
        labelOf: (name) => name,
        groupValue: layout,
        onChanged: (next) => setState(() => layout = next),
      ),
      const SizedBox(height: 12),
      Text('Layout: $layout'),
    ],
  );
}
```
