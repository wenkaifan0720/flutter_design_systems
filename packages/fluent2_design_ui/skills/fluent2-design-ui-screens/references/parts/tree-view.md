# Tree view: `Fluent2Tree`

A tree view shows items within items, which open and close in place.

**Use it** for folders and other things several levels deep.

**Use instead:**

- [`Fluent2Breadcrumb`](breadcrumbs.md) for the way back from one page.
- [`Fluent2Accordion`](accordion.md) for a single level.
- [`Fluent2NavigationDrawer`](navigation-drawer.md) for the main places of an app.

## How it is made

`Fluent2Tree<T>(…)`

- `required List<Fluent2TreeItem<T>> items`: The items at the top, in order.
- `T? value`: The value of the selected item.
- `ValueChanged<T>? onChanged`: Called with the value of a pressed item without children; null disables those.
- `Set<T>? initiallyExpanded`: The values of the items that are open at first.
- `Fluent2TreeSize size = Fluent2TreeSize.medium`: The height of the rows.
- `String? semanticLabel`: The name for a screen reader.

## Its pieces

`Fluent2TreeItem<T>(value, label, …)`: An item of a `Fluent2Tree`.

- `T value`: The value it stands for.
- `String label`: The label.
- `Widget? labelWidget`: Shown instead of `label`, which still names it for a screen reader.
- `Widget? icon`: An icon before `label`.
- `Widget? openIcon`: The icon while the item is open; `icon` when null.
- `String? aside`: A small text at the end, such as a count.
- `List<Fluent2TreeItem<T>> children = const []`: The items inside it.

`Fluent2TreeSize`: `small`, `medium`

## Browse folders

Open Files to see Notes and Maps. Go to Maps, then back to Files, and close it.

```dart
import 'package:fluent2_design_ui/fluent2_design_ui.dart';

class BrowseFolders extends StatelessWidget {
  const BrowseFolders({super.key});
  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: const BoxConstraints(maxWidth: 440),
    child: SingleChildScrollView(
      child: const Fluent2Tree<String>(
        semanticLabel: 'Folders',
        items: [
          Fluent2TreeItem(
            'files',
            'Files',
            children: [
              Fluent2TreeItem('notes', 'Notes'),
              Fluent2TreeItem('maps', 'Maps'),
            ],
          ),
        ],
      ),
    ),
  );
}
```
