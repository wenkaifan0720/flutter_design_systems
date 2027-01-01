# Tree view: `MinimalTreeView`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`MinimalBreadcrumb`](breadcrumbs.md) for the way back from one page.
- [`MinimalAccordion`](accordion.md) for a single level.
- [`MinimalNavigationDrawer`](navigation-drawer.md) for the main places of an app.

## How it is made

`MinimalTreeView<T>(…)`

- `required List<T> roots`: The items at the top.
- `required List<T> Function(T) childrenOf`: The items inside an item; an empty list when there are none.
- `required String Function(T) labelOf`: The label of an item.
- `Widget? Function(BuildContext, T, bool)? iconBuilder`: The icon of an item, which can be another one while it is open; null for none.
- `List<T> initiallyExpanded = const []`: The items that are open at first.
- `T? selected`: The selected item, for an app that selects one itself.
- `ValueChanged<T>? onSelected`: Called with the item that is selected.
- `ValueChanged<T>? onActivate`: Called with an item on Enter, or when one with nothing inside is pressed.
- `ValueChanged<RawTreeMove<T>>? onMove`: Called when an item is put in another place; null for items that stay.
- `bool Function(RawTreeMove<T>)? canMove`: Whether an item can go to a place, such as into a folder but not into a file; null for everywhere.
- `void Function(T, RawDrag<Object>)? onAccept`: Called when something from elsewhere in the `RawDragArea` round the tree is put on an item, such as tasks on a folder.
- `bool Function(T, RawDrag<Object>)? onWillAccept`: Whether an item takes what is dragged there; null for everything.
- `Widget? Function(BuildContext, RawDrag<T>)? feedbackBuilder`: Builds what goes along as an item is dragged, at most as large as its row.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`RawDrag<T>(…)`: What is dragged, as a `RawDragTarget` and `RawDragPlaces` hear of it.

- `required T taken`: The thing that was taken.
- `required List<T> items`: The things that are dragged: `taken`, or all in `RawDragArea.selected` if it is one of them, in their order there.
- `RawDragEdge? edge`: The edge that is dragged; null if the thing itself is.
- `Offset grab = Offset.zero`: From the top start corner of `taken` to where the pointer holds it, or from its bottom end corner if its end is dragged.

`RawTreeMove<T>(…)`: A node that the user puts in another place of a `RawTree`.

- `required T node`: The node that is moved, with everything under it.
- `required T? fromParent`: The parent it has; null at the top.
- `required int fromIndex`: Its place among the children of `fromParent`, from 0.
- `required T? parent`: The parent it gets; null at the top.
- `required int index`: Its place among the children of `parent`, from 0, counted without the node itself.

## Browse folders

Open Files to see Notes and Maps. Go to Maps, then back to Files, and close it.

```dart
import 'package:minimal_ui/minimal_ui.dart';

class BrowseFolders extends StatelessWidget {
  const BrowseFolders({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: MinimalTreeView<String>(
        semanticLabel: 'Folders',
        roots: const ['Files'],
        childrenOf: (folder) =>
            folder == 'Files' ? const ['Notes', 'Maps'] : const [],
        labelOf: (folder) => folder,
      ),
    ),
  );
}
```
