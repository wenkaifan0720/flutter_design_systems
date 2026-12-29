# App bar in IBM Carbon

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/carbon.md) for the tools that work on the content.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/carbon.md) for all the commands of a desktop app.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/carbon.md) for the name of one part of a page.

Package: [`carbon_ui`](https://pub.dev/packages/carbon_ui), added with `flutter pub add carbon_ui`. Setup, styles and palettes: [IBM Carbon](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/carbon.md).

## Save a note from the app bar

```dart
import 'package:carbon_ui/carbon_ui.dart';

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
      CarbonAppBar(
        title: Text('Notes'),
        actions: [
          CarbonButton(
            onPressed: () => setState(() => saved = true),
            child: const Text('Save'),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(saved ? 'Saved' : 'Unsaved'),
    ],
  );
}

void main() => runApp(
  const CarbonApp(
    home: Center(child: SaveNote()),
  ),
);
```

## Parameters

- `title`: The page's name on one line (a `Text` takes the strong 16).
- `onBack`: Called by the back key; shows one when given.
- `leading`: A key at the bar's start, when there is no back key.
- `actions`: Keys at the bar's end.
- `bottom`: A row under the bar (tabs, a search field).
- `style`: Overrides, over `CarbonThemeData.appBarStyle`: its background (`RawStyle.backgroundColor`), the hairline along its foot (`RawStyle.side`, else `RawStyle.sideColor`), the title's text (`RawStyle.foregroundColor`, `RawStyle.textStyle`), the bar's padding (`RawStyle.padding`), its size (`RawStyle.minimumSize`, `RawStyle.maximumSize`, `RawStyle.fixedSize`; `height` high at least of its own) and the layers under and over it (`RawStyle.backgroundBuilder`, `RawStyle.foregroundBuilder`).

API: [CarbonAppBar](https://pub.dev/documentation/carbon_ui/latest/carbon_ui/CarbonAppBar-class.html)

## Shared behaviour

- **Keyboard and focus.** The bar takes no focus of its own. Its actions are Tab stops, in reading order.
- **Screen readers.** Give every action that only shows an icon a name: the name is what is read.
- **Direction and type.** The actions stand at the reading end, so they change sides in right-to-left text. At 200% text they share the width with the title: keep the title short and the actions few.
