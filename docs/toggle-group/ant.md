# Toggle group in Ant Design

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/ant.md) when exactly one is always on.
- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/ant.md) for actions, which don’t stay on.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/ant.md) for an answer in a form.

Package: [`ant_design_ui`](https://pub.dev/packages/ant_design_ui), added with `flutter pub add ant_design_ui`. Setup, styles and palettes: [Ant Design](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ant.md).

## Choose a layout

Exactly one is on. Where several can be on, use `AntCheckableTag`s.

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

void main() => runApp(
  const AntApp(
    home: Center(child: ChooseLayout()),
  ),
);
```

## Parameters

- `options`: The options, in order.
- `groupValue`: The selected option; null for none.
- `labelOf`: The label of an option.
- `onChanged`: Called with the new value; null disables all of them.
- `isEnabled`: Whether an option can be selected; all can when null.
- `solid`: Whether the selected button has a coloured background.
- `size`: The size of the buttons; when null, that of the form, or `AntSize.middle` without one.
- `semanticLabel`: The name for a screen reader; `labelText` when null.

API: [AntRadioGroup.buttons](https://pub.dev/documentation/ant_design_ui/latest/ant_design_ui/AntRadioGroup/buttons.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the group is one Tab stop: the arrow keys go from button to button, and Space or Enter presses one.
- **Screen readers.** Each button is read with its name and whether it is on.
- **Direction and type.** The buttons run from the reading start.
