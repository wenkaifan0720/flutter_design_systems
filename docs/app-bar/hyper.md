# App bar in HyperOS

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [Toolbar](https://wenkaifan0720.github.io/flutter_design_systems/docs/toolbar/hyper.md) for the tools that work on the content.
- [Menu bar](https://wenkaifan0720.github.io/flutter_design_systems/docs/menu-bar/hyper.md) for all the commands of a desktop app.
- [Section header](https://wenkaifan0720.github.io/flutter_design_systems/docs/section-header/hyper.md) for the name of one part of a page.

Package: [`hyper_design_ui`](https://pub.dev/packages/hyper_design_ui), added with `flutter pub add hyper_design_ui`. Setup, styles and palettes: [HyperOS](https://wenkaifan0720.github.io/flutter_design_systems/docs/looks/hyper.md).

## Save a note from the app bar

It is the first sliver of a `CustomScrollView`, with a `HyperSliverPage` after it. `HyperAppBar` is the small bar alone, for a page that does not scroll as a whole.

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

- `title`: The title of the page. It stands large at the top, and gets small in the bar as the page goes up.
- `largeTitle`: What stands large in place of the title, such as a greeting.
- `subtitle`: A line under the large title.
- `searchField`: A `HyperSearchField` under the large title. It folds away first as the page goes up.
- `isLarge`: Whether the title is large at first. When null, it is on a phone and not in a wide window.
- `leading`: A button before the title. When null, a Back button shows if there is a page to go back to.
- `actions`: Buttons at the end of the bar.
- `automaticallyImplyLeading`: Whether to show a Back button when there is a page to go back to.
- `style`: The background of the bar, the text style of the title and the padding.

API: [HyperSliverAppBar](https://pub.dev/documentation/hyper_design_ui/latest/hyper_design_ui/HyperSliverAppBar-class.html)

## Shared behaviour

- **Keyboard and focus.** The bar takes no focus of its own. Its actions are Tab stops, in reading order.
- **Screen readers.** Give every action that only shows an icon a name: the name is what is read.
- **Direction and type.** The actions stand at the reading end, so they change sides in right-to-left text. At 200% text they share the width with the title: keep the title short and the actions few.
