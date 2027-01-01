# Split button: `Fluent2SplitButton`

A split button joins an action with a menu of its variants.

**Use it** when most people want one variant, such as Save, and a few want another, such as Save a copy.

**Use instead:**

- [`Fluent2Button`](button.md) for an action without variants.
- [`Fluent2Menu`](menu.md) when no variant is wanted more than the others.

## How it is made

`Fluent2SplitButton(…)`

- `required Widget child`: The label of the main action.
- `required VoidCallback? onPressed`: Called when the main action is pressed; null disables that half.
- `required List<Fluent2SplitAction> actions`: The entries of the menu; when empty, the second half is disabled.
- `bool? selected`: Whether it is on, for a button that turns something on and off.
- `String? menuLabel`: The name of the second half for a screen reader; when null, `Fluent2Localizations.moreOptionsFor` with the label.
- `Fluent2ButtonAppearance appearance = Fluent2ButtonAppearance.secondary`: How strongly it stands out.
- `Fluent2ButtonSize size = Fluent2ButtonSize.medium`: The size.
- `Widget? icon`: An icon before `child`.

## Its pieces

`Fluent2ButtonAppearance`: `secondary`, `primary`, `outline`, `subtle`, `transparent`

`Fluent2ButtonSize`: `small`, `medium`, `large`

`Fluent2Icon(icon, …)`: A Fluent icon that can be drawn filled.

- `IconData icon`: The regular icon.
- `IconData? filled`: The filled icon; Fluent's own for `icon` when null.
- `double? size`: The size; the `IconTheme`'s when null.
- `Color? color`: The colour; the `IconTheme`'s when null.
- `String? semanticLabel`: The name for a screen reader; when null it is left out, which is right beside a visible label.

`Fluent2SplitAction(label, …)`: An entry in the menu of a `Fluent2SplitButton`.

- `String label`: The label.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `required VoidCallback? onPressed`: Called when the choice is picked; null disables it.
- `Widget? icon`: An icon before the label.

## Choose how to save

Press Save to save the draft. Open the menu beside it and choose Save a copy instead.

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
```

## Turn a list on and off

Press the button to turn the list on or off. Open the menu beside it and choose Tasks: the list is on, and the button keeps the kind you chose.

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
```
