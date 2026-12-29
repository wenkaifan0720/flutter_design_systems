# App bar in Ledger

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/ledger.md) for the tools that work on the content.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/ledger.md) for all the commands of a desktop app.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/ledger.md) for the name of one part of a page.

Package: [`ledger_ui`](https://pub.dev/packages/ledger_ui), added with `flutter pub add ledger_ui`. Setup, styles and palettes: [Ledger](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/ledger.md).

## Save a note from the app bar

On a phone, the root bar shows the app title from the surrounding preview. The desktop masthead shows Notes.

```dart
import 'package:ledger_ui/ledger_ui.dart';

class SaveNote extends StatefulWidget {
  const SaveNote({super.key});
  @override
  State<SaveNote> createState() => _SaveNoteState();
}

class _SaveNoteState extends State<SaveNote> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => Column(
    mainAxisSize: MainAxisSize.min,
    children: [
      LedgerTopBar(
        title: Text('Notes'),
        actions: [
          LedgerButton(
            Text('Save'),
            onPressed: () => setState(() => saved = true),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(saved ? 'Saved' : 'Unsaved'),
    ],
  );
}

void main() => runApp(
  const LedgerApp(
    currency: 'USD',
    home: Center(child: SaveNote()),
  ),
);
```

## Parameters

- `title`: Identifies the current screen.
- `actions`: Widgets at the action end of the bar.

API: [LedgerTopBar](https://pub.dev/documentation/ledger_ui/latest/ledger_ui/LedgerTopBar-class.html)

## Shared behaviour

- **Keyboard and focus.** The bar takes no focus of its own. Its actions are Tab stops, in reading order.
- **Screen readers.** Give every action that only shows an icon a name: the name is what is read.
- **Direction and type.** The actions stand at the reading end, so they change sides in right-to-left text. At 200% text they share the width with the title: keep the title short and the actions few.
