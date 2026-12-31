# App bar: `HyperSliverAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`HyperToolbar`](toolbar.md) for the tools that work on the content.
- [`HyperMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`HyperSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`HyperSliverAppBar(…)`

- `required Widget title`: The title.
- `Widget? largeTitle`: The large title, if it differs from `title`.
- `Widget? subtitle`: A line below the large title.
- `Widget? searchField`: A field for searching the page, a `HyperSearchField`, below the large title.
- `Widget? leading`: What is before the title, in place of the back button.
- `List<Widget> actions = const []`: The buttons at the end.
- `bool automaticallyImplyLeading = true`: Whether it has a back button on a page that was opened from another one.
- `bool? isLarge`: Whether the title is large at first; null makes it large on a phone only.
- `double maxWidth = hyperPageWidth`: The largest width of the page's content, as in `HyperAppBar.maxWidth`.
- As in `HyperAppBar`: `centerTitle`.

## Its pieces

`HyperSliverListGroup(…)`: A `HyperListGroup` for a long list in a `CustomScrollView`.

- `required int itemCount`: How many rows there are.
- `required IndexedWidgetBuilder itemBuilder`: Builds the row at an index.
- `ChildIndexGetter? findChildIndexCallback`: The index of the row with a key, so that it keeps its state when the rows change places: the key of what `itemBuilder` builds.

Used with it: [`HyperButton`](button.md), [`HyperListTile`](list-row.md), [`HyperSearchField`](search-field.md), [`HyperSliverPage`](page.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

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
```
