# Toggle group in Ledger

A toggle group is a row of buttons that stay pressed to show what is on.

**Use it** for a few options of a view, one or several of them on.

**Use instead:**

- [Segmented control](https://wenkaifan0720.github.io/flutter_design_systems/docs/segmented-control/ledger.md) when exactly one is always on.
- [Button group](https://wenkaifan0720.github.io/flutter_design_systems/docs/button-group/ledger.md) for actions, which don’t stay on.
- [Checkbox group](https://wenkaifan0720.github.io/flutter_design_systems/docs/checkbox-group/ledger.md) for an answer in a form.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Choose a layout

```dart
import 'package:ledger_ui/ledger_ui.dart';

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
      LedgerToggleGroup<String>(
        semanticLabel: 'Layout',
        options: const ['List', 'Grid'],
        labelOf: (layout) => layout,
        selected: layout,
        onSelectionChanged: (next) => setState(() => layout = next),
      ),
      const SizedBox(height: 12),
      Text('Layout: ${layout.single}'),
    ],
  );
}

void main() => runApp(
  const LedgerApp(
    currency: 'USD',
    home: Center(child: ChooseLayout()),
  ),
);
```

## Parameters

- `semanticLabel`: What is chosen, as the name for a screen reader.
- `options`: The options.
- `selected`: The chosen options.
- `onSelectionChanged`: Called with the new choice; null disables them.

API: [LedgerToggleGroup](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerToggleGroup-class.html)

## Shared behaviour

- **Keyboard and focus.** In most design systems the group is one Tab stop: the arrow keys go from button to button, and Space or Enter presses one.
- **Screen readers.** Each button is read with its name and whether it is on.
- **Direction and type.** The buttons run from the reading start.
