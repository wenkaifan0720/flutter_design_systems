# Split button in Fluent

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [Button](https://wenkaifan0720.github.io/flutter_design_systems/docs/button/fluent2.md) for an action without variants.
- [Menu](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu/fluent2.md) when no variant is wanted more than the others.

Package: [`fluent2_design_ui`](https://pub.dev/packages/fluent2_design_ui), added with `flutter pub add fluent2_design_ui`. Setup, styles and palettes: [Fluent](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/fluent2.md).

## Choose how to save

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class SaveOptions extends StatefulWidget {
  const SaveOptions({super.key});

  @override
  State<SaveOptions> createState() => _SaveOptionsState();
}

class _SaveOptionsState extends State<SaveOptions> {
  String result = 'Unsaved draft';

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      Fluent2SplitButton(
        onPressed: () => setState(() => result = 'Draft saved'),
        menuLabel: 'Save options',
        actions: [
          Fluent2SplitAction(
            'Save a copy',
            onPressed: () => setState(() => result = 'Copy saved'),
          ),
        ],
        child: Text('Save'),
      ),
      const SizedBox(height: 12),
      Text(result),
    ],
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: SaveOptions()),
  ),
);
```

## Turn a list on and off

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class TurnListOn extends StatefulWidget {
  const TurnListOn({super.key});

  @override
  State<TurnListOn> createState() => _TurnListOnState();
}

class _TurnListOnState extends State<TurnListOn> {
  static const kinds = {
    'Bullets': Fluent2Icons.textBulletListLtr,
    'Tasks': Fluent2Icons.taskListLtr,
  };

  String kind = 'Bullets';
  bool isOn = true;

  @override
  Widget build(BuildContext context) => Fluent2SplitButton(
    icon: Fluent2Icon(kinds[kind]!),
    selected: isOn,
    onPressed: () => setState(() => isOn = !isOn),
    menuLabel: 'Kind of list',
    actions: [
      for (final MapEntry(key: name, value: icon) in kinds.entries)
        Fluent2SplitAction(
          name,
          icon: Fluent2Icon(icon),
          onPressed: () => setState(() {
            kind = name;
            isOn = true;
          }),
        ),
    ],
    child: Text(kind),
  );
}

void main() => runApp(
  const Fluent2App(
    home: Center(child: TurnListOn()),
  ),
);
```

## Parameters

- `child`: The label of the main action.
- `onPressed`: Called when the main action is pressed; null disables that half.
- `actions`: The entries of the menu; when empty, the second half is disabled.
- `selected`: Whether it is on, for a button that turns something on and off.
- `menuLabel`: The name of the second half for a screen reader; when null, `Fluent2Localizations.moreOptionsFor` with the label.

API: [Fluent2SplitButton](https://pub.dev/documentation/fluent2_design_ui/latest/fluent2_design_ui/Fluent2SplitButton-class.html)

## Shared behaviour

- **Keyboard and focus.** Enter or Space runs the action. In most design systems Down opens the menu from either half. The arrow keys go through it, and Escape closes it. The focus goes back to the half that opened it.
- **Screen readers.** The two halves are read apart: the action by its label, and the other as the button of a menu.
- **Direction and type.** The half with the menu is at the reading end.
