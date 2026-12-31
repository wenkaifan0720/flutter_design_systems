# App bar in HyperOS

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/hyper.md) for the tools that work on the content.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/hyper.md) for all the commands of a desktop app.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/hyper.md) for the name of one part of a page.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Save a note from the app bar

The example’s bar is the first sliver of a `CustomScrollView`, with a `HyperSliverPage` after it. `HyperAppBar` is the small bar alone, for a page that doesn’t scroll as a whole.

```dart
import 'package:hyper_design_ui/hyper_design_ui.dart';

class SaveNote extends StatefulWidget {
  const SaveNote({super.key});
  @override
  State<SaveNote> createState() => _SaveNoteState();
}

class _SaveNoteState extends State<SaveNote> {
  bool saved = false;

  @override
  Widget build(BuildContext context) => CustomScrollView(
    slivers: [
      HyperSliverAppBar(
        title: const Text('Notes'),
        subtitle: Text(saved ? 'Saved' : 'Unsaved'),
        isLarge: true,
        searchField: const HyperSearchField(hintText: 'Search notes'),
        actions: [
          HyperButton(
            onPressed: () => setState(() => saved = true),
            child: const Text('Save'),
          ),
        ],
      ),
      HyperSliverPage(
        sliver: HyperSliverListGroup(
          itemCount: 8,
          itemBuilder: (context, i) =>
              HyperListTile(title: Text('Note ${i + 1}')),
        ),
      ),
    ],
  );
}

void main() => runApp(
  const HyperApp(
    home: Center(child: SaveNote()),
  ),
);
```

## Parameters

- `title`: The title.
- `largeTitle`: The large title, if it differs from `title`.
- `subtitle`: A line below the large title.
- `searchField`: A field for searching the page, a `HyperSearchField`, below the large title.
- `isLarge`: Whether the title is large at first; null makes it large on a phone only.
- `leading`: What is before the title, in place of the back button.
- `actions`: The buttons at the end.
- `automaticallyImplyLeading`: Whether it has a back button on a page that was opened from another one.
- `style`: Its style, over `HyperThemeData.appBarStyle`: the background, the text of the title and the space around it.

API: [HyperSliverAppBar](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperSliverAppBar-class.html)

## Shared behaviour

- **Keyboard and focus.** The bar takes no focus of its own. Its actions are Tab stops, in reading order.
- **Screen readers.** Give every action that only shows an icon a name: the name is what is read.
- **Direction and type.** The actions are at the reading end, so they change sides in right-to-left text. At 200% text they share the width with the title: keep the title short and the actions few.
