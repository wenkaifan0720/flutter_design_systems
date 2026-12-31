# App bar: `ExpressiveAppBar`

An app bar names the current page and holds its main actions.

**Use it** at the top of a page, for its title and one or two actions, such as Save.

**Use instead:**

- [`ExpressiveFloatingToolbar`](toolbar.md) for the tools that work on the content.
- [`ExpressiveMenuBar`](menu-bar.md) for all the commands of a desktop app.
- [`ExpressiveSectionHeader`](section-header.md) for the name of one part of a page.

## How it is made

`ExpressiveAppBar(…)`

- `Widget? title`: The title.
- `Widget? subtitle`: A second line below the title.
- `Widget? leading`: Something before the title; when null, the back or close button.
- `List<Widget> actions = const <Widget>[]`: The buttons at the end.
- `List<ExpressiveMenuEntry> overflow = const <ExpressiveMenuEntry>[]`: More entries for the menu.
- `bool large = false`: With `large` it is an `ExpressiveAppBarSize.large` one.
- `ExpressiveAppBarSize? size`: The size.
- `bool centered = false`: Whether the title is in the middle.
- `bool collapsing = false`: Whether a medium or large bar gets small when the page scrolls.
- `ExpressiveAppBarScroll? scroll`: How far the page has scrolled; when null, it comes from the `ExpressiveScaffold`.

Has to be true: `!collapsing || large || (size != null && size != .small)`.

`ExpressiveAppBar.search(…)`: A bar with a search bar in place of the title. Also takes `required ExpressiveSearchBar search`. Without `title`, `subtitle`, `large`, `size`, `centered`, `collapsing`.

## Its pieces

`ExpressiveAppBarScroll(…)`: How far a page has scrolled below its app bar.

- `double heightOffset = 0`: How much smaller the bar is: 0, or a negative number.
- `double contentOffset = 0`: How far the page has scrolled: 0, or a negative number.
- `bool overlay = false`: Whether the page begins behind the bar, which then has no background until the page scrolls.

Has to be true: `heightOffset <= 0`.

`ExpressiveAppBarSize`: `small`, `medium`, `large`

`ExpressiveSearchBar(…)`: A search bar that opens a search page over the whole screen when it is pressed.

- `TextEditingController? controller`: The controller of the text; null creates one.
- `String? hintText`: Shown while it is empty; "Search" when null.
- `Widget? leading`: An icon at the start; a magnifying glass when null.
- `List<Widget> trailing = const <Widget>[]`: Icon buttons at the end.
- `Widget? avatar`: A round picture of the user at the end.
- `VoidCallback? onAvatarTap`: Called when `avatar` is pressed.
- `String? avatarLabel`: The name of `avatar` for a screen reader.
- `List<Widget> filters = const <Widget>[]`: Chips below the field on the search page.
- `ExpressiveSearchResultsBuilder? results`: Builds the results for the text.
- `bool contained = false`: Whether the field on the search page keeps its round shape.
- `ValueChanged<String>? onChanged`: Called when the text changes.
- `ValueChanged<String>? onSubmitted`: Called with the text when the user presses Enter, or the button for search on an on-screen keyboard.
- `VoidCallback? onOpen`: Called when the search page opens.
- `VoidCallback? onClose`: Called when the search page has closed.

Used with it: [`ExpressiveOutlinedButton`](buttons.md).

## Save a note from the app bar

Use Save in the Notes bar. The status changes from Unsaved to Saved.

```dart
import 'package:material_expressive_ui/material_expressive_ui.dart';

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
      ExpressiveAppBar(
        title: Text('Notes'),
        actions: [
          ExpressiveOutlinedButton(
            child: Text('Save'),
            onPressed: () => setState(() => saved = true),
          ),
        ],
      ),
      const SizedBox(height: 12),
      Text(saved ? 'Saved' : 'Unsaved'),
    ],
  );
}
```
